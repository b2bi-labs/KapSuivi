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
/// **masquage** ([masquer]) tant que le fond est référencé, suppression
/// physique sinon ([supprimer], comptage de références : [nombreReferences]).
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

  /// Résout un fond par son `uuid`, **masqué compris** (R5.4 : un fond
  /// référencé reste résolvable même retiré du picker).
  Stream<FondBodyChart?> watchByUuid(String uuid) {
    return (_db.select(_db.fondsBodyChart)..where((f) => f.uuid.equals(uuid)))
        .watchSingleOrNull();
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

  /// Nombre de références au fond [uuid] : modèles de bilan (champ body chart
  /// de la structure JSON, `fondUuid`) + valeurs de bilan et de suivi (fond
  /// choisi à la réalisation, `valeurData.fondUuid`) — design §9.3.
  ///
  /// Recherche de l'uuid dans le JSON (chaîne unique, sans faux positif),
  /// comme `ScoreRepository.modelesUtilisant`.
  Future<int> nombreReferences(String uuid) async {
    final row = await _db
        .customSelect(
          'SELECT '
          '(SELECT COUNT(*) FROM templates WHERE structure LIKE ?1) + '
          '(SELECT COUNT(*) FROM bilan_valeurs WHERE valeur_data LIKE ?1) + '
          '(SELECT COUNT(*) FROM suivi_valeurs WHERE valeur_data LIKE ?1) + '
          // Fond par défaut d'un champ de bilan jamais annoté (aucune ligne de
          // valeur) : porté par la lignée du traitement.
          '(SELECT COUNT(*) FROM traitement_champs_bilan '
          ' WHERE params_rendu LIKE ?1) '
          'AS n',
          variables: [Variable<String>('%$uuid%')],
          readsFrom: {
            _db.templates,
            _db.bilanValeurs,
            _db.suiviValeurs,
            _db.traitementChampsBilan,
          },
        )
        .getSingle();
    return row.read<int>('n');
  }

  /// « Supprime » un fond (design §9.3) :
  ///  - **encore référencé** (modèle ou valeur de bilan) → **masquage** (retiré
  ///    du picker, fichier et ligne conservés : les bilans restent intacts) ;
  ///  - **plus aucune référence** → suppression **physique** de la ligne et,
  ///    pour un fond importé, du fichier (un fond prédéfini pointe vers un
  ///    asset packagé, jamais supprimé).
  ///
  /// Retourne `true` si le fond a été supprimé physiquement, `false` s'il a
  /// seulement été masqué.
  Future<bool> supprimer(String uuid) async {
    final fond = await _db.transaction(() async {
      if (await nombreReferences(uuid) > 0) {
        await masquer(uuid);
        return null;
      }
      final ligne = await (_db.select(_db.fondsBodyChart)
            ..where((f) => f.uuid.equals(uuid)))
          .getSingleOrNull();
      await (_db.delete(_db.fondsBodyChart)..where((f) => f.uuid.equals(uuid)))
          .go();
      return ligne;
    });
    if (fond == null) return false;
    // Fichier supprimé après la transaction (une erreur disque ne doit pas
    // annuler la suppression de la ligne : le fichier devient simplement
    // orphelin).
    if (fond.origine == 'importe') {
      await _media.deleteUnencrypted(fond.imagePath);
    }
    return true;
  }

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

final fondBodyChartByUuidProvider =
    StreamProvider.family<FondBodyChart?, String>((ref, uuid) {
  return ref.watch(fondBodyChartRepositoryProvider).watchByUuid(uuid);
});
