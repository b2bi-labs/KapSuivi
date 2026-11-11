import 'package:drift/drift.dart';
import 'bilan.dart';

/// Librairie de **tags de bilan** — distincte des tags de traitement (R7.8),
/// même patron (nom + couleur ARGB).
///
/// Table **sync-ready**. Le data class généré s'appellera `BilanTag`.
class BilanTags extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get uuid => text().unique()();

  TextColumn get nom => text()();

  /// Couleur stockée en entier ARGB (ex. 0xFF005F73).
  IntColumn get couleur => integer()();

  DateTimeColumn get dateCreation => dateTime()();
  DateTimeColumn get dateMiseAJour => dateTime()();
}

/// Liaison N-N entre bilans et tags de bilan.
///
/// FK par **`uuid`** (règle sync-ready : les liens métier convergent par uuid,
/// jamais par `id` — cf. `.kiro/steering/sync-ready.md`). La PK composite est
/// (bilanUuid, tagUuid) ; la ligne porte en plus sa propre identité stable
/// (`uuid`) et ses dates, pour la synchronisation (Phase 3).
class BilanTagLiens extends Table {
  TextColumn get uuid => text().unique()();

  TextColumn get bilanUuid =>
      text().references(Bilans, #uuid, onDelete: KeyAction.cascade)();
  TextColumn get tagUuid =>
      text().references(BilanTags, #uuid, onDelete: KeyAction.cascade)();

  DateTimeColumn get dateCreation => dateTime()();
  DateTimeColumn get dateMiseAJour => dateTime()();

  @override
  Set<Column> get primaryKey => {bilanUuid, tagUuid};
}
