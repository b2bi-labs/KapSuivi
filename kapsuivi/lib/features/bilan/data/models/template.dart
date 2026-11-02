import 'package:drift/drift.dart';

/// Librairie de **templates de bilans** (modèles réutilisables).
///
/// Un template est un modèle **vivant** : sa structure (sections → blocs →
/// champs typés, valeurs par défaut des 4 attributs, références `scoreUuid` /
/// `fondUuid`) est stockée en **JSON** dans [structure]. Le JSON est optimal ici
/// (structure polymorphe, rarement éditée, lue/écrite en bloc, alignée sur
/// l'import/export de templates — R1.6–1.10).
///
/// Table **sync-ready** : `uuid` (identité métier) + `dateCreation` /
/// `dateMiseAJour` ; l'`id` auto-incrémenté reste PK technique locale.
/// Le data class généré s'appellera `Template`.
///
/// Réf. : `.kiro/specs/bilan/design.md` §9.1, `requirements.md` R1/R2.
class Templates extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get uuid => text().unique()();

  TextColumn get nom => text()();

  /// Vrai pour les templates **pré-livrés** avec l'application (R1.3).
  BoolColumn get preLivre => boolean().withDefault(const Constant(false))();

  /// Modèle **favori** : affiché en tête de la librairie (R1.11–R1.14).
  /// Colonne dédiée, hors JSON [structure] : basculée depuis la carte de la
  /// liste sans réécrire la structure, et champ LWW distinct pour la sync
  /// (design §9.1). Préférence de librairie : non exportée, remise à `false` à
  /// la duplication et à l'import. Ajoutée en `schemaVersion` 3.
  BoolColumn get favori => boolean().withDefault(const Constant(false))();

  /// Structure complète du template, sérialisée en JSON :
  /// sections → blocs (classique | tableau) → champs typés + paramètres,
  /// valeurs PAR DÉFAUT des 4 attributs, références `scoreUuid` / `fondUuid`.
  TextColumn get structure => text()();

  DateTimeColumn get dateCreation => dateTime()();
  DateTimeColumn get dateMiseAJour => dateTime()();
}
