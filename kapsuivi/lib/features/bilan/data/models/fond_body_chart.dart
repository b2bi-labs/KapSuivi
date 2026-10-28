import 'package:drift/drift.dart';

/// Librairie de **fonds de body chart** — images d'arrière-plan annotables (R5).
///
/// Un fond est un **schéma générique** (toujours un dessin, jamais une photo
/// patient) → **aucune donnée patient** → fichier **NON chiffré** (design §9.3).
/// Les fonds **prédéfinis** (R5.1) pointent vers un asset packagé ; les fonds
/// **importés** (R5.2) vers un fichier copié dans l'app.
///
/// Fonds **immuables** : éditer = créer un nouveau fond ; partage par
/// **référence** (`fondUuid`), jamais dupliqué. « Supprimer » = masquage
/// ([masque]) tant qu'un template ou une valeur de bilan le référence
/// (comptage de références, invariant d'intégrité — design §9.3).
///
/// Table **sync-ready**. Le data class généré s'appellera `FondBodyChart`.
/// Réf. : `.kiro/specs/bilan/design.md` §9.3, `requirements.md` R5.
@DataClassName('FondBodyChart')
class FondsBodyChart extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get uuid => text().unique()();

  TextColumn get nom => text()();

  /// Origine du fond : 'predefini' (asset packagé) | 'importe' (fichier copié).
  TextColumn get origine => text()();

  /// Chemin vers l'image NON chiffrée : asset packagé (prédéfini) ou fichier
  /// importé (schéma générique, aucune donnée patient).
  TextColumn get imagePath => text()();

  /// Masquage logique : retiré du picker (R5.3) sans suppression du fichier tant
  /// qu'il est référencé. La suppression physique relève du comptage de refs.
  BoolColumn get masque => boolean().withDefault(const Constant(false))();

  DateTimeColumn get dateCreation => dateTime()();
  DateTimeColumn get dateMiseAJour => dateTime()();
}
