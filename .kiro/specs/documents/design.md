# Design — Module Documents

Référence : `requirements.md` de ce dossier. Les numéros R… renvoient à ses critères.

## 1. Vue d'ensemble

```
features/documents/
├── data/
│   ├── models/
│   │   ├── requete_document.dart        # Table Drift `requetes_documents` (sync-ready)
│   │   ├── filtre_documents.dart        # FiltreDocuments + enums (Dart pur, JSON v1)
│   │   └── type_document.dart           # enum TypeDocument { bilan } (Dart pur)
│   └── repositories/
│       ├── documents_repository.dart    # Requête filtrée (stream) → List<LigneDocument>
│       └── requete_document_repository.dart # CRUD des favoris + provider
└── presentation/
    ├── providers/filtre_documents_provider.dart  # Filtre courant + tri + requête active (mémoire)
    ├── screens/documents_screen.dart
    └── widgets/
        ├── ligne_document.dart          # Carte d'une ligne
        ├── panneau_filtres.dart         # Critères (panneau latéral / modal)
        ├── puces_filtre.dart            # Résumé retirable du filtre actif
        ├── menu_favoris.dart            # Menu étoile + raccourcis intégrés
        └── requete_form.dart            # Nom d'une requête (création / renommage / remplacement)
```

Modifs hors feature : `app_shell.dart` (item de rail), `app_router.dart` (route dans le `ShellRoute`),
`app_database.dart` (table, migration v8, index), `sync-ready.md`, `structure.md`, `product.md`.

Constat : `AppRoutes.documents = '/documents'` existe déjà dans `app_router.dart` mais n'est utilisée
nulle part ; on la réutilise.

## 2. Navigation (R1)

`app_shell.dart` : insérer la destination entre Patients et Base Bilan.

| Index | Item | Route |
|---|---|---|
| 0 | Patients | `/patients` |
| 1 | **Documents** | `/documents` |
| 2 | Base Bilan | `/base-bilan` |
| 3 | Paramètres | `/settings` |

`_selectedIndex` : `/documents` → 1, `/base-bilan` → 2, `/settings` → 3, sinon 0.
Sur smartphone, la `NavigationBar` passe à 4 destinations (admis par Material 3).

