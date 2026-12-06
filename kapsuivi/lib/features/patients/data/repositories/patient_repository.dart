import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/utils/media_service.dart';
import '../../../../core/utils/text_utils.dart';
import '../../../bilan/data/repositories/bilan_repository.dart';
import '../../../traitements/data/repositories/suivi_repository.dart';

/// Repository CRUD pour les patients.
class PatientRepository {
  PatientRepository(this._db, this._media,
      {BilanRepository? bilans, SuiviRepository? suivi})
      // ignore: prefer_initializing_formals
      : _bilans = bilans,
        _suivi = suivi;

  final AppDatabase _db;
  final MediaService _media;
  final BilanRepository? _bilans;
  final SuiviRepository? _suivi;
  static const _uuid = Uuid();

  // ── Lecture ──────────────────────────────────────────────────────────────

  /// Stream réactif — se met à jour automatiquement à chaque changement.
  Stream<List<Patient>> watchAll({bool includeArchived = false}) {
    final query = _db.select(_db.patients)
      ..orderBy([
        (p) => OrderingTerm.asc(p.nom),
        (p) => OrderingTerm.asc(p.prenom),
      ]);
    if (!includeArchived) {
      query.where((p) => p.archive.equals(false));
    }
    return query.watch();
  }

  /// Stream filtré par recherche textuelle (nom/prénom), insensible à la casse
  /// et aux accents (« helene » trouve « Hélène », « DUPONT » trouve
  /// « Dupont »).
  Stream<List<Patient>> watchSearch(String query) {
    return watchAll().map((patients) => patients
        .where((p) =>
            TextUtils.correspond(p.nom, query) ||
            TextUtils.correspond(p.prenom, query))
        .toList());
  }

  Future<Patient?> getById(int id) =>
      (_db.select(_db.patients)..where((p) => p.id.equals(id)))
          .getSingleOrNull();

  /// Stream réactif sur un seul patient — se met à jour à chaque modification.
  Stream<Patient?> watchById(int id) =>
      (_db.select(_db.patients)..where((p) => p.id.equals(id)))
          .watchSingleOrNull();

  /// Recherche un patient existant susceptible d'être un doublon.
  ///
  /// Critères (OR) :
  ///  - même nom + prénom + date de naissance (insensible à la casse) ;
  ///  - même NIR, si [numeroSecu] est fourni.
  ///
  /// Les patients archivés sont inclus (un doublon archivé reste un doublon).
  /// Retourne le premier patient correspondant, ou null.
  Future<Patient?> findDuplicate({
    required String nom,
    required String prenom,
    required DateTime dateNaissance,
    String? numeroSecu,
  }) async {
    final nomU = nom.trim().toUpperCase();
    final prenomL = prenom.trim().toLowerCase();
    final nir = numeroSecu?.trim();

    final all = await (_db.select(_db.patients)).get();
    for (final p in all) {
      // Doublon certain par NIR
      if (nir != null && nir.isNotEmpty && p.numeroSecu == nir) {
        return p;
      }
      // Doublon fort par identité
      final sameName = p.nom.trim().toUpperCase() == nomU &&
          p.prenom.trim().toLowerCase() == prenomL;
      final sameBirth =
          p.dateNaissance.year == dateNaissance.year &&
              p.dateNaissance.month == dateNaissance.month &&
              p.dateNaissance.day == dateNaissance.day;
      if (sameName && sameBirth) return p;
    }
    return null;
  }

  // ── Écriture ─────────────────────────────────────────────────────────────

  /// Crée un patient avec ses seules données administratives.
  /// Obligatoires : [nom], [prenom], [dateNaissance].
  Future<int> create({
    required String nom,
    required String prenom,
    required DateTime dateNaissance,
    String? email,
    String? sexe,
    String? numeroSecu,
  }) {
    final now = DateTime.now();
    return _db.into(_db.patients).insert(
          PatientsCompanion.insert(
            uuid: _uuid.v4(),
            nom: nom.trim().toUpperCase(),
            prenom: prenom.trim(),
            dateNaissance: dateNaissance,
            email: Value(email),
            sexe: Value(sexe),
            numeroSecu: Value(numeroSecu),
            dateCreation: now,
            dateMiseAJour: now,
          ),
        );
  }

  Future<bool> update(Patient patient) =>
      _db.update(_db.patients).replace(patient);

  /// Met à jour le chemin de l'avatar et supprime l'ancien fichier après
  /// succès DB. Le fichier reste chiffré pendant toute sa durée de vie.
  Future<int> updateAvatar(int id, String? path) async {
    final patient = await getById(id);
    final updated = await (_db.update(_db.patients)
          ..where((p) => p.id.equals(id)))
        .write(PatientsCompanion(
      avatarPath: Value(path),
      dateMiseAJour: Value(DateTime.now()),
    ));
    final oldPath = patient?.avatarPath;
    if (updated > 0 && oldPath != null && oldPath != path) {
      await _media.deleteMedia(oldPath);
    }
    return updated;
  }

  Future<int> archive(int id) => (_db.update(_db.patients)
        ..where((p) => p.id.equals(id)))
      .write(PatientsCompanion(
        archive: const Value(true),
        dateMiseAJour: Value(DateTime.now()),
      ));

  Future<int> delete(int id) async {
    final patient = await getById(id);
    // Médias des bilans relevés avant la suppression (la cascade SQL retire
    // les valeurs, pas les fichiers).
    final medias = patient == null
        ? <String>{}
        : await _bilans?.idsMediasDuPatient(patient.uuid) ?? <String>{};
    // Photos des notes de suivi : même principe.
    final photos = patient == null
        ? <String>{}
        : await _suivi?.idsPhotosDuPatient(patient.uuid) ?? <String>{};
    final deleted = await (_db.delete(_db.patients)
          ..where((p) => p.id.equals(id)))
        .go();
    if (deleted > 0) {
      await _bilans?.supprimerMediasOrphelins(medias);
      await _suivi?.supprimerFichiers(photos);
    }
    if (deleted > 0 && patient?.avatarPath != null) {
      // La suppression DB est prioritaire ; un fichier orphelin peut être
      // nettoyé plus tard sans restaurer de données supprimées.
      await _media.deleteMedia(patient!.avatarPath!);
    }
    return deleted;
  }
}

// ── Provider ────────────────────────────────────────────────────────────────

final patientRepositoryProvider = Provider<PatientRepository>((ref) {
  return PatientRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(mediaServiceProvider),
    bilans: ref.watch(bilanRepositoryProvider),
    suivi: ref.watch(suiviRepositoryProvider),
  );
});

final patientsStreamProvider = StreamProvider<List<Patient>>((ref) {
  return ref.watch(patientRepositoryProvider).watchAll();
});

final patientsSearchProvider =
    StreamProvider.family<List<Patient>, String>((ref, query) {
  if (query.isEmpty) {
    return ref.watch(patientRepositoryProvider).watchAll();
  }
  return ref.watch(patientRepositoryProvider).watchSearch(query);
});

final patientByIdProvider =
    StreamProvider.family<Patient?, int>((ref, id) {
  return ref.watch(patientRepositoryProvider).watchById(id);
});
