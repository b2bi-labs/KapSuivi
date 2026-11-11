import 'package:drift/drift.dart';
import '../../../patients/data/models/patient.dart';

/// Table des traitements (épisodes de soin) rattachés à un patient.
class Traitements extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get uuid => text().unique()();

  /// Patient auquel ce traitement est rattaché (FK par uuid → `patients.uuid`,
  /// règle sync-ready : le lien converge entre appareils).
  TextColumn get patientUuid =>
      text().references(Patients, #uuid, onDelete: KeyAction.cascade)();

  TextColumn get titre => text()();
  DateTimeColumn get dateDebut => dateTime()();

  /// Null = traitement actif ; renseignée = traitement clôturé.
  DateTimeColumn get dateFin => dateTime().nullable()();

  TextColumn get notesLibres => text().nullable()();
  DateTimeColumn get dateCreation => dateTime()();
  DateTimeColumn get dateMiseAJour => dateTime()();
}

/// Table des tags de traitement configurables (nom + couleur).
class TraitementTags extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get uuid => text().unique()();
  TextColumn get nom => text()();

  /// Couleur stockée en entier ARGB (ex: 0xFF005F73).
  IntColumn get couleur => integer()();
  DateTimeColumn get dateCreation => dateTime()();
}

/// Table de liaison N-N entre traitements et tags.
///
/// FK par **`uuid`** (règle sync-ready). PK composite (traitementUuid, tagUuid).
class TraitementTagLiens extends Table {
  TextColumn get traitementUuid =>
      text().references(Traitements, #uuid, onDelete: KeyAction.cascade)();
  TextColumn get tagUuid =>
      text().references(TraitementTags, #uuid, onDelete: KeyAction.cascade)();

  @override
  Set<Column> get primaryKey => {traitementUuid, tagUuid};
}
