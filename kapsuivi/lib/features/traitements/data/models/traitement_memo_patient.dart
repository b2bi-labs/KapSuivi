import 'package:drift/drift.dart';
import 'traitement.dart';

/// Attribut **mémo** d'un champ de la fiche patient, propre à un traitement
/// (spec `memo-suivi`, §2.1). Ajoutée en `schemaVersion` 9.
///
/// Une ligne par couple (traitement, champ), **même quand [actif] est faux** :
/// désactiver ne supprime jamais la ligne (compatible avec les tombstones de la
/// Phase 3). Basculer = écrire la ligne (création si absente, sinon mise à jour
/// de [actif] et de `dateMiseAJour`). L'absence de ligne vaut « non mémo ».
///
/// Table **sync-ready** : `uuid` UNIQUE, FK par `uuid`, `dateCreation` /
/// `dateMiseAJour`. Le data class généré s'appelle `MemoPatient`.
@DataClassName('MemoPatient')
class TraitementMemoPatient extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get uuid => text().unique()();

  /// Traitement propriétaire (FK par uuid → `traitements.uuid`).
  TextColumn get traitementUuid =>
      text().references(Traitements, #uuid, onDelete: KeyAction.cascade)();

  /// Clé stable du champ de la fiche patient (`ChampPatientMemo.cle`), jamais le
  /// nom de colonne SQL : renommer une colonne ne casse pas les lignes.
  TextColumn get champPatient => text()();

  BoolColumn get actif => boolean().withDefault(const Constant(false))();

  DateTimeColumn get dateCreation => dateTime()();
  DateTimeColumn get dateMiseAJour => dateTime()();

  @override
  List<Set<Column>> get uniqueKeys => [
        {traitementUuid, champPatient},
      ];
}
