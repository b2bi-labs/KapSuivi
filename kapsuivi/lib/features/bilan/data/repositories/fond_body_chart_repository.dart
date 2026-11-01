import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/media_service.dart';

/// Repository de la librairie de **fonds de body chart** (R5, design §9.3).
///
/// Fonds **non chiffrés** (schémas génériques, aucune donnée patient) : l'import
/// copie le fichier via [MediaService.saveUnencrypted] dans le dossier
/// `body_charts/`. Fonds **immuables** (pas d'édition d'image). « Supprimer » =
/// **masquage** ([masquer]) ; la suppression physique conditionnée au comptage
/// de références viendra avec les tables référençantes (templates / valeurs).
class FondBodyChartRepository {
  FondBodyChartRepository(this._db, this._media);

  final AppDatabase _db;
  final MediaService _media;
  static const _uuid = Uuid();

  /// Fonds **actifs** (non masqués), triés par nom — pour le picker et la
  /// librairie (R5.3).
  Stream<List<FondBodyChart>> watchActifs() {
    return (_db.select(_db.fondsBodyChart)
          ..where((f) => f.masque.equals(false))
          ..orderBy([(f) => OrderingTerm.asc(f.nom)]))
        .watch();
  }

  Future<List<FondBodyChart>> getActifs() {
    return (_db.select(_db.fondsBodyChart)
          ..where((f) => f.masque.equals(false))
          ..orderBy([(f) => OrderingTerm.asc(f.nom)]))
        .get();
  }

  /// Importe un fond **perso** (R5.2) : copie l'image NON chiffrée dans
  /// `body_charts/<uuid><ext>` et crée la ligne (`origine = 'importe'`).
  /// Retourne l'uuid du fond créé.
  Future<String> importer(File source, {required String nom}) async {
    final uuid = _uuid.v4();
    final imagePath = await _media.saveUnencrypted(
      source,
      subDir: AppConstants.bodyChartsDir,
      fileBaseName: uuid,
    );
    final now = DateTime.now();
    await _db.into(_db.fondsBodyChart).insert(
          FondsBodyChartCompanion.insert(
            uuid: uuid,
            nom: nom.trim(),
            origine: 'importe',
            imagePath: imagePath,
            dateCreation: now,
            dateMiseAJour: now,
          ),
        );
    return uuid;
  }

  /// Renomme un fond. Seul le **nom** (métadonnée) est modifiable : l'image
  /// reste immuable (design §9.3 — changer d'image = importer un nouveau fond).
  Future<void> renommer(String uuid, String nom) async {
    await (_db.update(_db.fondsBodyChart)..where((f) => f.uuid.equals(uuid)))
        .write(
      FondsBodyChartCompanion(
        nom: Value(nom.trim()),
        dateMiseAJour: Value(DateTime.now()),
      ),
    );
  }

  /// « Supprime » un fond = **masquage** (retiré du picker, fichier conservé).
  ///
  /// TODO(#6/#7) : brancher le comptage de références (templates + valeurs de
  /// bilan). Si aucune référence, autoriser la suppression physique du fichier
  /// et de la ligne. Tant que ces tables ne sont pas peuplées, on masque
  /// systématiquement pour ne jamais perdre un fond encore utilisable.
  Future<void> supprimer(String uuid) => masquer(uuid);

  /// Masque un fond (R5.3) sans supprimer le fichier.
  Future<void> masquer(String uuid) => _setMasque(uuid, true);

  /// Restaure un fond masqué.
  Future<void> restaurer(String uuid) => _setMasque(uuid, false);

  Future<void> _setMasque(String uuid, bool masque) async {
    await (_db.update(_db.fondsBodyChart)..where((f) => f.uuid.equals(uuid)))
        .write(
      FondsBodyChartCompanion(
        masque: Value(masque),
        dateMiseAJour: Value(DateTime.now()),
      ),
    );
  }
}

final fondBodyChartRepositoryProvider =
    Provider<FondBodyChartRepository>((ref) {
  return FondBodyChartRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(mediaServiceProvider),
  );
});

final fondsBodyChartActifsProvider =
    StreamProvider<List<FondBodyChart>>((ref) {
  return ref.watch(fondBodyChartRepositoryProvider).watchActifs();
});
