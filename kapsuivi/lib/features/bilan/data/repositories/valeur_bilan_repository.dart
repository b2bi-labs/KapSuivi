import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/database/app_database.dart';
import '../models/valeur_champ.dart';

/// Lecture et écriture des **valeurs saisies** dans un bilan
/// (`bilan_valeurs`, design §10.4).
///
/// Règles :
///  - **absence de ligne = non renseigné** : écrire une valeur vide (ou `null`)
///    **efface** la ligne ;
///  - l'écriture est un **SELECT puis `update` ou `insert`** :
///    `insertOnConflictUpdate` ne résout que le conflit sur la PK `id` et
///    lèverait la contrainte `UNIQUE (bilanUuid, ligneeUuid)` ;
///  - lecture **tolérante** : une valeur illisible est ignorée (champ vide).
class ValeurBilanRepository {
  ValeurBilanRepository(this._db);

  final AppDatabase _db;
  static const _uuid = Uuid();

  /// Toutes les valeurs d'un bilan, par `ligneeUuid`. Les lignes illisibles
  /// (famille inconnue, JSON invalide) sont omises.
  Future<Map<String, ValeurChamp>> lire(String bilanUuid) async {
    final rows = await (_db.select(_db.bilanValeurs)
          ..where((v) => v.bilanUuid.equals(bilanUuid)))
        .get();
    final out = <String, ValeurChamp>{};
    for (final r in rows) {
      final valeur = ValeurChamp.depuis(
        typeValeur: r.typeValeur,
        valeurNum: r.valeurNum,
        valeurData: r.valeurData,
      );
      if (valeur != null && !valeur.estVide) out[r.ligneeUuid] = valeur;
    }
    return out;
  }

  /// Écrit la valeur d'une lignée ; `null` ou valeur vide efface la ligne.
  /// S'exécute dans la transaction de l'appelant s'il y en a une.
  Future<void> ecrire(
    String bilanUuid,
    String ligneeUuid,
    ValeurChamp? valeur, {
    DateTime? maintenant,
  }) async {
    await _db.transaction(() async {
      final existante = await (_db.select(_db.bilanValeurs)
            ..where((v) =>
                v.bilanUuid.equals(bilanUuid) &
                v.ligneeUuid.equals(ligneeUuid)))
          .getSingleOrNull();

      if (valeur == null || valeur.estVide) {
        if (existante != null) {
          await (_db.delete(_db.bilanValeurs)
                ..where((v) => v.id.equals(existante.id)))
              .go();
        }
        return;
      }

      final s = valeur.stockage;
      final now = maintenant ?? DateTime.now();
      if (existante == null) {
        await _db.into(_db.bilanValeurs).insert(
              BilanValeursCompanion.insert(
                uuid: _uuid.v4(),
                bilanUuid: bilanUuid,
                ligneeUuid: ligneeUuid,
                typeValeur: s.typeValeur,
                valeurNum: Value(s.valeurNum),
                valeurData: Value(s.valeurData),
                dateCreation: now,
                dateMiseAJour: now,
              ),
            );
      } else {
        await (_db.update(_db.bilanValeurs)
              ..where((v) => v.id.equals(existante.id)))
            .write(
          BilanValeursCompanion(
            typeValeur: Value(s.typeValeur),
            valeurNum: Value(s.valeurNum),
            valeurData: Value(s.valeurData),
            dateMiseAJour: Value(now),
          ),
        );
      }
    });
  }
}

final valeurBilanRepositoryProvider = Provider<ValeurBilanRepository>((ref) {
  return ValeurBilanRepository(ref.watch(appDatabaseProvider));
});
