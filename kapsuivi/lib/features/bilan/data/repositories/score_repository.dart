import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/database/app_database.dart';
import '../models/score_definition.dart';

/// Levée quand on tente de supprimer un score encore utilisé par des modèles.
class ScoreUtiliseException implements Exception {
  const ScoreUtiliseException(this.modeles);

  /// Noms des modèles de bilan qui référencent le score.
  final List<String> modeles;

  @override
  String toString() => 'Score utilisé par : ${modeles.join(', ')}';
}

/// Repository de la librairie de **scores** (R4, design §9.2).
///
/// La définition (sous-champs, formule, plages) est stockée en JSON dans
/// `scores.definition` (voir [ScoreDefinition]). Les modèles de bilan ne
/// stockent que le `scoreUuid` : modifier un score se propage donc à tous les
/// modèles qui l'intègrent (R4.7). Les bilans réalisés ont leur propre copie
/// figée (`definitionScoreFigee`), ils ne dépendent pas de cette table.
class ScoreRepository {
  ScoreRepository(this._db);

  final AppDatabase _db;
  static const _uuid = Uuid();

  Stream<List<Score>> watchAll() {
    return (_db.select(_db.scores)..orderBy([(s) => OrderingTerm.asc(s.nom)]))
        .watch();
  }

  Stream<Score?> watchByUuid(String uuid) {
    return (_db.select(_db.scores)..where((s) => s.uuid.equals(uuid)))
        .watchSingleOrNull();
  }

  /// Crée un score vide. Retourne son uuid.
  Future<String> creer(String nom) async {
    final uuid = _uuid.v4();
    final now = DateTime.now();
    await _db.into(_db.scores).insert(
          ScoresCompanion.insert(
            uuid: uuid,
            nom: nom.trim(),
            definition: ScoreDefinition.empty.encode(),
            dateCreation: now,
            dateMiseAJour: now,
          ),
        );
    return uuid;
  }

  Future<void> renommer(String uuid, String nom) => _update(
        uuid,
        ScoresCompanion(nom: Value(nom.trim())),
      );

  Future<void> enregistrerDefinition(String uuid, ScoreDefinition def) =>
      _update(uuid, ScoresCompanion(definition: Value(def.encode())));

  /// Sauvegarde complète du score (bouton « Sauvegarder » de l'éditeur) :
  /// nom et définition en une seule écriture.
  Future<void> enregistrer(
    String uuid, {
    required String nom,
    required ScoreDefinition definition,
  }) =>
      _update(
        uuid,
        ScoresCompanion(
          nom: Value(nom.trim()),
          definition: Value(definition.encode()),
        ),
      );

  /// Duplique un score (nouvel uuid, définition copiée). Retourne le nouvel uuid.
  Future<String> dupliquer(Score source) async {
    final uuid = _uuid.v4();
    final now = DateTime.now();
    await _db.into(_db.scores).insert(
          ScoresCompanion.insert(
            uuid: uuid,
            nom: '${source.nom} (copie)',
            definition: source.definition,
            dateCreation: now,
            dateMiseAJour: now,
          ),
        );
    return uuid;
  }

  /// Noms des modèles de bilan qui référencent le score [uuid].
  ///
  /// Les modèles stockent leur structure en JSON (design §9.1) : on y cherche
  /// l'uuid du score (chaîne unique, sans risque de faux positif).
  Future<List<String>> modelesUtilisant(String uuid) async {
    final rows = await (_db.select(_db.templates)
          ..where((t) => t.structure.like('%$uuid%')))
        .get();
    return [for (final t in rows) t.nom];
  }

  /// Supprime définitivement un score. Refusé (lève [ScoreUtiliseException])
  /// s'il est utilisé par au moins un modèle de bilan.
  Future<void> supprimer(String uuid) async {
    await _db.transaction(() async {
      final modeles = await modelesUtilisant(uuid);
      if (modeles.isNotEmpty) throw ScoreUtiliseException(modeles);
      await (_db.delete(_db.scores)..where((s) => s.uuid.equals(uuid))).go();
    });
  }

  Future<void> _update(String uuid, ScoresCompanion data) async {
    await (_db.update(_db.scores)..where((s) => s.uuid.equals(uuid))).write(
      data.copyWith(dateMiseAJour: Value(DateTime.now())),
    );
  }
}

final scoreRepositoryProvider = Provider<ScoreRepository>((ref) {
  return ScoreRepository(ref.watch(appDatabaseProvider));
});

final scoresProvider = StreamProvider<List<Score>>((ref) {
  return ref.watch(scoreRepositoryProvider).watchAll();
});

final scoreByUuidProvider =
    StreamProvider.family<Score?, String>((ref, uuid) {
  return ref.watch(scoreRepositoryProvider).watchByUuid(uuid);
});
