import 'package:drift/drift.dart';
import '../../../traitements/data/models/traitement.dart';

/// Définition de **tous les champs** connus d'un traitement (pas seulement les
/// indicateurs suivis) — design §3/§4.
///
/// La **définition** d'un champ (libellé, type, unité, params de rendu) est
/// **immuable** et stockée **une seule fois par lignée** (`ligneeUuid`) : elle
/// est constante sur toute la lignée, à travers les copies successives de
/// bilan. L'agencement (ordre, blocs, tableau) est figé **par bilan** dans
/// [Bilans.agencementSnapshot], pas ici.
///
/// Les attributs **`suivi`** et **`memo`** vivent ici (niveau **traitement**,
/// Lecture B — design §4/§6) : source de vérité unique pour toute la lignée.
/// À l'inverse, `desactive` / `invisiblePdf` sont portés par l'agencement du
/// bilan (niveau instance).
///
/// Table **sync-ready**. FK par **`uuid`** (jamais par `id`). Le data class
/// généré s'appellera `TraitementChampBilan`.
/// Réf. : `.kiro/specs/bilan/design.md` §3, §4, §7.
class TraitementChampsBilan extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get uuid => text().unique()();

  /// Traitement propriétaire (FK par uuid → `traitements.uuid`).
  TextColumn get traitementUuid =>
      text().references(Traitements, #uuid, onDelete: KeyAction.cascade)();

  /// Identité de **lignée** du champ : commune aux copies successives du même
  /// champ de bilan en bilan (continuité généalogique du suivi — design §2).
  /// Générée à l'instanciation-template, conservée à la copie.
  TextColumn get ligneeUuid => text()();

  /// Libellé affiché du champ (hérité du template à la création, immuable).
  TextColumn get libelle => text()();

  /// Type de champ : `TypeChamp.name` (texteCourt, texteLong, mesure, echelle,
  /// choixMultiple, choixUnique, listeDeroulante, photo, video, bodyChart,
  /// score). Source de vérité du type.
  TextColumn get type => text()();

  /// Unité fixée (pour les mesures), null sinon.
  TextColumn get unite => text().nullable()();

  /// Paramètres de rendu spécifiques au type (JSON) : options de liste, bornes
  /// et seuils d'échelle, cases/radios, etc. Immuable (hérité du template).
  TextColumn get paramsRendu => text().nullable()();

  /// Attribut **suivi** (niveau traitement) : déclenche l'affichage/agrégation
  /// rétroactif de l'historique. N'applicable qu'aux valeurs chiffrées (R6.6).
  BoolColumn get suivi => boolean().withDefault(const Constant(false))();

  /// Attribut **mémo** (niveau traitement) : épinglage pour l'onglet Mémo
  /// (Phase 2c ; ici seule la métadonnée est posée — R6.5).
  BoolColumn get memo => boolean().withDefault(const Constant(false))();

  /// Si `type = 'score'` : uuid du score d'origine en librairie (traçabilité).
  TextColumn get scoreUuid => text().nullable()();

  /// Si `type = 'score'` : copie **figée** de la définition du score à la
  /// naissance de la lignée (JSON), héritée par copie — gel au niveau lignée
  /// (design §9.4). Null pour les autres types.
  TextColumn get definitionScoreFigee => text().nullable()();

  DateTimeColumn get dateCreation => dateTime()();
  DateTimeColumn get dateMiseAJour => dateTime()();

  @override
  List<Set<Column>> get uniqueKeys => [
        {traitementUuid, ligneeUuid},
      ];
}

/// Un **bilan réalisé** : instance rattachée à un traitement, snapshot figé de
/// l'agencement d'un template (R7, R11.4).
///
/// L'**agencement** (ordre des sections, blocs et mise en forme tableau + liste
/// ordonnée des `ligneeUuid` composant le bilan, avec les attributs **par
/// bilan** `desactive` / `invisiblePdf`) est figé en **JSON** dans
/// [agencementSnapshot]. Les définitions de champs référencées vivent dans
/// [TraitementChampsBilan] (design §3). Deux invariants d'intégrité assurent la
/// cohérence des FK logiques JSON (création atomique, pas de suppression
/// orpheline — design §3.1).
///
/// Table **sync-ready**. FK par **`uuid`**. Le data class généré s'appellera
/// `Bilan`.
class Bilans extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get uuid => text().unique()();

  /// Traitement propriétaire (FK par uuid → `traitements.uuid`).
  TextColumn get traitementUuid =>
      text().references(Traitements, #uuid, onDelete: KeyAction.cascade)();

  /// Template d'origine (traçabilité ; non FK dure car le template peut être
  /// supprimé sans affecter le bilan — snapshot figé, R1.5).
  TextColumn get templateSourceUuid => text().nullable()();

  TextColumn get titre => text()();

  /// Date du bilan (par défaut le jour de création, modifiable — R7.3).
  DateTimeColumn get date => dateTime()();

  /// Statut manuel : 'a_completer' | 'a_finaliser' | 'a_envoyer' | 'a_jour'
  /// (R7.4/7.5). Aucune transition automatique en v1.
  TextColumn get statut =>
      text().withDefault(const Constant('a_completer'))();

  /// Agencement figé (JSON) : sections → blocs (classique|tableau) + liste
  /// ordonnée de { ligneeUuid, desactive, invisiblePdf }.
  TextColumn get agencementSnapshot => text()();

  DateTimeColumn get dateCreation => dateTime()();
  DateTimeColumn get dateMiseAJour => dateTime()();
}

/// Valeur saisie d'un champ **dans un bilan** (modèle relationnel, vraie FK).
///
/// Stockage hybride (design §8.1) :
///  - [typeValeur] : famille de stockage ('num' | 'texte' | 'choix' |
///    'choixMultiple' | 'medias' | 'bodyChart' | 'score'), commodité de lecture
///    (quelle colonne lire) ; voir `ValeurChamp` ;
///  - [valeurNum] : projection **requêtable** des valeurs **chiffrées
///    uniques** (mesure, échelle) — seul besoin des courbes de suivi ;
///  - [valeurData] : objet JSON pour tout le reste (texte, choix, médias, body
///    chart, score complet). Un score n'a **pas** de `valeurNum` : tout est en
///    `valeurData` (design §10.10).
///
/// Table **sync-ready**. FK par **`uuid`** (→ `bilans.uuid`). Le data class
/// généré s'appellera `BilanValeur`.
class BilanValeurs extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get uuid => text().unique()();

  /// Bilan propriétaire (FK par uuid → `bilans.uuid`).
  TextColumn get bilanUuid =>
      text().references(Bilans, #uuid, onDelete: KeyAction.cascade)();

  /// Lignée du champ valué (FK logique → `traitementChampsBilan.ligneeUuid`).
  TextColumn get ligneeUuid => text()();

  TextColumn get typeValeur => text()();
  RealColumn get valeurNum => real().nullable()();
  TextColumn get valeurData => text().nullable()();

  DateTimeColumn get dateCreation => dateTime()();
  DateTimeColumn get dateMiseAJour => dateTime()();

  @override
  List<Set<Column>> get uniqueKeys => [
        {bilanUuid, ligneeUuid},
      ];
}
