import 'package:drift/drift.dart';

/// Pass de sauvegarde actif : **singleton** (une seule ligne, `id = 1`), sur le
/// modèle de `praticiens`. Spec `sauvegarde-restauration`, design §2.2.
///
/// Sync-ready : `uuid` stable (change à chaque régénération) + dates. Le pass
/// est synchronisé entre appareils ; il n'y a pas de suppression, donc pas de
/// tombstone. Les données sont protégées par le chiffrement de la base.
@DataClassName('PassSauvegardeLigne')
class PassSauvegardes extends Table {
  @override
  String get tableName => 'pass_sauvegarde';

  /// Toujours 1 : garantit une ligne unique.
  IntColumn get id => integer().withDefault(const Constant(1))();

  /// Identité du pass ; seule valeur inscrite en clair dans un `.ksbak`.
  TextColumn get uuid => text().unique()();

  /// Secret : 26 caractères Crockford Base32 normalisés, sans somme de contrôle.
  TextColumn get secret => text()();

  DateTimeColumn get dateCreation => dateTime()();
  DateTimeColumn get dateMiseAJour => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Identité de cette installation : **singleton**, une seule ligne (`id = 1`).
///
/// `instanceId` est l'UUID v4 stable de la ligne (rôle du `uuid` sync-ready). Il
/// n'est **jamais** repris d'une sauvegarde : une restauration en crée un
/// nouveau (R8.11), et la synchronisation refuse toute fusion entre deux
/// `instanceId` différents (spec synchronisation, R6).
@DataClassName('InstanceLigne')
class Instances extends Table {
  @override
  String get tableName => 'instance';

  IntColumn get id => integer().withDefault(const Constant(1))();
  TextColumn get instanceId => text().unique()();

  DateTimeColumn get dateCreation => dateTime()();
  DateTimeColumn get dateMiseAJour => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
