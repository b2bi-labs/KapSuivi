import 'package:drift/drift.dart';

/// Informations du praticien (usage solo : une seule ligne — table singleton).
///
/// Ces données alimenteront notamment l'en-tête des documents PDF (phases 4-5).
/// Le data class généré s'appellera [Praticien].
class Praticiens extends Table {
  /// Toujours 1 : garantit une ligne unique (singleton).
  IntColumn get id => integer().withDefault(const Constant(1))();

  /// Identité stable (UUID v4, sync-ready) : la ligne unique converge entre
  /// appareils malgré le singleton `id = 1`.
  TextColumn get uuid => text().unique()();

  /// NOM Prénom du praticien (obligatoire).
  TextColumn get nomPrenom => text()();

  /// Profession (obligatoire).
  TextColumn get profession => text()();

  TextColumn get adresse => text().nullable()();
  TextColumn get telephone => text().nullable()();

  /// Messagerie sécurisée de santé (MSSanté).
  TextColumn get messagerieSecurisee => text().nullable()();

  TextColumn get courriel => text().nullable()();

  /// Numéro ADELI.
  TextColumn get numeroAdeli => text().nullable()();

  /// Numéro RPPS.
  TextColumn get numeroRpps => text().nullable()();

  /// Chemin relatif vers l'image de signature chiffrée (ex: `signatures/praticien.enc`).
  TextColumn get signaturePath => text().nullable()();

  DateTimeColumn get dateCreation => dateTime()();
  DateTimeColumn get dateMiseAJour => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
