import 'package:drift/drift.dart';
import 'traitement.dart';

/// Note du **fil de suivi** d'un traitement (spec `suivi`, §2.1) : message
/// envoyé par le kiné, texte et/ou une photo. Ajoutée en `schemaVersion` 9.
///
/// Les événements du fil (bilan créé, mesure suivie) sont **calculés** à la
/// lecture : aucune table ne les stocke.
///
/// - **Une photo au plus** par note ; plusieurs photos = plusieurs notes. Le
///   fichier chiffré est `media/suivi/<photoId>.enc` ([cheminPhoto]).
/// - [dateNote] (date d'envoi, affichée et utilisée pour l'ordre du fil) est
///   distincte de `dateCreation` : modifier une note ne la déplace pas.
/// - Au moins l'un de [texte] et [photoId] est renseigné (contrainte `CHECK`).
/// - Suppression **physique** (`DELETE`) en attendant les tombstones : dette
///   D13 de `.kiro/steering/sync-ready.md`.
///
/// Table **sync-ready** : `uuid` UNIQUE, FK par `uuid`, `dateCreation` /
/// `dateMiseAJour`. Le data class généré s'appelle `SuiviNote`.
@DataClassName('SuiviNote')
class SuiviNotes extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get uuid => text().unique()();

  /// Traitement propriétaire (FK par uuid → `traitements.uuid`).
  TextColumn get traitementUuid =>
      text().references(Traitements, #uuid, onDelete: KeyAction.cascade)();

  /// Date et heure d'envoi.
  DateTimeColumn get dateNote => dateTime()();

  /// Texte libre multiligne ; null pour une photo seule.
  TextColumn get texte => text().nullable()();

  /// Identifiant (uuid) du média chiffré ; null s'il n'y a pas de photo. La
  /// contrainte CHECK porte sur la ligne : texte ou photo, au moins l'un.
  // Auto-référence voulue : c'est l'écriture Drift d'un `CHECK` de colonne.
  TextColumn get photoId => text()
      .nullable()
      // ignore: recursive_getters
      .check(texte.isNotNull() | photoId.isNotNull())();

  DateTimeColumn get dateCreation => dateTime()();
  DateTimeColumn get dateMiseAJour => dateTime()();

  /// Chemin relatif (sans extension) du média chiffré de la photo [photoId].
  static String cheminPhoto(String photoId) => 'suivi/$photoId';
}
