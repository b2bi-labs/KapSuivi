# Spec « documents » — Module Documents (liste filtrable des bilans)

> Périmètre : un nouvel item de navigation **Documents**, placé juste sous **Patients**, qui liste
> les documents de tous les patients et les filtre. **Aujourd'hui, le seul type de document est le
> bilan.** Les prescriptions d'exercice (Phase 4) s'y ajouteront comme un second type.
>
> Cas d'usage moteur : retrouver en un coup d'œil « les bilans à envoyer » (statut `a_envoyer`) sur
> les traitements encore actifs, sans ouvrir les patients un par un.
>
> Documents liés : `.kiro/specs/bilan/requirements.md` (R7 : statuts et tags de bilan),
> `.kiro/steering/sync-ready.md`, `.kiro/steering/evolution-donnees.md`.

## Glossaire

- **Document** : élément listé par le module. Aujourd'hui, un **bilan réalisé** (`bilans`).
- **Type** : nature d'un document. Valeur unique à ce jour : `bilan`.
- **État du document** : le **statut manuel** du bilan (À compléter / À finaliser / À envoyer / À jour,
  `StatutBilan`).
- **Tags du document** : tags de bilan (librairie `bilan_tags`).
- **Traitement parent** : le traitement qui contient le bilan.
- **État du traitement** : **actif** (`dateFin == null`) ou **clôturé**.
- **Tags du traitement** : tags de traitement (librairie `traitement_tags`, distincte des tags de bilan).
- **Filtre** : ensemble des critères appliqués à la liste.
- **Requête favorite** : filtre nommé et enregistré, rappelable en deux clics.

## Requirements

### Requirement 1 — Entrée de navigation

**User story :** En tant que kiné, je veux accéder à tous mes documents depuis la navigation principale.

#### Acceptance Criteria

1. The navigation principale SHALL contenir un item **« Documents »** placé **immédiatement après « Patients »**. Sur le `NavigationRail` (tablette, PC), **Patients et Documents** SHALL être en haut et **Base Bilan et Paramètres alignés en bas** du rail ; sur la `NavigationBar` (smartphone), l'ordre SHALL être Patients, Documents, Base Bilan, Paramètres.
2. The item SHALL utiliser une icône Material **outline** non sélectionné et **pleine** sélectionné (`description_outlined` / `description`).
3. The écran SHALL être une route du `ShellRoute` (`/documents`) : le rail reste visible.
4. WHEN l'écran est large (≥ 600 px) THEN il SHALL suivre la convention « sans AppBar » (`CorpsSansAppBar`, bande `primary` de 15 px) ; sur smartphone, l'AppBar SHALL rester.
5. The écran SHALL être protégé par le guard d'authentification comme les autres écrans.

### Requirement 2 — Liste des documents

**User story :** En tant que kiné, je veux voir mes bilans de tous les patients dans une seule liste.

#### Acceptance Criteria

1. The liste SHALL afficher **tous les bilans** de la base qui satisfont le filtre courant, sans filtre par défaut autre que ceux décrits en R3.
2. Each ligne SHALL afficher : le **titre** du bilan, le **patient** (« NOM Prénom », `PatientX.nomAffichage`), le **titre du traitement**, la **date** du bilan, le **statut** (pastille de couleur **et** texte, couleur de `StatutBilan`) et les **tags du bilan** (pastilles).
3. The liste SHALL être **triée par date, la plus récente en tête** par défaut ; le kiné SHALL pouvoir choisir le **critère de tri** (date, titre, patient) et disposer d'un **bouton qui inverse l'ordre** (flèche haut / bas, à côté du critère). En cas d'égalité, le tri secondaire SHALL être le titre puis l'`id`.
4. The écran SHALL afficher le **nombre de résultats** (« 12 documents »).
5. WHEN le kiné touche une ligne THEN le système SHALL **ouvrir le bilan** (écran plein écran existant, hors shell) ; au retour, le **filtre et la position de défilement** SHALL être conservés.
6. WHEN aucun document n'existe THEN l'écran SHALL afficher un état vide ; WHEN le filtre ne retourne rien THEN il SHALL afficher `AucunResultat` avec une action « Réinitialiser les filtres ».
7. The liste SHALL être **réactive** (stream Drift) : un changement de statut, de tag ou une suppression de bilan SHALL se refléter sans action du kiné.
8. The liste SHALL rester fluide avec plusieurs milliers de bilans (requête SQL filtrée et paginée par la liste paresseuse, pas de filtrage de toute la base en mémoire).

### Requirement 3 — Critères de filtre

**User story :** En tant que kiné, je veux combiner des critères pour isoler les documents utiles.

#### Acceptance Criteria

