import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/utils/media_service.dart';
import '../../../bilan/data/models/definition_champ.dart';
import '../../../bilan/data/models/resume_valeur.dart';
import '../../../bilan/data/models/valeur_champ.dart';
import '../../domain/fil_suivi.dart';
import '../models/suivi_note.dart';

/// Une note ne peut pas être enregistrée : ni texte ni photo.
class NoteVideException implements Exception {
  const NoteVideException();

  @override
  String toString() => 'Une note contient du texte ou une photo.';
}

/// Notes et événements du fil de suivi d'un traitement (spec `suivi`, design
/// §3.1). Les **événements** sont calculés à la lecture (aucune table) ; les
/// **notes** sont persistées, leurs photos chiffrées dans `media/suivi/`.
class SuiviRepository {
  SuiviRepository(this._db, this._media);

  final AppDatabase _db;
  final MediaService _media;
  static const _uuid = Uuid();

  // ── Lecture ──────────────────────────────────────────────────────────────

  /// Notes du traitement, de la plus ancienne à la plus récente.
  Stream<List<NoteFil>> watchNotes(String traitementUuid) {
    final requete = _db.select(_db.suiviNotes)
      ..where((n) => n.traitementUuid.equals(traitementUuid))
      ..orderBy([
        (n) => OrderingTerm.asc(n.dateNote),
        (n) => OrderingTerm.asc(n.id),
      ]);
    return requete.watch().map((l) => [for (final n in l) _versNote(n)]);
  }

  Future<List<NoteFil>> lireNotes(String traitementUuid) async {
    final requete = _db.select(_db.suiviNotes)
      ..where((n) => n.traitementUuid.equals(traitementUuid))
      ..orderBy([
        (n) => OrderingTerm.asc(n.dateNote),
        (n) => OrderingTerm.asc(n.id),
      ]);
    return [for (final n in await requete.get()) _versNote(n)];
  }

  NoteFil _versNote(SuiviNote n) => NoteFil(
        uuid: n.uuid,
        date: n.dateNote,
        texte: n.texte,
        photoId: n.photoId,
        ordre: n.id,
      );

  /// Événements du traitement : un par bilan créé, et un par valeur saisie d'un
  /// champ **suivi** (`suivi = 1` de sa lignée), à sa première saisie (design
  /// §2.2). Supprimer un bilan retire ses événements.
  Stream<List<Evenement>> watchEvenements(String traitementUuid) =>
      _requeteEvenements(traitementUuid)
          .watch()
          .map(_versEvenements);

  Future<List<Evenement>> lireEvenements(String traitementUuid) async =>
      _versEvenements(await _requeteEvenements(traitementUuid).get());

  Selectable<QueryRow> _requeteEvenements(String traitementUuid) {
    return _db.customSelect(
      '''
SELECT 'bilan' AS genre, b.uuid AS uuid, b.uuid AS bilan_uuid,
       NULL AS lignee_uuid, b.titre AS libelle, NULL AS type,
       NULL AS params_rendu, NULL AS definition_score_figee,
       NULL AS type_valeur, NULL AS valeur_num, NULL AS valeur_data,
       b.date_creation AS date_evenement
  FROM bilans b
 WHERE b.traitement_uuid = ?1
UNION ALL
SELECT 'mesure', v.uuid, v.bilan_uuid, v.lignee_uuid, c.libelle, c.type,
       c.params_rendu, c.definition_score_figee,
       v.type_valeur, v.valeur_num, v.valeur_data, v.date_creation
  FROM bilan_valeurs v
  JOIN bilans b ON b.uuid = v.bilan_uuid
  JOIN traitement_champs_bilan c
    ON c.traitement_uuid = b.traitement_uuid AND c.lignee_uuid = v.lignee_uuid
 WHERE b.traitement_uuid = ?1 AND c.suivi = 1
''',
      variables: [Variable<String>(traitementUuid)],
      readsFrom: {_db.bilans, _db.bilanValeurs, _db.traitementChampsBilan},
    );
  }

