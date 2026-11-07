# Bilan — Design (modèle de données)

> Ce document fige les décisions de **modèle de données** de la fonction Bilan,
> en complément de `requirements.md`. Il couvre l'**identité des entités**, la
> **structure** (snapshot), le **stockage des valeurs**, le **suivi des
> indicateurs** et la **librairie** (templates / scores / fonds de body chart,
> §9). Toutes les tables respectent la convention **sync-ready**
> (`.kiro/steering/sync-ready.md`) : `uuid` métier + `dateCreation` +
> `dateMiseAJour`, l'`id` auto-incrémenté restant PK technique locale.
>
> Statut : **modèle validé** (décisions issues de la conception Phase 2a/2b).

## 1. Problème central : figer vs requêter

Un **bilan réalisé** est un **snapshot figé** vis-à-vis de son template
(R7.1, R11.4) : modifier un template/score/fond n'affecte pas les bilans déjà
réalisés. Un snapshot est idéal pour **figer et réafficher**, mais opaque pour
**interroger** une valeur dans le temps.

Le **suivi d'indicateurs** (R9) exige l'inverse : retrouver/trier/agréger les
valeurs d'un même indicateur **à travers les bilans** d'un traitement. R9.1
l'impose : historisation **requêtable**, « **pas uniquement dans le snapshot
figé** ». R9.6 ajoute les **prises de valeur hors bilan** (onglet Suivi,
Phase 2c).

**Décision :** on sépare **structure** (figée) et **valeurs** (requêtables), et
on adopte un **modèle hybride** pour la structure (voir §3).

## 2. Identité des entités — DEUX uuid

Chaque **champ** d'un bilan porte deux identifiants aux rôles orthogonaux (il
n'y a **pas** de troisième `champUuid` : abandonné car redondant) :

| Identifiant | Commun à… | Rôle |
|---|---|---|
| **`bilanUuid`** | tous les champs/valeurs de **ce** bilan | « dans quel bilan ? » (regroupe) |
| **`ligneeUuid`** | les copies successives du **même** champ, de bilan en bilan | « quel champ / quel indicateur ? » (identifie + relie dans le temps) |

### 2.1 Règle de génération des `ligneeUuid`

| Moment de création du champ | `ligneeUuid` |
|---|---|
| **Instanciation depuis template** — bilan initial complet **OU** import d'une section en enrichissement (R8.1) | **généré (neuf)** |
| **Copie de bilan** (intermédiaire/final, R8.4) | **conservé** (recopié du bilan source) |

Conséquences :
- Importer **deux fois la même section** → deux lignées distinctes (pas de
  collision ; deux champs distincts = comportement voulu).
- **Continuité du suivi = généalogique** : deux bilans ne partagent un
  indicateur que s'ils descendent l'un de l'autre par « Copier le bilan ». Deux
  bilans créés **indépendamment** depuis le même template ont des lignées
  différentes → pas la même courbe. **Règle d'usage** à exposer au kiné : pour
  chaîner un suivi, copier le bilan précédent.

## 3. Structure — modèle HYBRIDE (définition en table + agencement figé en JSON)

La structure est scindée en deux responsabilités :

- **Définition des champs** → **table** `traitement_champs_bilan` (niveau
  traitement, voir §4). Contient **tous** les champs connus du traitement, pas
  seulement les indicateurs suivis.
- **Agencement figé** → **JSON** dans `bilan.agencementSnapshot` : ordre des
  sections, blocs et mise en forme tableau, et **liste ordonnée des `ligneeUuid`**
  composant le bilan (références), avec les attributs **par bilan** (voir §6).
  L'agencement est un **arbre** (blocs titrés **imbriqués**, R2.7) de même forme
  que la structure du template (§9.1), où chaque champ est remplacé par sa
  référence `{ ligneeUuid, desactive, invisiblePdf }` et chaque bloc porte ses
  propres `desactive` / `invisiblePdf` (hérités par ses descendants, R2.9).
  Les éléments **texte** statiques (R2.21) sont **recopiés tels quels** dans
  l'agencement (contenu + attributs) : sans valeur, ils n'ont pas de lignée ni de
  ligne dans `traitement_champs_bilan`.

La définition d'un champ (libellé, type, unité, params de rendu) est **immuable**
par construction : aucune fonctionnalité ne permet de l'altérer dans un bilan
réalisé (R7.6/7.7 portent sur les **valeurs** ; R8.1 **ajoute** des champs). Elle
est donc **constante sur toute la lignée** → stockée **une seule fois** par
lignée, sans qu'il soit nécessaire de la figer par bilan. Seul l'**agencement**
est figé par bilan (le template, lui, peut évoluer — R1.4/1.5).

### 3.1 Intégrité du JSON (FK logique) — deux invariants

Les `ligneeUuid` cités dans l'agencement sont des **références** vers
`traitement_champs_bilan`. Comme elles vivent dans du JSON, la base ne garantit
pas l'intégrité : elle est assurée **en code** par deux invariants.

1. **Création atomique** : à l'instanciation/enrichissement d'un bilan, les
   lignes `traitement_champs_bilan` manquantes sont créées **dans la même
   transaction** que l'écriture de l'agencement. Jamais d'agencement citant une
   lignée non enregistrée.
2. **Pas de suppression orpheline** : une ligne `traitement_champs_bilan` n'est
   supprimable que si **aucun** agencement de bilan ne la cite (cohérent avec le
   snapshot figé).

> Alternative écartée : sortir l'agencement en tables (`bilan_section` /
> `bilan_bloc` / `bilan_element`) donnerait une FK déclarative, mais au prix de
> 3 tables + jointures récursives pour afficher un bilan (lu/écrit en bloc et
> figé). Le gain (FK) est remplacé par les 2 invariants ci-dessus, moins coûteux.

## 4. Suivi & Mémo — niveau TRAITEMENT (Lecture B)

Les attributs **`suivi`** et **`mémo`** ne sont **pas** des états du bilan : leur
**source de vérité unique** est `traitement_champs_bilan` (une ligne par lignée),
donc ils valent pour **toute la lignée** dans le traitement.

- Valeur **par défaut** héritée du template à l'instanciation.
- L'**interface** pour (dé)activer suivi/mémo est présentée **dans la réalisation
  du bilan** (façade) ; l'écriture se fait dans `traitement_champs_bilan`.
- Un « **indicateur suivi** » n'est pas une entité : c'est le **filtre**
  `suivi = true` sur `traitement_champs_bilan`.

### 4.1 Toutes les valeurs stockées ; le flag déclenche l'affichage

Toutes les valeurs sont stockées, **indépendamment** de `suivi`. Activer `suivi`
ne conditionne que l'**affichage** : l'historique est reconstitué
**rétroactivement** à partir des valeurs déjà présentes de la lignée. Désactiver
**arrête l'affichage** mais **ne supprime jamais** de valeur (réactivable sans
perte). Deux formes d'historique selon le type de champ :

- **Mesure / échelle** (une valeur chiffrée) → `valeurNum` requêtable →
  **tableau et/ou courbe**.
- **Score** (plusieurs résultats + interprétation, §8.1) → **tableau
  d'historique uniquement** (une ligne par bilan : tous les résultats du score +
  l'interprétation retenue). **Pas de courbe** pour un score (décision tâche #5).

## 5. Valeurs — modèle relationnel (1b) + vue d'union

Deux tables distinctes, à **vraies FK** (intégrité garantie par la base) :

- `bilan_valeurs` → FK vers `bilan` (valeur saisie dans un bilan)
- `suivi_valeurs` → FK vers `session_suivi` (prise de valeur hors bilan, R9.6)

Les deux partagent le `ligneeUuid`. Le **traitement n'est PAS stocké** sur la
valeur (il est **dérivable** par la provenance : `bilan.traitementUuid` ou
`session_suivi.traitementUuid`) — évite une redondance / un double chemin.

Le reste du code lit une **vue** `v_valeurs_indicateur` (`UNION ALL`) qui réexpose
`traitementUuid` par jointure, de sorte que les courbes/tableaux ont une **source
unique**. `UNION ALL` (pas `UNION`) : les deux sources sont disjointes par nature,
aucune déduplication nécessaire. Coût négligeable à l'échelle d'un traitement
(centaines de lignes), avec index sur les FK.

