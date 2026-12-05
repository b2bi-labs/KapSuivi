import 'package:drift/drift.dart';

/// Requêtes favorites du module Documents : un filtre nommé, rappelable en deux
/// clics. Ajoutée en `schemaVersion` 8.
///
/// Table **sync-ready** (`uuid` UNIQUE, `dateCreation`, `dateMiseAJour`). Aucune
/// FK : les tags cités par le filtre le sont **par `uuid` dans le JSON** (une
/// référence logique, ignorée si le tag a disparu). Le [nom] n'est **pas**
/// unique en base : deux appareils peuvent créer le même nom ; l'interface
/// signale les doublons. Le data class généré s'appelle `RequeteDocument`.
@DataClassName('RequeteDocument')
class RequetesDocuments extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get uuid => text().unique()();

  TextColumn get nom => text()();

  /// `FiltreDocuments` encodé en JSON (versionné), tri compris.
  TextColumn get filtre => text()();

  DateTimeColumn get dateCreation => dateTime()();
  DateTimeColumn get dateMiseAJour => dateTime()();
}