  List<Evenement> _versEvenements(List<QueryRow> lignes) {
    final evenements = <Evenement>[];
    for (final l in lignes) {
      final date = l.read<DateTime>('date_evenement');
      if (l.read<String>('genre') == 'bilan') {
        evenements.add(EvenementBilan(
          bilanUuid: l.read<String>('uuid'),
          titre: l.read<String>('libelle'),
          date: date,
        ));
        continue;
      }
      final type = DefinitionChamp.typeDepuisNom(l.read<String?>('type'));
      final valeur = ValeurChamp.depuis(
        typeValeur: l.read<String>('type_valeur'),
        valeurNum: l.read<double?>('valeur_num'),
        valeurData: l.read<String?>('valeur_data'),
      );
      if (type == null || valeur == null || valeur.estVide) continue;
      final definition = DefinitionChamp(
        ligneeUuid: l.read<String>('lignee_uuid'),
        type: type,
        libelle: l.read<String>('libelle'),
        params: DefinitionChamp.decoderParams(l.read<String?>('params_rendu')),
        scoreFige: DefinitionChamp.decoderScoreFige(
            l.read<String?>('definition_score_figee')),
      );
      evenements.add(EvenementMesure(
        valeurUuid: l.read<String>('uuid'),
        bilanUuid: l.read<String>('bilan_uuid'),
        ligneeUuid: definition.ligneeUuid,
        libelle: definition.libelle,
        resume: resumeValeur(definition, valeur),
        date: date,
      ));
    }
    return evenements;
  }

  // ── Écriture ─────────────────────────────────────────────────────────────

  /// Ajoute une note au fil, datée de maintenant. [texte] (vide = absent) et/ou
  /// [photo] (octets déjà redimensionnés, chiffrés ici) : au moins l'un des deux
  /// (R4.5), sinon [NoteVideException].
  Future<String> envoyerNote(String traitementUuid,
      {String? texte, Uint8List? photo}) async {
    final t = _nettoyer(texte);
    if (t == null && photo == null) throw const NoteVideException();
    final uuid = _uuid.v4();
    final photoId = photo == null ? null : _uuid.v4();
    if (photoId != null) {
      await _media.saveEncrypted(photo!, SuiviNotes.cheminPhoto(photoId));
    }
    try {
      final maintenant = DateTime.now();
      await _db.into(_db.suiviNotes).insert(SuiviNotesCompanion.insert(
            uuid: uuid,
            traitementUuid: traitementUuid,
            dateNote: maintenant,
            texte: Value(t),
            photoId: Value(photoId),
            dateCreation: maintenant,
            dateMiseAJour: maintenant,
          ));
    } catch (_) {
      // Pas de fichier orphelin si la ligne n'a pas pu être écrite.
      if (photoId != null) await _supprimerFichier(photoId);
      rethrow;
    }
    return uuid;
  }

  /// Modifie une note (R4.6) : nouveau [texte] (vide = aucun), photo remplacée
  /// par [nouvellePhoto] ou retirée par [retirerPhoto]. `dateNote` ne change
  /// pas : la note garde sa place dans le fil ; `dateMiseAJour` est mise à jour.
  /// La note résultante doit garder du texte ou une photo.
  Future<void> modifierNote(String uuid,
      {String? texte,
      Uint8List? nouvellePhoto,
      bool retirerPhoto = false}) async {
    final note = await (_db.select(_db.suiviNotes)
          ..where((n) => n.uuid.equals(uuid)))
        .getSingleOrNull();
    if (note == null) return;
    final t = _nettoyer(texte);
    final garde = nouvellePhoto == null && !retirerPhoto && note.photoId != null;
    if (t == null && nouvellePhoto == null && !garde) {
      throw const NoteVideException();
    }
    String? photoId = note.photoId;
    if (nouvellePhoto != null) {
      photoId = _uuid.v4();
      await _media.saveEncrypted(nouvellePhoto, SuiviNotes.cheminPhoto(photoId));
    } else if (retirerPhoto) {
      photoId = null;
    }
    try {
      await (_db.update(_db.suiviNotes)..where((n) => n.uuid.equals(uuid)))
          .write(SuiviNotesCompanion(
        texte: Value(t),
        photoId: Value(photoId),
        dateMiseAJour: Value(DateTime.now()),
      ));
    } catch (_) {
      if (nouvellePhoto != null && photoId != null) {
        await _supprimerFichier(photoId);
      }
      rethrow;
    }
    // L'ancien fichier n'est supprimé qu'une fois la ligne à jour.
    if (note.photoId != null && note.photoId != photoId) {
      await _supprimerFichier(note.photoId!);
    }
  }

