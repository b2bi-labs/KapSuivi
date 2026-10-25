import 'package:drift/drift.dart';

/// Table patients pour Drift (SQLite chiffré).
/// Le data class généré s'appellera [Patient].
///
/// Les champs sont organisés en 3 blocs métier :
///  - Administratif : nom, prénom, DDN, NIR, email, genre
///  - Données de santé : médecin traitant, antécédents patient/familiaux, traitements
///  - Mode de vie : activité/profession, loisirs, habitudes de consommation
class Patients extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get uuid => text().unique()();

  // ── Administratif ─────────────────────────────────────────────────────────
  TextColumn get nom => text()();
  TextColumn get prenom => text()();
  DateTimeColumn get dateNaissance => dateTime()();
  TextColumn get numeroSecu => text().nullable()();
  TextColumn get email => text().nullable()();

  /// Genre : 'M', 'F', 'ND' (non déterminé), ou null si jamais renseigné.
  TextColumn get sexe => text().nullable()();

  // ── Données de santé ────────────────────────────────────────────────────
  TextColumn get medecinTraitant => text().nullable()();
  TextColumn get antecedents => text().nullable()();
  TextColumn get antecedentsFamiliaux => text().nullable()();
  TextColumn get traitementsEnCours => text().nullable()();

  // ── Mode de vie ───────────────────────────────────────────────────────────
  TextColumn get activiteProfession => text().nullable()();
  TextColumn get loisirs => text().nullable()();
  TextColumn get habitudesConsommation => text().nullable()();

  // ── Média / métadonnées ────────────────────────────────────────────────
  /// Chemin relatif vers la photo avatar (ex: `avatars/<uuid>.jpg`)
  TextColumn get avatarPath => text().nullable()();

  DateTimeColumn get dateCreation => dateTime()();
  DateTimeColumn get dateMiseAJour => dateTime()();
  BoolColumn get archive => boolean().withDefault(const Constant(false))();
}