1. The filtre SHALL combiner les critères par un **ET** logique. Un critère vide est **inactif**.
2. **Type** : champ **fixé à « Bilan »**, affiché dans la section Document, non modifiable (il n'existe pas d'autre type). Il ne filtre rien ; le modèle de filtre porte déjà un ensemble de types pour la Phase 4.
3. **État du document (statut)** : sélection multiple parmi les 4 statuts (**OU** entre les valeurs cochées).
4. **Tags du document** : sélection multiple parmi les tags de bilan, avec le choix **« au moins un »** (OU, défaut) ou **« tous »** (ET). Option « Sans tag ».
5. **Nom** : texte libre, filtrage **en direct**, **insensible à la casse et aux accents** (`TextUtils.correspond`), appliqué au **titre du bilan uniquement** (pour chercher un patient, on passe par l'écran Patients).
6. **Date** : période sur la **date du bilan** avec une borne de début et/ou de fin (incluses, facultatives), saisies dans deux champs. Un **bouton segmenté** propose « Plus de 7 jours » et « Plus de 30 jours » (date du bilan au plus égale à aujourd'hui moins N jours, ce jour inclus), neutre au repos. Choisir un raccourci **remplit les champs** avec les dates correspondantes ; toucher le segment actif le désélectionne et vide les champs ; modifier une date transforme la période en bornes ordinaires.
7. **État du traitement parent** : Actif / Clôturé / Tous (défaut : **Tous**).
8. **Tags du traitement parent** : sélection multiple parmi les tags de traitement, avec le choix « au moins un » (défaut) ou « tous ». Option « Sans tag ».
9. The tags de traitement et les tags de bilan SHALL être présentés dans **deux sections distinctes et nommées sans ambiguïté** (« Tags du document » / « Tags du traitement »).
10. The documents des patients **archivés** SHALL être **exclus** de la liste (comme la liste des patients) ; aucun critère n'est proposé pour les inclure.
11. WHEN un tag choisi dans le filtre est supprimé de la librairie THEN le critère SHALL ignorer ce tag (sans erreur) et l'interface SHALL le signaler dans une requête favorite concernée (« tag supprimé »).
12. The kiné SHALL pouvoir **réinitialiser** tous les critères en un geste.

### Requirement 4 — Interface de filtrage

**User story :** En tant que kiné, je veux filtrer vite, y compris sur une tablette.

#### Acceptance Criteria

1. The champ **Nom** (`AppSearchField`) SHALL être **toujours visible** en tête de liste.
2. The autres critères SHALL être accessibles depuis un bouton **« Filtres »** qui porte une **pastille avec le nombre de critères actifs**.
3. WHEN l'écran est large THEN les critères SHALL s'afficher dans un **panneau latéral** (ou une barre de filtres) à côté de la liste ; WHEN l'écran est étroit THEN ils SHALL s'ouvrir dans un **modal** (`showAppFormModal`, jamais `showDialog` / `showModalBottomSheet` direct).
4. The critères actifs SHALL être résumés par des **puces retirables** sous la barre (ex. « À envoyer ✕ », « Traitement actif ✕ »), de sorte que le filtre courant soit lisible sans ouvrir le panneau.
5. The application d'un critère SHALL être **immédiate** (pas de bouton « Appliquer »).
6. The sélection de couleurs et de tags SHALL reprendre l'apparence existante des tags (pastille colorée) ; un statut est signalé par la couleur **et** le texte.
7. The libellé de chaque critère SHALL être au-dessus de sa zone de saisie (règle design : libellé au-dessus).
8. The interface SHALL respecter `showAppSnackBar` pour tout retour (enregistrement d'une requête, suppression).

### Requirement 5 — Requêtes favorites

**User story :** En tant que kiné, je veux retrouver une requête de filtrage en deux clics.

#### Acceptance Criteria

1. The écran SHALL contenir un bouton **« Favoris »** (icône étoile) toujours visible, à côté du bouton « Filtres ».
2. WHEN le kiné touche « Favoris » THEN un **menu** SHALL lister les requêtes enregistrées (nom, tri alphabétique) ; WHEN il touche l'une d'elles THEN le filtre courant SHALL être **remplacé** par celui de la requête (**2 clics** : ouvrir le menu, choisir).
3. The menu SHALL proposer **« Enregistrer le filtre actuel… »** : un modal (`showAppFormModal`) demande un **nom** (obligatoire, 1 à 60 caractères après `trim`) et enregistre le filtre courant **avec son tri**.
4. WHEN le nom saisi existe déjà (comparaison insensible à la casse et aux accents) THEN le formulaire SHALL le signaler et proposer de **remplacer** la requête existante ; l'unicité n'est **pas** imposée en base.
5. WHEN une requête favorite est appliquée THEN son **nom** SHALL s'afficher dans la barre (« Requête : À envoyer ») ; WHEN le kiné modifie ensuite un critère THEN le nom SHALL passer à « modifiée » et une action **« Mettre à jour la requête »** SHALL être proposée.
6. The kiné SHALL pouvoir **renommer** et **supprimer** une requête depuis le menu (suppression avec confirmation `AlertDialog.adaptive`).
7. WHEN aucune requête n'est enregistrée THEN le menu SHALL afficher seulement « Enregistrer le filtre actuel… » (désactivé si le filtre est vide).
8. The requête favorite SHALL stocker **les critères et le tri**, **pas** les résultats : appliquée plus tard, elle SHALL donner la liste **à jour**.
9. The période de date d'une requête SHALL pouvoir être enregistrée en **relatif** (« Plus de 30 jours ») ou **absolue** (dates fixes) ; un raccourci relatif choisi est conservé relatif.
10. The système SHALL NOT livrer de raccourci intégré dans cette version : le kiné crée ses requêtes. Un favori livré par défaut en base pourra être ajouté plus tard (à étudier avec la synchronisation, pour éviter les doublons entre appareils).

### Requirement 6 — Mémoire du filtre

**User story :** En tant que kiné, je ne veux pas perdre mon filtre en naviguant.

#### Acceptance Criteria

1. The filtre courant SHALL être conservé **en mémoire** (provider Riverpod) tant que l'application est ouverte : changer d'onglet du rail ou ouvrir un bilan puis revenir SHALL le restituer.
2. The filtre courant SHALL **ne pas** être persisté entre deux lancements : l'écran s'ouvre sans filtre après un démarrage à froid.
3. WHEN la session est verrouillée puis déverrouillée THEN le filtre SHALL être restitué tel quel (l'écran reste monté sous la surcouche de verrouillage).

### Requirement 7 — Données et sécurité

**User story :** En tant que kiné, je veux que ce module ne dégrade ni la sécurité ni l'intégrité des données.

#### Acceptance Criteria

1. The module SHALL NOT envoyer, partager ni exporter de donnée : lecture seule de la base chiffrée, aucun réseau.
2. The table des requêtes favorites SHALL être **sync-ready** (`uuid` UNIQUE, `dateCreation`, `dateMiseAJour`), dans la base chiffrée. Les références de tags dans le filtre SHALL se faire par **`uuid`**.
3. The nom d'une requête et le texte du critère « Nom » pouvant contenir un nom de patient, ils SHALL rester **dans la base chiffrée** uniquement (jamais en secure storage en clair, jamais dans un journal).
4. The ajout de la table SHALL passer par une **migration de schéma rétrocompatible** (`schemaVersion` 7 → 8), testée avec des données (`.kiro/steering/evolution-donnees.md`).
5. The format JSON du filtre SHALL porter une **clé `version`** et être **lu de façon tolérante** (clé inconnue ignorée, version plus ancienne migrée à la lecture, JSON illisible → filtre vide sans plantage).
6. The suppression d'une requête SHALL être un `DELETE` physique **déclaré en dette D14** dans `sync-ready.md` (tombstone à poser avant la Phase 3).
7. The sauvegarde `.ksbak` SHALL inclure la table (elle fait partie de la base) ; une sauvegarde de schéma 7 SHALL rester restaurable (la table apparaît vide après migration).

### Requirement 8 — Accessibilité et robustesse

#### Acceptance Criteria

1. Chaque ligne de la liste SHALL être entièrement cliquable, avec libellé sémantique (« Bilan {titre}, {patient}, {statut} »).
2. WHEN la base se met à jour pendant la saisie du filtre THEN la saisie SHALL rester fluide (anti-rebond ~200 ms sur le champ Nom).
3. WHEN le traitement parent d'un bilan est supprimé THEN le bilan disparaît de la liste (suppression en cascade existante) sans erreur.

## Hors périmètre (v1)

- Changement de statut ou de tags **depuis la liste** : on ouvre le bilan pour le modifier.
- Export de la liste, impression, envoi groupé.
- Type « prescription » (Phase 4) : prévu dans le modèle de filtre, pas dans l'interface.
- Recherche dans le **contenu** des champs d'un bilan.
- Réorganisation manuelle des favoris, dossiers de favoris.
- Synchronisation des requêtes (Phase 3, prévue par la convention sync-ready).

## Décisions (5 décembre 2026)

- Pas d'action rapide sur une ligne : on ouvre le bilan pour changer son statut.
- Documents des patients archivés exclus.
- Pas de raccourci intégré : le kiné enregistre ses requêtes ; un favori livré par défaut en base est envisagé plus tard.
- Filtre gardé en mémoire seulement (pas entre deux lancements).
- Le critère « Nom » porte sur le titre du bilan.
- Navigation : Base Bilan et Paramètres en bas du rail ; bouton d'inversion de l'ordre de tri.