  /// Supprime la note, puis son fichier photo. `DELETE` physique : dette D13
  /// (tombstone avant la Phase 3).
  Future<void> supprimerNote(String uuid) async {
    final note = await (_db.select(_db.suiviNotes)
          ..where((n) => n.uuid.equals(uuid)))
        .getSingleOrNull();
    if (note == null) return;
    await (_db.delete(_db.suiviNotes)..where((n) => n.uuid.equals(uuid))).go();
    if (note.photoId != null) await _supprimerFichier(note.photoId!);
  }

  String? _nettoyer(String? texte) {
    final t = texte?.trim();
    return t == null || t.isEmpty ? null : t;
  }

  // ── Photos ───────────────────────────────────────────────────────────────

  /// Octets déchiffrés de la photo [photoId] ; null si le fichier est absent.
  Future<Uint8List?> lirePhoto(String photoId) =>
      _media.readRelative(SuiviNotes.cheminPhoto(photoId));

  Future<void> _supprimerFichier(String photoId) async {
    try {
      await _media.deleteRelative(SuiviNotes.cheminPhoto(photoId));
    } catch (_) {
      // Fichier orphelin résiduel : sans conséquence pour les données.
    }
  }

  /// `photoId` des notes d'un traitement, à relever **avant** de le supprimer
  /// (la cascade SQL retire les lignes, pas les fichiers).
  Future<Set<String>> idsPhotosDuTraitement(String traitementUuid) =>
      _idsPhotos('WHERE n.traitement_uuid = ?', traitementUuid);

  /// `photoId` des notes de tous les traitements d'un patient, à relever avant
  /// sa suppression.
  Future<Set<String>> idsPhotosDuPatient(String patientUuid) => _idsPhotos(
        'JOIN traitements t ON t.uuid = n.traitement_uuid '
        'WHERE t.patient_uuid = ?',
        patientUuid,
      );

  Future<Set<String>> _idsPhotos(String suite, String uuid) async {
    final lignes = await _db.customSelect(
      'SELECT n.photo_id AS p FROM suivi_notes n $suite '
      'AND n.photo_id IS NOT NULL',
      variables: [Variable<String>(uuid)],
    ).get();
    return {for (final l in lignes) l.read<String>('p')};
  }

  /// Supprime les fichiers de [ids] (notes déjà supprimées avec leur parent).
  Future<void> supprimerFichiers(Iterable<String> ids) async {
    for (final id in ids) {
      await _supprimerFichier(id);
    }
  }
}

// ── Providers ────────────────────────────────────────────────────────────────

final suiviRepositoryProvider = Provider<SuiviRepository>((ref) {
  return SuiviRepository(
      ref.watch(appDatabaseProvider), ref.watch(mediaServiceProvider));
});

final notesSuiviProvider =
    StreamProvider.family<List<NoteFil>, String>((ref, traitementUuid) {
  return ref.watch(suiviRepositoryProvider).watchNotes(traitementUuid);
});

final evenementsSuiviProvider =
    StreamProvider.family<List<Evenement>, String>((ref, traitementUuid) {
  return ref.watch(suiviRepositoryProvider).watchEvenements(traitementUuid);
});

/// Fil complet (notes + événements, trié) d'un traitement (`uuid`).
final filSuiviProvider =
    Provider.family<AsyncValue<List<ItemFil>>, String>((ref, traitementUuid) {
  final notes = ref.watch(notesSuiviProvider(traitementUuid));
  final evenements = ref.watch(evenementsSuiviProvider(traitementUuid));
  if (notes.hasError) {
    return AsyncValue.error(notes.error!, notes.stackTrace ?? StackTrace.empty);
  }
  if (evenements.hasError) {
    return AsyncValue.error(
        evenements.error!, evenements.stackTrace ?? StackTrace.empty);
  }
  final n = notes.valueOrNull;
  final e = evenements.valueOrNull;
  if (n == null || e == null) return const AsyncValue.loading();
  return AsyncValue.data(fusionnerFil(n, e));
});

/// Notes du dernier jour contenant une note (carte Suivi du Mémo).
final notesDernierJourProvider =
    Provider.family<List<NoteFil>, String>((ref, traitementUuid) {
  final notes =
      ref.watch(notesSuiviProvider(traitementUuid)).valueOrNull ?? const [];
  return notesDuDernierJour(notes);
});

/// Photo déchiffrée d'une note, lue à la demande (en mémoire seulement).
final photoSuiviProvider =
    FutureProvider.family<Uint8List?, String>((ref, photoId) {
  return ref.watch(suiviRepositoryProvider).lirePhoto(photoId);
});
