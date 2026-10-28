import 'package:drift/drift.dart';
import '../../../traitements/data/models/traitement.dart';

/// **Session de suivi** : une prise de valeurs d'indicateurs **hors bilan**,
/// rattachée à un traitement et datée (R9.6).
///
/// La table est **créée dès la Phase 2a** (structure sync-ready complète) pour
/// que [SuiviValeurs] et la vue `v_valeurs_indicateur` soient fonctionnelles,
/// mais son **usage** (saisie hors bilan via l'onglet Suivi) n'est branché qu'en
/// **Phase 2c**. Design §5, §7.
///
/// Table **sync-ready**. FK par **`uuid`**. Le data class généré s'appellera
/// `SessionSuivi`.
class SessionsSuivi extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get uuid => text().unique()();

  /// Traitement propriétaire (FK par uuid → `traitements.uuid`).
  TextColumn get traitementUuid =>
      text().references(Traitements, #uuid, onDelete: KeyAction.cascade)();

  /// Date de la prise de valeurs.
  DateTimeColumn get dateSuivi => dateTime()();

  DateTimeColumn get dateCreation => dateTime()();
  DateTimeColumn get dateMiseAJour => dateTime()();
}

/// Valeur d'un indicateur saisie **hors bilan**, dans une session de suivi
/// (R9.6, Phase 2c). Même stockage hybride que `bilan_valeurs` (design §8.1).
///
/// Table **sync-ready**. FK par **`uuid`** (→ `sessionsSuivi.uuid`). Le data
/// class généré s'appellera `SuiviValeur`.
class SuiviValeurs extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get uuid => text().unique()();

  /// Session de suivi propriétaire (FK par uuid → `sessions_suivi.uuid`).
  TextColumn get sessionSuiviUuid =>
      text().references(SessionsSuivi, #uuid, onDelete: KeyAction.cascade)();

  /// Lignée du champ valué (FK logique → `traitementChampsBilan.ligneeUuid`).
  TextColumn get ligneeUuid => text()();

  TextColumn get typeValeur => text()();
  RealColumn get valeurNum => real().nullable()();
  TextColumn get valeurData => text().nullable()();

  /// Date de la valeur (portée aussi au niveau session ; conservée ici pour
  /// l'uniformité de lecture via la vue).
  DateTimeColumn get date => dateTime()();

  DateTimeColumn get dateCreation => dateTime()();
  DateTimeColumn get dateMiseAJour => dateTime()();

  @override
  List<Set<Column>> get uniqueKeys => [
        {sessionSuiviUuid, ligneeUuid},
      ];
}