## 6. Placement des 4 attributs de champ (R6.1)

| Attribut | Niveau | Emplacement | Raison |
|---|---|---|---|
| `suivi` | **traitement** (toute la lignée) | `traitement_champs_bilan` | Lecture B (§4) |
| `mémo` | **traitement** (toute la lignée) | `traitement_champs_bilan` | idem, mutualisé |
| `désactivé` | **bilan** (par instance) | agencement JSON du bilan | R6.3 : replié/grisé **à la réalisation**, par bilan |
| `invisible PDF` | **bilan** (par instance) | agencement JSON du bilan | R6.4 : exclu du PDF, par bilan |

## 7. Schéma des tables (logique)

```
traitement_champs_bilan           ← définition de TOUS les champs du traitement
  uuid, traitementUuid (FK → traitements.uuid)
  ligneeUuid        UNIQUE (traitementUuid, ligneeUuid)
  libelle, type, unite, paramsRendu   ← hérités à la création, IMMUABLES
  suivi (bool), memo (bool)           ← source de vérité (Lecture B, §4)
  scoreUuid (NULL)                    ← si type='score' : origine (traçabilité)
  definitionScoreFigee (JSON, NULL)   ← si type='score' : copie figée du score à la
                                        naissance de la lignée, héritée par copie (§9.4)
  dateCreation, dateMiseAJour

bilan                             ← INSTANCE (agencement figé vs template)
  uuid, traitementUuid (FK), templateSourceUuid, titre, date, statut
  agencementSnapshot (JSON)       ← sections/blocs/mise en forme + liste ordonnée
                                    de { ligneeUuid, desactive, invisiblePdf }
  dateCreation, dateMiseAJour

bilan_valeurs                     ← valeur saisie dans un bilan
  uuid, bilanUuid (FK → bilan.uuid), ligneeUuid
  UNIQUE (bilanUuid, ligneeUuid)
  typeValeur, valeurNum (REAL NULL), valeurData (TEXT/JSON NULL)   ← voir §8.1
  dateCreation, dateMiseAJour

suivi_valeurs                     ← prise de valeur hors bilan (R9.6, Phase 2c)
  uuid, sessionSuiviUuid (FK → session_suivi.uuid), ligneeUuid
  UNIQUE (sessionSuiviUuid, ligneeUuid)
  typeValeur, valeurNum (REAL NULL), valeurData (TEXT/JSON NULL), date   ← voir §8.1
  dateCreation, dateMiseAJour

v_valeurs_indicateur (VUE)        ← source unique de lecture pour le suivi
  SELECT b.traitementUuid, v.ligneeUuid, v.valeurNum, b.date, 'bilan'  AS origine
    FROM bilan_valeurs v JOIN bilan b ON b.uuid = v.bilanUuid
  UNION ALL
  SELECT s.traitementUuid, v.ligneeUuid, v.valeurNum, v.date, 'suivi'  AS origine
    FROM suivi_valeurs v JOIN session_suivi s ON s.uuid = v.sessionSuiviUuid

bilan_tags + bilan_tag_liens      ← librairie de tags DISTINCTE (R7.8),
                                    même patron que traitement_tags/_liens
```

### 7.1 Requête de suivi (courbe d'un indicateur sur un traitement)

Affichée si `traitement_champs_bilan.suivi = true` pour la lignée :

```sql
SELECT date, valeurNum
FROM v_valeurs_indicateur
WHERE traitementUuid = :traitement
  AND ligneeUuid     = :lignee
  AND valeurNum IS NOT NULL
ORDER BY date;
```

### 7.2 Réaffichage isolé d'un champ (onglet Suivi, Phase 2c)

L'onglet Suivi réaffiche un champ sans reconstruire un bilan : il lit sa
**définition** dans `traitement_champs_bilan` (par `ligneeUuid`) pour afficher le
bon widget, puis insère une nouvelle valeur dans `suivi_valeurs`. La définition
étant immuable et unique par lignée, aucune ambiguïté de version.

## 8. Granularité des valeurs — « un champ = une lignée = une valeur »

Une ligne de valeur = **une valeur par champ et par source** (bilan ou session) :
- **Tableau** = pure mise en forme ; **chaque case est un champ** (sa propre
  lignée, sa propre valeur). Un tableau « suivi » suit chaque case comme un
  indicateur indépendant.
- **Cases à cocher multiples** = un seul champ ; choix **sérialisés** (JSON) dans
  une valeur.
- **Score** = un seul champ. Sa **définition figée** (éléments du formulaire —
  questions, textes, **résultats de score** `r…` avec leur formule — et
  interprétation simple/avancée, §9.2) vit au **niveau lignée**
  (`traitement_champs_bilan.definitionScoreFigee`, §9.4), **pas** dans la valeur.
  La **valeur** porte la **saisie** des questions, **tous les résultats**
  calculés, l'**interprétation** (proposée par les règles, **modifiable par le
  kiné** à la réalisation) et le **commentaire** (R4.6). Un score pouvant avoir
  **plusieurs résultats**, il n'a **pas de valeur chiffrée unique** : son suivi
  se fait par **tableau d'historique** (§4.1).
- **Body chart** = un seul champ. La valeur porte le **fond choisi** (`fondUuid`,
  choisi/surchargé à la réalisation — §9.4) **et** l'**annotation vectorielle**
  (tracés en coordonnées **normalisées** 0–1, chiffrée avec la base). Aplatissement
  fond + annotation au moment du PDF (R10.4).

### 8.1 Stockage physique d'une valeur hétérogène (option hybride)

Une valeur peut être un nombre, un texte, une sélection, une liste ou un objet
complexe (score, body chart). On sépare **ce qui doit être requêtable** (le
numérique, seul besoin réel : le suivi) du **reste** (lu toujours en bloc) :

```
(colonnes communes à bilan_valeurs et suivi_valeurs)
  typeValeur  TEXT        ← discriminant : 'num' | 'texte' | 'bool' | 'liste' | 'score' | 'bodychart' | ...
  valeurNum   REAL  NULL  ← projection REQUÊTABLE des valeurs CHIFFRÉES UNIQUES (mesure, échelle)
  valeurData  TEXT  NULL  ← JSON pour tout le reste (texte, listes, score complet, body chart...)
```

Règles :
- **Mesure / échelle** → `valeurNum` renseignée ; `valeurData` null.
- **Texte / liste / cases** → `valeurData` (JSON) ; `valeurNum` null.
- **Score** → **tout dans `valeurData`**, `valeurNum` **null** :
  `{ saisie, resultats: { r1: …, r2: … }, interpretation: { texte, couleur,
  modifiee }, commentaire }`. `interpretation` est **proposée** par les règles du
  score puis **modifiable par le kiné** (`modifiee = true` si surchargée).
- **Body chart** → `valeurData = { fondUuid, annotation:{ traces:[...] } }` ; `valeurNum` null.

Pourquoi : `valeurNum` ne sert qu'aux **courbes** et agrégats, qui supposent
**une** valeur chiffrée par champ (mesure, échelle). Un score a **plusieurs
résultats** et une interprétation : il est relu **en bloc** (JSON) et son
historique est présenté en **tableau** (§4.1), jamais filtré en SQL. La vue
`v_valeurs_indicateur` expose **`valeurNum`** (pas le blob) et ne concerne donc
pas les scores ; le tableau d'historique d'un score est construit à partir des
`valeurData` de la lignée (même provenance bilan/session).

Invariants :
- `typeValeur` doit rester cohérent avec le type du champ dans
  `traitement_champs_bilan` (source de vérité du type) — `typeValeur` est une
  **commodité de lecture** (quelle colonne lire sans jointure).
- Les **résultats d'un score** sont recalculés par le moteur de formules à
  chaque modification de la saisie ; une interprétation **surchargée** par le
  kiné n'est pas écrasée par ce recalcul.

## 9. Librairie — templates, scores, fonds de body chart

La **Base Bilan** regroupe trois librairies globales (indépendantes des patients).
Principe de stockage : **beaucoup de structure/paramètres, peu de relations** →
**JSON** par défaut ; **tables dédiées** uniquement pour les entités **partagées
et réutilisables entre templates** (scores, fonds).

