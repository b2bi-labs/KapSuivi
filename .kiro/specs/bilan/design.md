# Bilan — Design (modèle de données)

> Ce document fige les décisions de **modèle de données** de la fonction Bilan,
> en complément de `requirements.md`. Il couvre l'**identité des entités**, la
> **structure** (snapshot), le **stockage des valeurs** et le **suivi des
> indicateurs**. Toutes les tables respectent la convention **sync-ready**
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
  dateCreation, dateMiseAJour

bilan                             ← INSTANCE (agencement figé vs template)
  uuid, traitementUuid (FK), templateSourceUuid, titre, date, statut
  agencementSnapshot (JSON)       ← sections/blocs/mise en forme + liste ordonnée
                                    de { ligneeUuid, desactive, invisiblePdf }
  dateCreation, dateMiseAJour

bilan_valeurs                     ← valeur saisie dans un bilan
  uuid, bilanUuid (FK → bilan.uuid), ligneeUuid
  UNIQUE (bilanUuid, ligneeUuid)
  valeur                          (scalaire OU JSON pour composites : voir §8)
  dateCreation, dateMiseAJour

suivi_valeurs                     ← prise de valeur hors bilan (R9.6, Phase 2c)
  uuid, sessionSuiviUuid (FK → session_suivi.uuid), ligneeUuid
  UNIQUE (sessionSuiviUuid, ligneeUuid)
  valeur, date
  dateCreation, dateMiseAJour

v_valeurs_indicateur (VUE)        ← source unique de lecture pour le suivi
  SELECT b.traitementUuid, v.ligneeUuid, v.valeur, b.date, 'bilan'  AS origine
    FROM bilan_valeurs v JOIN bilan b ON b.uuid = v.bilanUuid
  UNION ALL
  SELECT s.traitementUuid, v.ligneeUuid, v.valeur, v.date, 'suivi'  AS origine
    FROM suivi_valeurs v JOIN session_suivi s ON s.uuid = v.sessionSuiviUuid

bilan_tags + bilan_tag_liens      ← librairie de tags DISTINCTE (R7.8),
                                    même patron que traitement_tags/_liens
```

### 7.1 Requête de suivi (courbe d'un indicateur sur un traitement)

Affichée si `traitement_champs_bilan.suivi = true` pour la lignée :

```sql
SELECT date, valeur
FROM v_valeurs_indicateur
WHERE traitementUuid = :traitement
  AND ligneeUuid     = :lignee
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
- **Score** = un seul champ ; sous-champs + définition figée **sérialisés** ; la
  **valeur chiffrée résultante** est exposée comme donnée de premier niveau (c'est
  elle qui est suivie — R6.6 réserve le suivi aux valeurs chiffrées).

## 9. Traçabilité des décisions

1. Séparation **structure figée / valeurs requêtables** (résout figer vs requêter, R9).
2. **Deux uuid** : `bilanUuid` + `ligneeUuid` ; `champUuid` abandonné (redondant).
3. Lignée **générée** à l'instanciation-template (initiale/enrichissement), **conservée** à la copie → continuité **généalogique**.
4. Granularité **1 champ = 1 lignée = 1 valeur** ; **case de tableau = champ** ; composites **sérialisés** ; valeur chiffrée du score exposée.
5. **Structure hybride** : définition en table `traitement_champs_bilan` (immuable, par lignée) + **agencement figé en JSON** (références `ligneeUuid` + 2 invariants d'intégrité).
6. **Suivi/Mémo = niveau traitement** (Lecture B) ; toutes les valeurs stockées ; le flag **déclenche l'affichage** rétroactif.
7. **Valeurs en 1b** (tables `bilan_valeurs` / `suivi_valeurs` à vraies FK) + **vue `UNION ALL`** `v_valeurs_indicateur` ; `traitementUuid` **non stocké** sur les valeurs (dérivable par provenance).
8. **Attributs** : `suivi`/`mémo` → traitement ; `désactivé`/`invisible PDF` → bilan (agencement JSON).
9. Nommage : la table des champs est **`traitement_champs_bilan`** (contient tous les champs, pas seulement les indicateurs).
```