**Rail : Base Bilan et Paramètres en bas.** `NavigationRail` n'a pas de zone « bas » native pour ses
destinations (`trailing` n'est pas sélectionnable). Le rail est donc composé à la main (`_RailLateral`) :
colonne `primary` de largeur 80 avec `leading` (horloge, logo), puis Patients et Documents, un `Spacer`,
puis Base Bilan et Paramètres. Chaque entrée reprend le rendu du rail Material 3 (pastille `secondary`,
icône outline / pleine, libellé sous l'icône, curseur main, `Semantics(selected)`). Les destinations
sont deux listes : `_haut` et `_bas`; l'index global reste celui du tableau ci-dessus.

## 3. Modèle de filtre (Dart pur)

`FiltreDocuments` est **immuable**, avec `copyWith`, `==`/`hashCode`, `estVide`, `nombreCriteresActifs`,
`encode()` / `decode()` (JSON, clé `version: 1`). Il est **indépendant de Flutter** et testable seul,
comme `ScoreDefinition`.

```dart
class FiltreDocuments {
  final Set<TypeDocument> types;            // vide = tous
  final Set<StatutBilan> statuts;           // vide = tous (OU)
  final Set<String> tagsDocumentUuid;       // vide = inactif
  final ModeTags modeTagsDocument;          // auAMoinsUn | tous
  final bool sansTagDocument;
  final String nom;                         // titre du bilan
  final PeriodeDate? periode;               // absolue ou relative
  final EtatTraitement etatTraitement;      // tous | actif | cloture
  final Set<String> tagsTraitementUuid;
  final ModeTags modeTagsTraitement;
  final bool sansTagTraitement;
  final TriDocuments tri;                   // date (défaut) | titre | patient
  final bool ordreInverse;                  // faux = date décroissante, titre / patient A→Z ; vrai = inverse
}
```

`PeriodeDate` : `{ debut?, fin?, relatif? }` où `relatif` ∈ `plus7j | plus30j` (documents anciens : date au plus égale à aujourd'hui moins N jours, ce jour inclus ; les anciens codes `7j`, `30j`, `3mois`, `annee` sont ignorés à la lecture). Un relatif est
**résolu à l'exécution** (R5.9) ; il prime sur `debut`/`fin` à la lecture.

Règles de lecture JSON (R7.5) : `version` absente ou 1 → format courant ; énumérations lues par
code avec repli sur la valeur par défaut ; clés inconnues ignorées ; JSON invalide → `FiltreDocuments()`.
Le tri est stocké **dans** le filtre pour que la requête favorite le porte (R5.3).

## 4. Requête de lecture

Une seule requête SQL (Drift `customSelect` ou jointures typées) renvoie des `LigneDocument`
(bilan + patient + traitement + tags agrégés), observée par `.watch()` (R2.7).

```sql
SELECT b.uuid, b.titre, b.date, b.statut,
       t.uuid AS traitement_uuid, t.titre AS traitement_titre, t.date_fin,
       p.uuid AS patient_uuid, p.nom, p.prenom
FROM bilans b
JOIN traitements t ON t.uuid = b.traitement_uuid
JOIN patients    p ON p.uuid = t.patient_uuid
WHERE <prédicats dynamiques>
ORDER BY <tri>, b.titre, b.id
```

Prédicats (tous optionnels, combinés par ET) :

| Critère | Prédicat |
|---|---|
| Patient actif | `p.archive = 0` (toujours) |
| Statut | `b.statut IN (?, …)` |
| Date | `b.date >= ?` et `b.date < ?` (fin exclusive = jour suivant 00:00, borne incluse côté utilisateur) |
| État traitement | `t.date_fin IS NULL` / `IS NOT NULL` |
| Tags bilan, « au moins un » | `EXISTS (SELECT 1 FROM bilan_tag_liens l WHERE l.bilan_uuid = b.uuid AND l.tag_uuid IN (…))` |
| Tags bilan, « tous » | `(SELECT COUNT(DISTINCT l.tag_uuid) FROM bilan_tag_liens l WHERE l.bilan_uuid = b.uuid AND l.tag_uuid IN (…)) = n` |
| Sans tag | `NOT EXISTS (SELECT 1 FROM bilan_tag_liens l WHERE l.bilan_uuid = b.uuid)` |
| Tags traitement | idem sur `traitement_tag_liens` / `t.uuid` |
| Nom | filtre **en Dart** (voir ci-dessous) |

**Nom, casse et accents.** SQLite ne sait pas comparer sans accents ; `TextUtils.correspond` est en Dart.
Décision : la requête SQL applique tous les autres critères, puis le **nom** est filtré en Dart sur les
lignes déjà réduites (titre du bilan). Le coût reste borné par les autres critères et par le
volume d'un cabinet solo (milliers, pas centaines de milliers). Si la mesure montre un problème, on
ajoutera une colonne normalisée plus tard (migration additive).

**Tags d'une ligne.** Les tags de bilan affichés sont chargés par une seconde requête groupée
(`bilan_tag_liens` ⨝ `bilan_tags` pour les uuid de bilans retournés) puis rattachés aux lignes,
plutôt que par `GROUP_CONCAT` (évite de parser du texte, garde la couleur et l'ordre).

**Index.** Tous les accès existants passent par `uuid`. Ajouter à la migration (additif, sans effet de
bord) : `CREATE INDEX IF NOT EXISTS idx_bilans_traitement ON bilans(traitement_uuid)`,
`idx_bilans_statut_date ON bilans(statut, date)`, et vérifier l'existence d'un index sur
`bilan_tag_liens(tag_uuid)` et `traitement_tag_liens(tag_uuid)`. À confirmer à l'implémentation
(`EXPLAIN QUERY PLAN`) avant d'ajouter quoi que ce soit.

## 5. Requêtes favorites — table `requetes_documents` (schéma 8)

| Colonne | Type | Notes |
|---|---|---|
| id | int | PK locale AUTOINCREMENT |
| uuid | text | UNIQUE, UUID v4 |
| nom | text | 1 à 60 caractères, **non unique en base** (R5.4) |
| filtre | text | JSON `FiltreDocuments` v1 (inclut le tri) |
| dateCreation, dateMiseAJour | DateTime | à chaque écriture |

Sync-ready : aucune FK entre tables (les tags sont référencés **dans le JSON** par uuid, ce qui est
une référence logique, comme `ligneeUuid`). Rien n'empêche l'ajout futur de HLC / tombstone.

**Migration `from < 8`** : `m.createTable(requetesDocuments)` + index de §4. Aucune donnée existante à
remplir. **Test** : base de schéma 7 créée à la main avec des bilans, traitements et tags → ouverture
→ `schemaVersion` 8, table présente et vide, données intactes, FK par `uuid` intègres
(`PRAGMA foreign_key_check`), index présents. Restauration d'un `.ksbak` de schéma 7 vérifiée.

`RequeteDocumentRepository` : `watchAll()` (tri alphabétique insensible aux accents, fait en Dart),
`creer(nom, filtre)`, `remplacer(uuid, filtre)`, `renommer(uuid, nom)`, `supprimer(uuid)` (`DELETE`,
dette D14). Providers : `requeteDocumentRepositoryProvider`, `requetesDocumentsProvider` (stream).

## 6. État de l'écran

`filtreDocumentsProvider` (`NotifierProvider<…, EtatFiltre>`) :

```dart
class EtatFiltre {
  final FiltreDocuments filtre;
  final String? requeteUuid;       // requête favorite appliquée, null sinon
  final FiltreDocuments? reference; // filtre au moment de l'application, pour détecter « modifiée »
}
```

- `appliquerRequete(requete)` : `filtre = requete.filtre`, `reference = filtre`, `requeteUuid = uuid`.
- Toute modification d'un critère : `filtre` change ; « modifiée » = `filtre != reference` (R5.5).
- `reinitialiser()` : filtre vide, `requeteUuid = null`.
- Le provider vit pour toute la session (non `autoDispose`) : restitution après navigation et
  verrouillage (R6.1, R6.3). Rien n'est persisté (R6.2).

`documentsProvider` dérive de `filtreDocumentsProvider` : il observe le stream de §4. Le critère Nom
est **anti-rebondi** (~200 ms) dans le champ avant d'écrire dans le provider (R8.2).

Un tag supprimé (R3.11) : `documentsProvider` croise `tagsDocumentUuid` avec la librairie et **ignore**
les uuid inconnus ; le panneau les affiche en « tag supprimé » (puce grisée) pour une requête active.

## 7. Interface

**Écran large (≥ 600 px).** `CorpsSansAppBar` puis une ligne : `AppSearchField` (Nom) · bouton
**Filtres** (pastille = `nombreCriteresActifs`) · bouton **Favoris** (étoile) · menu de tri. Dessous,
la rangée de **puces** du filtre actif et le compteur. À partir de ~1100 px, les critères sont dans un
**panneau latéral permanent** à gauche de la liste ; en dessous, ils s'ouvrent via `showAppFormModal`
(`scrollable: false` si le contenu gère son défilement).

**Smartphone.** AppBar « Documents » ; mêmes éléments, critères en modal (bottom sheet).

**Panneau de critères**, dans cet ordre, sections titrées :
1. Document : Statut (puces à bascule colorées), Tags du document (puces + « Au moins un / Tous » via `ChoixCompact` + « Sans tag »), Date (raccourcis + deux champs `DateInputFormatter`), Type (masqué tant qu'un seul type existe).
2. Traitement : État (bouton segmenté Tous / Actif / Clôturé, coche réservée, largeur stable), Tags du traitement (même composant que les tags du document).
3. Pied : **Réinitialiser**.

**Ligne de document** (`AppCard`) : titre en `titleSmall`, sous-titre « NOM Prénom · titre du traitement »,
à droite date et pastille de statut (couleur + texte) ; tags de bilan en `Wrap` sous le sous-titre ;
puce discrète « Traitement clôturé » si besoin. Tap → `context.push` vers
`/patients/:patientUuid/traitements/:traitementUuid/bilans/:bilanUuid` (route existante).

**Menu Favoris.** `MenuAnchor` (ou `PopupMenuButton`), éléments : requêtes
enregistrées (nom + menu « ⋮ » renommer / supprimer), puis « Enregistrer le filtre actuel… » et, si une
requête est appliquée et modifiée, « Mettre à jour « {nom} » ». Le formulaire de nom passe par
`showAppFormModal`. La suppression passe par `AlertDialog.adaptive`.

**Tri.** Un menu du critère (date, titre, patient) et, à côté, un **bouton d'inversion** (flèche haut /
bas, infobulle « Inverser l'ordre ») ; les deux sont portés par le filtre, donc par une requête favorite.

## 8. Choix et alternatives écartées

| Décision | Alternative | Raison |
|---|---|---|
| Filtre en JSON versionné dans une colonne | Une colonne ou une table par critère | Les critères évolueront (type prescription, nouveaux champs) ; le JSON versionné suit la règle des autres formats persistants |
| Tags référencés par uuid dans le JSON | Table de liaison requête ↔ tag | Pas de FK, pas de cascade à gérer ; un tag supprimé est simplement ignoré |
| Nom filtré en Dart après SQL | Colonne normalisée ou FTS | Volume faible, recherche insensible aux accents déjà réalisée par `TextUtils` ; évite une migration et du stockage dupliqué |
| Filtre en mémoire seulement | Persistance du dernier filtre | Évite un écran qui s'ouvre filtré sans explication (Q4) |
| Aucun favori livré | Requête « À envoyer » semée en base | Un semis créerait des doublons entre appareils à la synchronisation ; à reprendre avec la Phase 3 |
| Table dédiée `requetes_documents` | Réglage en secure storage | Les requêtes font partie des données du kiné : chiffrées, sauvegardées, synchronisables |

## 9. Risques

- **Index manquants** : la liste croise `bilans`, `traitements`, `patients` et deux tables de liens ; à mesurer sur une base de test volumineuse (≥ 5 000 bilans) avant livraison.
- **Décalage d'index du rail** : tout code qui suppose 3 destinations doit être revu.
- **Ambiguïté des deux familles de tags** : libellés et sections explicites (R3.9) ; à valider à l'usage sur tablette.