### 9.1 Templates — JSON

```
template
  uuid, nom, preLivre (bool),
  favori (bool, NOT NULL, défaut false)   ← épinglage en tête de liste (R1.11–R1.14)
  structure (JSON)   ← ARBRE (§9.1.1) : sections → éléments (champs | blocs titrés imbricables | tableaux) + params ;
                       valeurs PAR DÉFAUT des 4 attributs ; références scoreUuid/fondUuid
  dateCreation, dateMiseAJour
```

- **Favori = colonne dédiée**, **hors** du JSON `structure` :
  - basculer le favori depuis la carte ne réécrit pas la structure (écriture
    immédiate, indépendante du brouillon de l'éditeur) ;
  - en synchronisation (Phase 3), c'est un **champ LWW distinct** : un favori
    basculé sur un appareil ne se perd pas face à une édition de structure
    concurrente sur l'autre (le JSON étant un seul champ LWW — spec sync R5.9) ;
  - tri SQL direct : `ORDER BY favori DESC, nom ASC`.
- Toute bascule met à jour `dateMiseAJour` (convention sync-ready).
- Le favori est une **préférence de librairie** : **non exporté** dans le fichier
  d'échange ; remis à `false` à la duplication et à l'import (R1.14). Synchronisé
  comme toute donnée de l'instance (spec sync R5.8).
- **Schéma** : ajout de colonne sur une table existante → `schemaVersion` 2 → **3**,
  migration `m.addColumn(templates, templates.favori)` (table encore vide en
  pratique, aucun backfill).

- Structure **polymorphe** (chaque type de champ porte ses propres paramètres) et
  **rarement éditée** (surtout à la prise en main) → le JSON est optimal (lu/écrit
  en bloc) et **aligné sur l'import/export** (R1.6–1.10 : fichier d'échange).
- Un champ de type **score** ou **body chart** ne stocke qu'une **référence**
  (`scoreUuid` / `fondUuid`) dans le JSON — **FK logique**, mêmes 2 invariants
  d'intégrité que l'agencement (§3.1).

#### 9.1.1 Forme de la structure (récursive — tâche #6)

Les blocs étant **imbricables** (R2.7), la structure est un **arbre** ; le JSON
l'exprime naturellement (argument supplémentaire contre des tables dédiées, qui
imposeraient des requêtes récursives) :

```
{ version, sections: [ { uuid, titre, elements: [Element] } ] }

Element =
  | { kind: 'champ',   uuid, type, libelle, params, attributs }
  | { kind: 'texte',   uuid, contenu, gras, italique,
      attributs: { invisiblePdf } }                                            ← paragraphe statique, sans valeur ni lignée
  | { kind: 'bloc',    uuid, titre, attributs, elements: [Element] }           ← bloc titré (récursif)
  | { kind: 'tableau', uuid, titre, attributs,
      cases: [[ champ | texte | null ]] }                                      ← grille SANS en-têtes ; un élément par case, jamais de bloc
  | { kind: 'colonnes', uuid, titre?, colonnes: [[ champ | texte ]] }          ← 2 à 4 colonnes ; mise en page pure : titre facultatif (omis si vide), pas d'attributs ; jamais de bloc
attributs = { desactive, invisiblePdf, memo, suivi }   ← valeurs PAR DÉFAUT (R2.5)
```

- **Attributs applicables** (`ElementModele.attributsApplicables`) : champ = les 4
  (`suivi` si valeur chiffrée) ; **bloc titré = désactivé + invisible PDF**
  (`memo` / `suivi` ignorés à la lecture : `BlocModele.fromJson` les remet à
  `false`, le JSON se nettoie à la prochaine sauvegarde) ; tableau = désactivé,
  invisible PDF, mémo ; texte = invisible PDF. `attributsActifs` = applicables
  **et** vrais (rappel visuel, R2.30).

