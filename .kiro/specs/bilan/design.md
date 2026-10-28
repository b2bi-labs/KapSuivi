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

Toutes les valeurs (à valeur chiffrée : mesure, score) sont stockées et
requêtables, **indépendamment** de `suivi`. Activer `suivi` ne conditionne que
l'**affichage/agrégation** : la courbe est reconstituée **rétroactivement** à
partir des valeurs déjà présentes de la lignée. Désactiver **arrête l'affichage**
mais **ne supprime jamais** de valeur (réactivable sans perte).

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
- **Score** = un seul champ. Sa **définition figée** (sous-champs + formule +
  plages) vit au **niveau lignée** (`traitement_champs_bilan.definitionScoreFigee`,
  §9.4), **pas** dans la valeur. La **valeur** ne porte que la **saisie** des
  sous-champs, le **résultat** chiffré et le **commentaire** (R4.6). Le résultat
  chiffré est la donnée exposée au suivi (R6.6 réserve le suivi aux valeurs
  chiffrées).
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
  valeurNum   REAL  NULL  ← projection REQUÊTABLE des valeurs CHIFFRÉES (mesure, échelle, résultat de score)
  valeurData  TEXT  NULL  ← JSON pour tout le reste (texte, listes, score complet, body chart...)
```

Règles :
- **Mesure / échelle** → `valeurNum` renseignée ; `valeurData` null.
- **Texte / liste / cases** → `valeurData` (JSON) ; `valeurNum` null.
- **Score** → `valeurData = { saisie, resultat, commentaire }` **ET**
  `valeurNum = resultat` (**duplication assumée** : miroir requêtable du résultat ;
  source de vérité = `valeurData`, `valeurNum` recalculé/réécrit à chaque saisie).
- **Body chart** → `valeurData = { fondUuid, annotation:{ traces:[...] } }` ; `valeurNum` null.

Pourquoi : le **suivi (R9) ne porte que sur des valeurs chiffrées** (R6.6), donc
une **unique** colonne `valeurNum` couvre 100 % des besoins de courbe/agrégat ; le
reste n'est jamais filtré en SQL (toujours relu en bloc pour réafficher le champ)
→ JSON. La vue `v_valeurs_indicateur` expose **`valeurNum`** (pas le blob).

Invariants :
- `typeValeur` doit rester cohérent avec le type du champ dans
  `traitement_champs_bilan` (source de vérité du type) — `typeValeur` est une
  **commodité de lecture** (quelle colonne lire sans jointure).
- Le **résultat d'un score** est réécrit dans `valeurNum` à chaque modification de
  la saisie (produit par le moteur de formules).

## 9. Librairie — templates, scores, fonds de body chart

La **Base Bilan** regroupe trois librairies globales (indépendantes des patients).
Principe de stockage : **beaucoup de structure/paramètres, peu de relations** →
**JSON** par défaut ; **tables dédiées** uniquement pour les entités **partagées
et réutilisables entre templates** (scores, fonds).

### 9.1 Templates — JSON

```
template
  uuid, nom, meta (pré-livré ? , ...),
  structure (JSON)   ← sections → blocs (classique|tableau) → champs typés + params ;
                       valeurs PAR DÉFAUT des 4 attributs ; références scoreUuid/fondUuid
  dateCreation, dateMiseAJour
```

- Structure **polymorphe** (chaque type de champ porte ses propres paramètres) et
  **rarement éditée** (surtout à la prise en main) → le JSON est optimal (lu/écrit
  en bloc) et **aligné sur l'import/export** (R1.6–1.10 : fichier d'échange).
- Un champ de type **score** ou **body chart** ne stocke qu'une **référence**
  (`scoreUuid` / `fondUuid`) dans le JSON — **FK logique**, mêmes 2 invariants
  d'intégrité que l'agencement (§3.1).

### 9.2 Scores — table dédiée, structure JSON interne

```
score
  uuid, nom,
  definition (JSON)  ← sous-champs valués + formule (expression) + plages d'interprétation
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

## 10. Traçabilité des décisions

1. Séparation **structure figée / valeurs requêtables** (résout figer vs requêter, R9).
2. **Deux uuid** : `bilanUuid` + `ligneeUuid` ; `champUuid` abandonné (redondant).
3. Lignée **générée** à l'instanciation-template (initiale/enrichissement), **conservée** à la copie → continuité **généalogique**.
4. Granularité **1 champ = 1 lignée = 1 valeur** ; **case de tableau = champ** ; composites **sérialisés** ; valeur chiffrée du score exposée.
5. **Structure hybride** : définition en table `traitement_champs_bilan` (immuable, par lignée) + **agencement figé en JSON** (références `ligneeUuid` + 2 invariants d'intégrité).
6. **Suivi/Mémo = niveau traitement** (Lecture B) ; toutes les valeurs stockées ; le flag **déclenche l'affichage** rétroactif.
7. **Valeurs en 1b** (tables `bilan_valeurs` / `suivi_valeurs` à vraies FK) + **vue `UNION ALL`** `v_valeurs_indicateur` ; `traitementUuid` **non stocké** sur les valeurs (dérivable par provenance).
8. **Attributs** : `suivi`/`mémo` → traitement ; `désactivé`/`invisible PDF` → bilan (agencement JSON).
9. Nommage : la table des champs est **`traitement_champs_bilan`** (contient tous les champs, pas seulement les indicateurs).
10. **Librairie** : templates en **JSON** ; **scores** et **fonds** en tables dédiées (entités partagées) ; **fonds non chiffrés** (schémas génériques) ; **annotation vectorielle** dans la valeur (chiffrée par la base).
11. **Gel asymétrique** : score figé au **niveau lignée** (copié à l'instanciation, conservé à la copie — limitation assumée) ; body chart (fond + annotation) figé au **niveau bilan** (fond surchargeable à la réalisation).
12. **Stockage des valeurs hétérogènes (option hybride, §8.1)** : `typeValeur` + `valeurNum` (REAL, projection requêtable des valeurs chiffrées — seul besoin du suivi) + `valeurData` (JSON pour le reste) ; résultat de score **dupliqué** dans `valeurNum`.
```