- `uuid` **local au document** sur chaque section / bloc / champ : identité stable
  dans l'éditeur (glisser-déposer, duplication) et, côté réalisation, base de la
  **naissance de lignée** (un `ligneeUuid` neuf est généré par champ à
  l'instanciation — §2.1 ; l'`uuid` de bloc est recopié tel quel dans
  l'agencement pour porter ses attributs par bilan).
- **Profondeur max** : 3 niveaux de blocs sous la section (R2.7), contrôlée à
  l'insertion/au dépôt et au chargement (import d'un fichier d'échange).
- `version` du format JSON + **migration à la lecture** (convention des modèles
  métier JSON, comme `ScoreDefinition`).
- Modèle métier **Dart pur** (`TemplateDefinition`, à côté des tables), avec
  `encode` / `decode`, testable isolément.

### 9.2 Scores — table dédiée, structure JSON interne

```
score
  uuid, nom,
  definition (JSON)  ← format v2 (tâche #5) : éléments ordonnés du formulaire
                       (questions q… mesure/cases/radio, textes statiques,
                       résultats de score r… avec formule) + UNE interprétation
                       (mode simple : plages sur un résultat choisi ; mode avancé :
                       règles ordonnées, la première condition vraie l'emporte)
  dateCreation, dateMiseAJour
```

- **Entité partagée** : un score est référencé par **plusieurs** templates.
- **Côté template (vivant)** : modifier un score **se propage** à tous les
  templates qui le référencent (R4.7) — ils ne stockent que `scoreUuid`.

### 9.3 Fonds de body chart — table dédiée, fichiers NON chiffrés

```
fond_body_chart
  uuid, nom, origine ('predefini' | 'importe'),
  imagePath          ← asset packagé (prédéfini) OU fichier importé — NON chiffré
  dateCreation, dateMiseAJour
```

- **Fonds = schémas génériques, toujours des dessins, jamais une photo patient**
  → **aucune donnée patient** → fichiers **NON chiffrés** (allègement). Les fonds
  **prédéfinis** (R5.1) sont des fonds normaux pointant vers des assets packagés.
- **Fonds immuables** (option 3) : un fond ne se modifie pas ; éditer = créer un
  nouveau fond. Partagés par **référence** (jamais dupliqués).
- « Supprimer » un fond de la bibliothèque = **masquage** (retiré du picker R5.3) ;
  le fichier n'est réellement supprimé que si **aucun** template ni **aucune
  valeur de bilan** ne le référence (**comptage de références**, invariant d'intégrité).

### 9.4 Gel au snapshot — asymétrie SCORE vs BODY CHART

Règle générale : **le template référence, le bilan copie/gèle** (R4.8, R5.4).
Mais le **niveau** de gel diffère entre les deux entités partagées :

| | **Score** | **Body chart** |
|---|---|---|
| Choisi/défini… | par le template (R4.7) | **à la réalisation**, surchargeable (défaut proposé par le template) |
| Figé au niveau… | **lignée** (`traitement_champs_bilan.definitionScoreFigee`) | **bilan** (`bilan_valeurs` : `fondUuid` + annotation) |
| Génération | **copié de la librairie à l'instanciation** (naissance lignée), **conservé** à la copie (jamais resynchronisé) | fond choisi **par bilan** à la réalisation |
| Modifiable à la réalisation ? | non | **oui** (fond surchargeable) |

**Limitation assumée (score)** : un bilan obtenu par **copie** n'intègre **pas**
les évolutions du score faites en librairie depuis la naissance de la lignée
(reste sur la version figée). Passer à une nouvelle version impose de créer un
bilan **depuis le template** (nouvelle lignée → rupture de continuité du suivi).
Choix volontaire : la **cohérence du suivi** prime sur la fraîcheur de la définition.

### 9.5 Chiffrement — récapitulatif body chart

| Élément | Chiffré ? | Raison |
|---|---|---|
| **Fond** body chart | ❌ non | schéma générique, aucune donnée patient |
| **Annotation** (vectorielle, dans la valeur) | ✅ oui | donnée de santé — chiffrée avec toute la base (SQLCipher) ; pas de média séparé |
| Médias de bilan (photos/vidéos) | ✅ oui (`.enc`) | données patient (R11.1) |

### 9.6 Éditeur de modèle — choix d'interface (tâche #6)

Reprend le patron WYSIWYG de l'éditeur de score (R2.10) ; points spécifiques :

| Sujet | Décision |
|---|---|
| Layout | AppBar (titre du modèle, bouton palette si escamotée, **Sauvegarder**) → **navigateur de sections** (onglets en tête **ou** rail à gauche, §9.6.1) → zone de formulaire centrée (≤ 860 px) encadrée par les boutons **précédente / suivante** (haut et bas). Palette à **droite** (le côté gauche est réservé au rail de sections, pour une disposition stable quelle que soit la présentation retenue). |
| Palette — seuil | **Panneau permanent** (~260 px) si largeur ≥ **1100 px** (tablette paysage, desktop) ; sinon **tiroir** en surimpression, ouvert par un bouton de l'AppBar, refermé après une insertion par clic (R2.20). |
| Champs à choix | **Une entrée « Choix »** dans la palette (choix unique par défaut) ; formulaire commun aux trois types avec sélecteur de type segmenté (R2.23), comme les questions du score. Conversion = même `uuid`, libellé, options et attributs conservés ; `params` réduits au type retenu à l'enregistrement. Les trois valeurs de `TypeChamp` restent distinctes dans le JSON (rendu et saisie différents). Aucun impact sur les bilans réalisés : la définition d'un champ est figée par lignée (§3). |
| Insertion | Clic = fin de la section active, premier niveau (R2.16). Glisser = position de dépôt avec **indicateur d'insertion** (trait `accent`) ; zones de dépôt : entre deux éléments, dans un bloc titré (y compris vide), dans une case vide de tableau (champ seul) (R2.17). |
| Glisser-déposer | Arbre → `ReorderableListView` ne suffit pas (pas d'imbrication ni de déplacement inter-listes) : glisser-déposer **maison** (`Draggable` / `LongPressDraggable` sur tactile + `DragTarget` aux points d'insertion), une seule mécanique pour palette et éléments existants. `glisserParAppuiLong` est basé sur `defaultTargetPlatform` (surchargeable en test). |
| Glisser depuis la palette permanente (paysage) | Dépend du **défilement** de la palette (mesuré par `LayoutBuilder` vs hauteur estimée du contenu statique) : si tout **tient sans défiler**, la **ligne entière** glisse **directement** (pas de scroll à préserver, pas d'appui long) ; si la palette **défile**, la ligne exige un **appui long** (ne pas confisquer le défilement) **et** son **icône** sert de **poignée de glisser direct** (l'icône reste celle de l'élément — seuls curseur « grab » + infobulle « Glisser pour insérer » l'indiquent). Le **tiroir** (portrait) est **inchangé** : appui long + fermeture du tiroir au début du drag (R2.20). |
| Navigateur de sections | Widget partagé `SectionNavigator` (éditeur + réalisation) à **deux présentations** (§9.6.1) : même modèle (liste ordonnée, section active, réordonnancement, « + », Renommer / Supprimer sur la section active), seul le rendu change. Style aligné sur `SectionTabBar` (fond `primaryDark`, pastille `secondary`), mais **widget distinct** (`SectionTabBar` est à onglets fixes en largeur égale). Déposer un élément sur une section du navigateur le déplace en fin de section (R2.18). |
| Précédente / suivante | Barre `SectionPager` affichée **au-dessus et en dessous** du contenu : à gauche « ‹ Titre précédent », à droite « Titre suivant › » (titre tronqué par ellipsis), masqué aux extrémités ; au clic, changement de section + **défilement en haut** (R2.22). Même widget en réalisation. |
| Réalisation (#7) | Même `SectionNavigator` + `SectionPager` que l'éditeur (R7.10), sans palette ; réordonnancement des sections dans le bilan (R8.3). |
| Cartes | Bloc titré : en-tête + enfants **dans** la carte, indentation par niveau, repliable, enfants sur un **fond (quasi) blanc** (`cardLight` / `cardDark`, bordure grise légère — R2.29). Bloc tableau : voir §9.6.2. |
| Rappel des attributs | `IndicateursAttributs` : petites icônes pleines grises, sans bouton, à la fin du libellé (champ, y compris compact via `ChoixCompact.suffixeLibelle` ; titre de bloc / tableau) ou en préfixe (texte fixe, `TexteApercu.prefixe`) — R2.30. |
| Gestion des sections | `SectionNavigator` (widget à état) porte le mode **Réorganiser** : poignées `drag_indicator` (`ReorderableDragStartListener`) à la place des numéros / en tête d'onglet, contenu enveloppé dans `IgnorePointer` + `AnimatedOpacity` (structure constante pour ne pas remonter l'éditeur et perdre son défilement). Rail : boutons icône Ajouter / Importer / Réorganiser en pied ; onglets : menu « ⋮ » (R2.13–R2.14). **Importer** : callback `onImport`, qui ouvre l'assistant d'import de sections (§9.6.7, R2.31). L'appui long ne réordonne plus. |
| Rappel de sauvegarde | `BoutonSauvegarde` + `formaterDureeEcoulee` (`widgets/rappel_sauvegarde.dart`). L'écran mémorise l'instant de la **première modification non enregistrée** (`_modifieDepuis`) et rafraîchit un `Timer` de 15 s tant que le brouillon est modifié ; sous-titre « Dernier enregistrement il y a X » et pulsation du bouton à partir de `delaiRappelSauvegarde` (10 min) — R2.32–R2.33. Horloge injectable (`TemplateDetailScreen.horloge`) pour les tests. Éditeur de score : non repris. |
| Références obligatoires | Insertion d'un score / body chart → sélecteur immédiat (librairie, avec recherche) ; annuler = pas d'insertion (R2.19). |

#### 9.6.1 Onglets vs rail latéral — décision ouverte (à trancher à l'usage)

Les deux présentations du navigateur (actions et mode Réorganiser identiques,
voir §9.6 « Gestion des sections ») sont implémentées en #6, **rail par
défaut** (préférence exprimée au premier essai, 6.3 ; repli en onglets sous
1100 px) ; une **bascule temporaire** (menu « ⋮ » de l'AppBar de l'éditeur, préférence locale non
synchronisée) permet de les comparer sur appareil réel. Une fois le choix fait,
la présentation non retenue et la bascule sont **supprimées**, et ce paragraphe
est remplacé par la décision.

| | **Onglets** (en tête) | **Rail latéral large** (à gauche) |
|---|---|---|
| Lisibilité des titres | tronqués dès qu'il y a beaucoup de sections | **titres complets**, vue d'ensemble verticale |
| Nombre de sections | défilement horizontal, peu visible au-delà de ~5 | liste verticale, scalable |
| Place pour le contenu | hauteur −48 px | largeur −~200 px (contenu 860 + rail 200 + palette 260 ≈ 1320 px) |
| Réordonnancement | glisser horizontal | glisser vertical (plus naturel) |
| Écran étroit (< 1100 px) | inchangé | rail **non tenable** : repli en **onglets** ou en **tiroir** de sections (à évaluer) |

Critères d'évaluation : nombre réel de sections par modèle, longueur des titres,
confort sur tablette paysage (cible prioritaire) et en réalisation pendant la
séance.

#### 9.6.2 Bloc tableau (étape 6.6 — R2.34–R2.42)

- **Structure** : plus d'en-têtes. Les dimensions sont **dérivées** de `cases`
  (`nbLignes = cases.length`, `nbColonnes = cases[0].length`, min 1×1) ; aucune
  redondance à désynchroniser. Les clés historiques `colonnes` / `lignes` ne sont
  plus écrites ; à la lecture elles servent seulement à inférer les dimensions si
  `cases` est incomplet (aucun tableau n'a pu être inséré avant 6.6 : palette
  grisée, pas de migration de données réelles).
- **Contenu d'une case** : `ChampModele` (types `texteCourt`, `mesure`,
  `choixUnique|choixMultiple|listeDeroulante`, `echelle`) **ou** `TexteModele`
  (intitulés). `cases` passe donc de `ChampModele?` à `ElementModele?`
  (restreint par `TableauModele.typesAdmisEnCase`). `verifierInsertion` refuse
  les autres types (`RefusInsertion.typeNonAdmisEnCase`).
- **Champ en case** : `libelle` vide et **non éditable**, attributs individuels
  **neutralisés** (`attributsApplicables` vide pour un élément en case ; le JSON
  ne les porte pas). Les attributs du tableau (désactivé, invisible PDF, mémo)
  se propagent à toutes les cases (réalisation / PDF, comme R2.9). Conséquence
  assumée : **pas de `suivi` en case** — un indicateur à suivre se place hors tableau.
  À la réalisation, « case = champ = lignée = valeur » reste vrai (§8) : seule
  la définition est privée de libellé et d'attributs propres.
- **Sélection de case** : état d'écran `caseSelectionnee (tableauUuid, ligne,
  colonne)?`, exclusif du focus d'élément ; levé par changement de section,
  clic hors tableau ou insertion. Clic palette : si une case vide est
  sélectionnée → insertion dans la case (type admis, sinon message), sinon
  comportement R2.16.
- **Échange** (R2.41) : `ZoneDepot` d'une case occupée renvoie un 3ᵉ état de
  survol « échange » (en plus valide / refusé) : surlignage `accent`, icône
  `swap_horiz` sur la case et sur l'aperçu glissé. Opération modèle
  `TemplateDefinition.echanger(...)` atomique ; validité vérifiée **dans les
  deux sens**. Depuis la palette : refus.
- **Disposition** (R2.42–R2.42h) : **mesure** et **répartition** sont séparées.
  - **Répartition** : fonction Dart pur
    `repartirColonnes(List<({double min, double pref})> colonnes, double largeur)`
    → `({List<double> largeurs, bool defilement})`, dans
    `features/bilan/data/models/repartition_colonnes.dart` (testable seule, comme
    `ScoreDefinition` ; réutilisée par le PDF, #9). Trois régimes (R2.42c) :
    `Σpref ≤ L` → `pref + surplus × pref/Σpref` ; `Σmin ≤ L < Σpref` →
    `min + (L−Σmin) × (pref−min)/Σ(pref−min)` ; `Σmin > L` → `min` avec
    `defilement = true`. Garde-fous : `Σ(pref−min) = 0` → répartition égale du
    surplus ; `L` non fini ou négatif → régime 3.
  - **Mesure** : widget qui calcule `(min, pref)` de chaque colonne **depuis le
    modèle** (`TableauModele.cases`), puis met le résultat en **cache** par
    (identité de la définition du tableau, `TextScaler`). Seule la répartition
    est recalculée quand la largeur change (rotation, redimensionnement,
    bascule palette) : coût négligeable, pas de relayout intrinsèque de
    120 cases.
  - **Rendu** : `Table` avec `columnWidths` en `FixedColumnWidth` issues de la
    répartition (plus de `FlexColumnWidth` ni de `_largeurColonne`). Les cases
    reçoivent donc une largeur bornée et retournent naturellement à la ligne.
    En régime 3, le `Table` (largeur Σmin) est enveloppé dans un
    `Scrollbar(thumbVisibility: true)` + `SingleChildScrollView(horizontal)`,
    local au tableau. Pas d'empilement (contraste avec §9.6.3).
  - **Valeurs de mesure** (largeurs de **contenu**, le remplissage de case de
    2 × 10 px est ajouté ; `min` de colonne = `max(120, min contenu + 20)`,
    `pref` plafonnée à 320) :

    | Contenu de la case | min (contenu) | pref (contenu) |
    |---|---|---|
    | Case vide | — (plancher seul) | — |
    | Texte fixe | plus long mot | texte sur une ligne |
    | Texte court | 160 | 200 |
    | Mesure (unité comprise) | 130 | 130 (ne passe pas à la ligne) |
    | Liste déroulante | 160 | option la plus longue + 40 |
    | Choix unique / multiple | plus longue option, 1 mot + contrôle (≈ 40) | plus longue option sur une ligne + contrôle |
    | Choix unique compact | largeur du bouton segmenté (ne se replie pas) | idem |
    | Échelle | 160 (R3.24) | 240 |

    Le champ de précision d'un choix compte comme un texte court. Les textes
    sont mesurés avec `TextPainter` et le **style réel** du rendu, `TextScaler`
    du système compris. Les valeurs numériques sont des **propositions à
    valider à l'usage** (tablette en portrait et paysage, Windows).
  - **En-tête d'actions d'une case** : sorti du calcul (R2.42e). Il est rendu
    dans la largeur de la case, libellé du type tronqué en premier ; le plancher
    de 120 px couvre poignée (≈ 32) + Modifier + Dupliquer (≈ 2 × 36). Sans cela
    le focus élargirait la colonne et ferait « sauter » la grille.
  - **Réalisation (6.6f)** : mesure dans `MesureColonnes`
    (`widgets/modele/mesure_colonnes_tableau.dart`, toutes les constantes y
    sont regroupées), cache dans `_ApercuTableauState` (clé : définition,
    `TextScaler`, `TextTheme`). Le remplissage de case est ramené à exactement
    2 × 10 px (4 de cellule + 1,5 de contour + 4,5 de contenu). L'en-tête de
    case est une version dédiée `_EnTeteCase` : poignée (32) + Modifier (32) +
    Dupliquer (32), sans icône de type ni séparateur, libellé du type dans la
    place restante (masqué sous 28 px), soit 96 px pour 109 px utiles au
    plancher. Le `ScrollController` du régime 3 est créé avec
    `keepScrollOffset: false`, sans quoi le `PageStorage` restaurerait l'ancien
    décalage au retour dans le régime (R2.42f). Largeurs du bouton segmenté et
    de la liste déroulante **estimées** par `TextPainter` (non mesurées sur le
    rendu) : à valider à l'usage.
  - **Exemple chiffré** (3 colonnes, `min` = 120 / 120 / 180, `pref` = 200 / 320 /
    240, donc Σmin = 420 et Σpref = 760) :

    | L | Régime | Largeurs | Tableau |
    |---|---|---|---|
    | 900 | Σpref ≤ L | 236,8 / 379,0 / 284,2 | 900 |
    | 500 | Σmin ≤ L < Σpref | 138,8 / 167,1 / 194,1 | 500 |
    | 360 | Σmin > L | 120 / 120 / 180 | 420, défilement de 60 |

  - **PDF** (#9) : même fonction avec `L` = largeur utile de la page ; si
    `Σmin > L`, réduction au prorata des `min` (R2.42g) au lieu du défilement.
  - **Tests** (Dart pur) : les trois régimes et l'exemple ci-dessus ; continuité
    aux frontières (`L = Σmin`, `L = Σpref`) ; somme des largeurs = `L` en
    régimes 1 et 2 ; une colonne ; `Σ(pref−min) = 0` ; entrées dégénérées.
    Test de widget : le focus d'une case ne modifie aucune largeur (R2.42d,
    R2.42e) et le défilement apparaît sous Σmin.
  - **Alternative écartée** : laisser `RenderTable` décider avec
    `IntrinsicColumnWidth`. Elle impose des cases compatibles avec les
    dimensions intrinsèques (déjà un problème pour l'échelle, `champ_echelle.dart`),
    coûte un passage intrinsèque par case à chaque relayout, ne sait pas
    basculer proprement en défilement (il faudrait connaître Σmin avant le
    layout) et répartit à parts égales au lieu de proportionnellement. À
    reconsidérer seulement si l'estimation par `TextPainter` s'écarte trop du
    rendu réel (bouton segmenté notamment).
- **En-tête d'actions replié (R2.27b)** : `_EnTete` (hors case) mesure sa
  largeur (`LayoutBuilder`) et la compare à `largeurComplete` = poignée 32 +
  icône de type 22 + libellé min 40 + `36 × (nb attributs + 2)` + filet 13 +
  marge 4. Tous les boutons ont une taille **fixe** de 36 px (`_styleBouton` :
  `fixedSize`, `shrinkWrap`, densité neutre) pour que le seuil soit exact quelle
  que soit la plateforme. En deçà : poignée + type + `_MenuActions`
  (`PopupMenuButton` : Modifier, Dupliquer, `CheckedPopupMenuItem` par
  attribut). L'en-tête de case (`_EnTeteCase`) est inchangé.
- **Titre vide** : toléré (pas d'« incomplet »). La ligne de titre porte les
  `IndicateursAttributs` en suffixe même sans texte ; elle est omise si ni
  titre ni attribut actif.

#### 9.6.3 Bloc colonnes (étape 6.6b — R2.43–R2.51)

- **Modèle** : `ColonnesModele extends ElementModele` ; `colonnes: List<List<ElementModele>>`
  (champ ou `TexteModele`), `2 ≤ colonnes.length ≤ 4`. `titre` facultatif
  (affiché au-dessus des colonnes si non vide ; clé JSON omise si vide, donc
  les anciens modèles se relisent et se comparent à l'identique). `attributs` constant
  vide : `attributsApplicables` = `[]` (le JSON ne porte pas d'`attributs`, ignorés
  à la lecture si présents). `estBloc = true`, `profondeur = 1` ; contenu =
  aucun bloc. Largeurs **égales** (pas de réglage en v1).
- **Insertion / refus** : nouvelles destinations `DansColonne(colonnesUuid,
  colonne, index)` ; `verifierInsertion` refuse blocs, tableaux et colonnes
  dans une colonne, et un `ColonnesModele` dans une case de tableau ou une
  colonne (`RefusInsertion.horsChampDansColonne`, réutilise la règle de
  profondeur). Aucun type de champ n'est exclu (contrairement à la case de
  tableau, §9.6.2).
- **Réduction du nombre de colonnes** : `ColonnesModele.avecNbColonnes(n)` ;
  les éléments des colonnes retirées sont concaténés, dans l'ordre, à la fin de
  la dernière colonne conservée (opération sans perte, donc sans confirmation).
- **Rendu / disposition** : `LayoutBuilder` ; `Row` de `Expanded` (une `Column`
  par colonne, filets verticaux discrets en éditeur) si largeur ≥ 600 px, sinon
  `Column` empilée dans l'ordre de lecture. Chaque colonne est une zone de dépôt
  (liste vide incluse), sur le modèle de `BlocModele`.
- **Sélection de colonne** : même état d'écran que la sélection de case
  (§9.6.2) généralisé en « emplacement sélectionné » (case de tableau ou
  colonne) ; clic palette → fin de la colonne.
- **Réalisation / PDF** : le bloc est **transparent** (aucune valeur, aucune
  lignée, aucun attribut) ; seuls ses descendants portent lignée et attributs.
  L'agencement figé garde sa structure (uuid du bloc recopié, comme les autres
  blocs). PDF : colonnes côte à côte (tableau invisible sans bordure).
- **Palette** : entrée « Colonnes » (groupe Mise en forme, icône
  `view_column_outlined`).

#### 9.6.4 Échelle (étape 6.6c — R3.12–R3.26)

- **Paramètres** (`ChampModele.params`, type `echelle`) :
  `{ unite?, min, max, pas, plages: [ { debut, couleur (ARGB int), libelle? } ] }`.
  Défaut : `min 0, max 10, pas 1, plages []`. Invariants (normalisés à la
  lecture et vérifiés au formulaire) : `min < max`, `pas > 0`,
  `(max − min) / pas` entier ≤ 100 ; si `plages` est non vide :
  `plages[0].debut == min`, débuts strictement croissants sur la grille,
  dernier début `< max`, 1 à 5 plages. Un début n'est donc stocké que pour
  chaque plage (le premier redondant avec `min`, mais gardé pour que la liste
  se lise seule).
- **Arithmétique** : positions sur la grille par **indice entier**
  `k = round((v − min) / pas)` pour éviter l'erreur flottante (pas décimaux
  type 0,5) ; la valeur saisie est stockée dans `valeurNum` telle quelle
  (`min + k × pas`, arrondie à la précision du pas).
- **Accesseurs typés** : `ChampModele.min / max / pas / plages`,
  `PlageEchelle(debut, couleur, libelle)`, `plageDe(valeur)`,
  `nbIntervalles`, `valider()` renvoyant un motif d'erreur. Classe
  utilitaire pure `GrilleEchelle` (indice ↔ valeur, arrondi, bornes,
  recalage des coupures — R3.17), testable isolément.
- **Palette** : `AppColors.palette` (12 teintes 500), sélecteur = `CouleurPicker`
  existant (`widgets/score/couleur_picker.dart`) **sans** l'option « aucune »
  (une plage a toujours une couleur) — à paramétrer (`autoriserAucune`).
- **Contraste** (R3.22) : fonction pure `couleurLisible(couleur, fond,
  {ratio = 3.0})` (luminance relative WCAG, assombrit / éclaircit par pas
  jusqu'au ratio) utilisée pour le texte de la valeur en app et au PDF.
  La poignée : disque couleur de plage + contour `onSurface` fin ; piste :
  couleurs brutes de la palette.
- **Widget** `ChampEchelle` partagé éditeur (aperçu `IgnorePointer`, valeur
  « — », poignée absente) et réalisation (interactif) : en-tête valeur +
  unité en gros (touchable → champ numérique), bouton croix (si valeur),
  libellé de plage, piste (`CustomPaint` colorant les plages ; geste de
  glisser / toucher), rangée − / +, graduations si ≤ 20 intervalles, repères
  min / max. Largeur minimale 160 px.
- **Formulaire** (`champ_form.dart`, branche `TypeChamp.echelle`) : libellé
  (sauf en case de tableau, R2.37), unité, min, max, pas (champs numériques,
  validation à la saisie), liste des **plages** (pastille couleur, début —
  verrouillé pour la première, libellé facultatif, supprimer), bouton « Ajouter
  une plage » (désactivé à 5). Confirmation de recalage / suppression de
  plages (R3.17) à l'enregistrement.
- **Valeur** (réalisation, #7) : `typeValeur = 'num'`, `valeurNum` (REAL),
  `null` = non renseigné ; le suivi (courbe) lit `valeurNum` et retrouve la
  plage par `plageDe` sur la **définition figée** de la lignée (§3).
- **Palette d'insertion** : l'entrée « Échelle » devient disponible
  (`disponible: true`) ; l'aperçu `champ_apercu.dart` remplace le bloc d'icône.

#### 9.6.5 Score (étape 6.6d — R3.27–R3.34)

- **Paramètres** : `ChampModele` de type `score`, `params = { scoreUuid }`
  (accesseur `scoreUuid` existant), `libelle` = nom du score à l'insertion
  (copie, non liée). Pas de snapshot dans le modèle de bilan : la définition
  est lue à la volée dans la librairie (R4.7) ; le gel par lignée n'intervient
  qu'à l'instanciation en réalisation (#7, §9.4).
- **Sélecteur** `SelecteurScore` (dialogue modal) : *liste* (`AppSearchField`
  + lignes) où **toucher une ligne sélectionne directement** le score et un
  **bouton « Aperçu »** (icône) par ligne ouvre l'*aperçu* (`ScoreTester`
  existant, `widgets/score/score_tester.dart`, sans enregistrement) avec
  actions **Choisir ce score** / **Retour à la recherche** (requête et défilement
  conservés). Retour : `Future<String?>` (uuid) ; `null` = annulé. Réutilisé par
  l'insertion (R2.19) et par le formulaire Modifier (R3.30). Source :
  `ScoreRepository` (flux/liste existant des scores).
- **Aperçu de champ** (`champ_apercu.dart`, branche `score`) : libellé, bouton
  `Réaliser` **actif** (seul élément interactif de l'aperçu : le reste de la carte reste sous `IgnorePointer`) qui ouvre le dialogue en mode `apercu` (réutilise `ScoreTester`, saisies en mémoire, aucune écriture ; la zone de résultats de la page n'est pas mise à jour), puis les **résultats** (éléments
  `r…` de la `ScoreDefinition`, dans l'ordre du formulaire : libellé + « — ») et
  une zone d'interprétation vide. Widget partagé `ScoreResume` (entrée :
  `ScoreDefinition` + `EvaluationScore?`) ré-employé en réalisation (#7) où
  il affiche les valeurs calculées, l'interprétation colorée et le commentaire.
- **Réaliser** (réalisation, #7) : ouvre le dialogue modal contenant le
  formulaire du score (questions, textes, résultats en direct — mêmes
  composants que `ScoreTester`) ; à la validation, les saisies des
  sous-champs et résultats sont persistées (`valeurData`, résultat dupliqué en
  `valeurNum`, §8.1). Hors périmètre de 6.6d : seul le bouton inactif est posé.
- **Formulaire** (`champ_form.dart`, branche `TypeChamp.score`) : libellé,
  ligne « Score : *nom* » avec bouton **Changer de score** (sélecteur) ; règle
  du libellé (R3.30) : `libelle == ancienNom ? nouveauNom : libelle`.
  Enregistrement impossible sans score référencé (à l'ajout, annulation
  du sélecteur = pas d'insertion, R2.19).
- **Score introuvable** (R3.33) : `ScoreRepository` renvoie `null` → carte
  d'état « Score introuvable » (icône d'avertissement, texte) ; compté comme
  champ incomplet dans le contrôle de sauvegarde (R2.10).
- **Emplacements** : admis hors case de tableau (`typesAdmisEnCase` l'exclut,
  §9.6.2) ; admis en colonne (§9.6.3).
- **Palette** : l'entrée « Score » devient disponible (`disponible: true`).

#### 9.6.6 Body chart (étape 6.6e — R3.35–R3.46)

- **Paramètres** : `ChampModele` de type `bodyChart`, `params = { fondUuid }`
  (accesseur `fondUuid` existant) = **fond par défaut** ; `libelle` = nom du
  fond à l'insertion (copie, non liée). Le fond **effectif** et l'annotation
  d'un bilan sont portés par `bilan_valeurs` (§9.4) : `fondUuid` surchargeable
  + calque d'annotation (hors périmètre de 6.6e).
- **Sélecteur** `SelecteurFond` : dialogue modal, grille de miniatures
  (`FondBodyChartRepository.watchActifs()` — exclut les fonds `masque`),
  `AppSearchField` sur `nom`. Un toucher renvoie immédiatement le `FondBodyChart`
  (`Future<FondBodyChart?>`, `null` = annulé). Utilisé par l'insertion (R2.19),
  le formulaire Modifier (R3.37) et la réalisation (R3.38). **Un fond masqué
  reste résolvable** pour les champs qui le référencent (R5.4, comptage de
  références §9.3) : la résolution par `uuid` doit donc ignorer `masque`.
- **Aperçu / rendu de page** : widget partagé `BodyChartApercu` (fond
  `Image.asset` / `Image.file` selon `origine`, `BoxFit.contain`, hauteur max
  320 px, largeur min 160 px, calque superposé en `CustomPaint` quand il existe)
  + bouton **Annoter**. Éditeur : sans calque, bouton inactif (`onPressed:
  null`). Réalisation : bouton actif.
- **Formulaire** (`champ_form.dart`, branche `TypeChamp.bodyChart`) : libellé,
  ligne « Fond : *nom* » avec miniature et bouton **Changer de fond** ;
  libellé remplacé seulement s'il était égal à l'ancien nom (R3.37).
- **Annotation** (réalisation, #7 — R3.47–R3.53) :
  `AnnotationBodyChart` (Dart pur) = liste ordonnée d'`ObjetAnnotation`
  (`Trait(points[], couleur, taille)` | `Tampon(type, x, y, taille, couleur)`),
  `type` ∈ { croix, plus, rond, triangle, flecheBas, flecheBasMiroir },
  coordonnées **normalisées 0–1**, JSON versionné stocké **chiffré** dans
  `bilan_valeurs.valeurData` (§9.5).
  - **Dialogue** `AnnotationDialog` quasi plein écran : barre supérieure (taille
    en `SegmentedButton` 3 crans **commune** crayon + tampon ; Changer de fond ;
    Tout effacer ; Valider ; Annuler) ; **barre latérale droite** = outils
    (crayon / tampon / gomme) + **6 pastilles de couleur**. `InteractiveViewer`
    pour le **zoom/pan** (visuel seulement) ; tracé à un doigt via
    `GestureDetector`, points convertis en 0–1 par la taille du fond.
  - **Couleurs** (R3.49) : 6 valeurs ARGB dédiées à l'annotation
    (`AppColors.annotation` ou constantes locales) — rouge `0xFFF44336`, bleu
    `0xFF2196F3`, **jaune ≈ Orange `0xFFFF9800`**, vert `0xFF4CAF50`, marron
    `0xFF795548`, **gris foncé ≈ Blue Grey `0xFF607D8B`** (v1, affinable). La
    gomme n'a pas de couleur.
  - **Tailles** (R3.50) : 3 crans mappés en épaisseur de trait et en diamètre de
    tampon (proportionnels à la plus petite dimension du fond pour rester
    stables au zoom). Défaut moyen.
  - **Gomme / annuler / rétablir** (R3.52) : gomme = objet le plus proche sous
    tolérance (surligné au survol) ; `undo`/`redo` = deux piles, redo vidé à
    toute nouvelle action ; Tout effacer = confirmation, annulable.
  - **Rendu** : `CustomPainter` partagé page (`BodyChartApercu`, lecture seule)
    et dialogue (édition) — mêmes objets, mêmes conversions 0–1. PDF (#9) : même
    painter aplati en image (R3.46).
- **Changement de fond à la réalisation** (R3.38) : **dans le dialogue**
  (bouton Changer de fond → `SelecteurFond`), **pas** depuis la page ; si le
  calque n'est pas vide → confirmation puis calque vidé.
- **Fond introuvable** (R3.44) : `BodyChartApercu` affiche une carte d'erreur
  discrète « Fond introuvable » (aucun plantage) ; pas d'avertissement de
  sauvegarde dédié.
- **Emplacements** : admis hors case de tableau (`typesAdmisEnCase` l'exclut,
  §9.6.2) ; admis en colonne (§9.6.3).
- **Palette d'insertion** : l'entrée « Body chart » devient disponible
  (`disponible: true`).

#### 9.6.7 Import de sections (R2.52–R2.59)

- **Assistant partagé** `AssistantImportSections` (dialogue modal, deux pages
  dans le même dialogue, même patron que `SelecteurScore`) :
  - *Page 1 — modèle source* : `AppSearchField` + liste des `Template` de la
    librairie **hors modèle courant** (identifié par son `uuid`) ; source
    `TemplateRepository`. À la réalisation, tous les modèles sont éligibles.
  - *Page 2 — sections* : liste des `SectionModele` du modèle choisi (titre +
    `Checkbox` + bouton **Aperçu**), bouton **Retour** (recherche page 1
    conservée). Retour de l'assistant : `Future<List<SectionModele>?>` — les
    sections **déjà copiées à uuid neufs** (`copierAvecNouveauxIds`), dans
    l'ordre du modèle source ; `null` = annulé.
- **Aperçu de section** (R2.49) : réutilise `ElementCard` en mode lecture seule
  — `ActionsElement` neutre, `selection = null` (jamais de focus ⇒ pas d'en-tête
  d'actions ni de bascule), `peutDeposer`/`onDeposer` absents. Un indicateur
  `_apercuSeulement` sur `ElementCard` (ou un `IgnorePointer` englobant) empêche
  le clic de donner le focus. **Ajouter cette section** coche la case de la
  page 2 ; **Retour** revient sans cocher.
- **Décodage / normalisation** : les sections passent par le même chemin que la
  lecture d'un `TemplateDefinition` (profondeur ≤ 3 déjà garantie, R2.58) ;
  aucune transformation. Références `scoreUuid` / `fondUuid` **inchangées**
  (R2.57) : pas de résolution de dépendances (différence avec l'import de
  **fichier** #6b, qui, lui, devra dédupliquer).
- **Éditeur** (`template_detail_screen.dart`, `_importerSections`) : appelle
  `importerSectionsDeModele` (fonction d'entrée de l'assistant,
  `widgets/sections/assistant_import_sections.dart`, `exclureTemplateUuid` =
  modèle courant) ; insère les sections copiées **en fin** de
  `TemplateDefinition.sections` (`ajouterSections`), active la première
  importée, marque le brouillon modifié (rappel de sauvegarde R2.32). Annuler,
  fermer ou ne rien cocher n'applique rien (R2.55).
- **Aperçu en lecture seule** : `ActionsElement.apercu` (`element_card.dart`) —
  `selection` nulle (jamais de focus, donc ni en-tête d'actions ni bascule),
  actions de modification no-op, `ControleurGlisser` qui refuse tout dépôt ; le
  repli des blocs titrés est géré par l'état local de l'assistant. Les champs
  sont déjà non interactifs dans `ChampApercu` (seul « Réaliser » d'un score
  reste actif, en mode aperçu : rien n'est enregistré). Limite connue : un bloc
  ou une colonne vide affiche encore son texte d'éditeur.
- **Requête de recherche** : conservée par l'assistant (`_requete`) et
  réinjectée dans `AppSearchField.initialValue` au retour à la page 1.
- **Réalisation** (#7) : même assistant ; chaque champ importé **naît en lignée**
  (`ligneeUuid` neuf) via le chemin d'instanciation-template (§2.1), score figé
  par lignée (§9.4) ; sections réordonnables (R8.3). L'assistant ne connaît pas
  le contexte : l'appelant (éditeur vs réalisation) applique soit la copie de
  structure, soit l'instanciation en lignées.

#### 9.6.8 Export / import par fichier (#6b — R1.6–R1.10, R1.15–R1.26)

- **Format** `.ksmodele` : JSON UTF-8 non chiffré. Modèle métier Dart pur
  `FichierEchangeBilan` (`encode` / `decode`, versionné, testable isolément) :
  `{ formatVersion: 1, exporte: { date, versionApp }, description,
     modeles: [TemplateDefinition.toJson], scores: [ScoreDefinition.toJson],
     bodyCharts: [{ uuid, nom, origine, imageBase64 }] }`. `formatVersion`
  **indépendante** des versions internes `TemplateDefinition` v1 /
  `ScoreDefinition` v2 (migration à la lecture, R1.22 ; refus si trop récente).
- **Collecte des dépendances** (export) : parcours récursif de chaque
  `TemplateDefinition` coché → ensemble des `scoreUuid` et `fondUuid` (champs
  score / body chart, y compris en blocs, tableaux, colonnes) → scores et fonds
  ajoutés et **verrouillés** dans la sélection (R1.19). Dédoublonnage par `uuid`.
- **Images** : fonds encodés base64 depuis `imagePath` (asset packagé pour
  `predefini`, fichier non chiffré pour `importe`, R1.18). À l'import d'un fond
  **nouveau** ou **copié** : image décodée puis réécrite via
  `FondBodyChartRepository.importer` (origine `importe` ; un prédéfini importé
  ailleurs devient un fond importé local — même rendu).
- **Diff d'import** : pour chaque élément du fichier, comparaison par `uuid` puis
  par **contenu normalisé** (JSON canonique pour modèles/scores ; octets d'image
  + nom pour les fonds) → statut `nouveau` | `identique` | `conflit`
  (`StatutImport`). Les identiques sont réutilisés sans choix (R1.21).
- **Résolution de conflit** (R1.23–R1.25) : choix par élément
  `{ ecraser | ignorer | copier }`. `copier` → nouvel `uuid` + nom « (importé) »
  et **réécriture des références** `scoreUuid` / `fondUuid` dans les modèles
  **du même fichier** (table de correspondance ancien→nouveau uuid, appliquée
  avant insertion). `ecraser` → `update` de l'`uuid` existant. `ignorer` → rien.
- **Transaction** : application de l'import en **une transaction** (tout ou rien)
  après résolution de tous les conflits ; favori / preLivre forcés à `false`
  (R1.26). Aucun écrasement avant validation globale du récapitulatif. L'écriture
  fait un **upsert par `uuid`** (SELECT puis `update` si l'`uuid` existe, `insert`
  sinon) : `insertOnConflictUpdate` de Drift ne résout que le conflit de **PK
  `id`**, donc un écrasement par `uuid` lèverait une contrainte UNIQUE.
- **Dépendances verrouillées (import)** : seules les dépendances d'un modèle
  retenu au statut **`nouveau` ou `conflit`** sont cochées et verrouillées ; une
  dépendance **`identique`** est exclue du verrouillage (réutilisée telle quelle,
  R1.21 — le modèle importé pointe vers l'exemplaire déjà en base). L'UI ajoute
  ces dépendances verrouillées à la sélection pour que leur case soit cochée et
  que leur menu de résolution de conflit s'affiche.
- **UI** : `AssistantExportBilan` (dialogue : trois sections cochables, cases
  verrouillées pour les dépendances, champ **description**, bouton Exporter →
  `file_picker` saveFile) et `AssistantImportBilan` + `RecapImportBilan`
  (sélection fichier → récapitulatif statuts + choix de conflit → Importer).
  Entrées : menu de la librairie Base Bilan (Exporter / Importer) ; export aussi
  depuis l'éditeur (modèle courant pré-coché).
- **Exclusions** : données patient, bilans réalisés, favori, preLivre (R1.20).

## 10. Traçabilité des décisions

1. Séparation **structure figée / valeurs requêtables** (résout figer vs requêter, R9).
2. **Deux uuid** : `bilanUuid` + `ligneeUuid` ; `champUuid` abandonné (redondant).
3. Lignée **générée** à l'instanciation-template (initiale/enrichissement), **conservée** à la copie → continuité **généalogique**.
4. Granularité **1 champ = 1 lignée = 1 valeur** ; **case de tableau = champ** ; composites **sérialisés** ; un score (plusieurs résultats) est un composite **sans valeur chiffrée exposée**.
5. **Structure hybride** : définition en table `traitement_champs_bilan` (immuable, par lignée) + **agencement figé en JSON** (références `ligneeUuid` + 2 invariants d'intégrité).
6. **Suivi/Mémo = niveau traitement** (Lecture B) ; toutes les valeurs stockées ; le flag **déclenche l'affichage** rétroactif.
7. **Valeurs en 1b** (tables `bilan_valeurs` / `suivi_valeurs` à vraies FK) + **vue `UNION ALL`** `v_valeurs_indicateur` ; `traitementUuid` **non stocké** sur les valeurs (dérivable par provenance).
8. **Attributs** : `suivi`/`mémo` → traitement ; `désactivé`/`invisible PDF` → bilan (agencement JSON).
9. Nommage : la table des champs est **`traitement_champs_bilan`** (contient tous les champs, pas seulement les indicateurs).
10. **Librairie** : templates en **JSON** ; **scores** et **fonds** en tables dédiées (entités partagées) ; **fonds non chiffrés** (schémas génériques) ; **annotation vectorielle** dans la valeur (chiffrée par la base).
11. **Gel asymétrique** : score figé au **niveau lignée** (copié à l'instanciation, conservé à la copie — limitation assumée) ; body chart (fond + annotation) figé au **niveau bilan** (fond surchargeable à la réalisation).
12. **Stockage des valeurs hétérogènes (option hybride, §8.1)** : `typeValeur` + `valeurNum` (REAL, projection requêtable des valeurs chiffrées **uniques** — mesure, échelle — pour les courbes) + `valeurData` (JSON pour le reste).
13. **Score multi-résultats (tâche #5)** : un score contient plusieurs **résultats de score** (`r…`, chacun sa formule, dépendances entre résultats autorisées, références circulaires interdites) et **une** interprétation (simple ou avancée). Valeur de score **entièrement en `valeurData`** (`valeurNum` null) ; suivi par **tableau d'historique** (tous les résultats + interprétation), **pas de courbe** ; interprétation **modifiable par le kiné** à la réalisation.
14. **Favori de template (R1.11–R1.14)** : colonne dédiée `templates.favori` (hors JSON `structure`), basculée depuis la carte de la liste avec écriture immédiate ; favoris en tête (`ORDER BY favori DESC, nom ASC`) ; non exporté, remis à `false` à la duplication/import ; `schemaVersion` 3.
15. **Éditeur de modèle (tâche #6, R2.7–R2.20, §9.1.1, §9.6)** : sections affichées une à une via un **navigateur** réordonnable (onglets **ou** rail latéral, à trancher à l'usage — §9.6.1) + boutons **précédente / suivante** en haut et en bas (éditeur **et** réalisation) ; palette à **droite** ; **blocs titrés imbricables** (3 niveaux max) ; élément **texte** statique (titre/paragraphe, sans lignée), tableau = un champ par case ; structure JSON **récursive** avec `uuid` local par section/bloc/champ et `version` ; **palette latérale** (clic = insertion en dernier, glisser = position de dépôt), permanente ≥ 1100 px sinon tiroir ; glisser-déposer maison (`Draggable`/`DragTarget`).
```
