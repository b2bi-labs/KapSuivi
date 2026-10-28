# Bilan — Design (modèle de données)

> Ce document fige les décisions de **modèle de données** de la fonction Bilan,
> en complément de `requirements.md`. Il se concentre sur l'**identité des
> entités**, le **stockage des valeurs** et le **suivi des indicateurs**.
> Toutes les tables décrites ici respectent la convention **sync-ready**
> (`.kiro/steering/sync-ready.md`).
>
> Statut : décisions validées. Reste ouvert (non tranché dans ce document) :
> la représentation interne de la **structure du snapshot** (JSON sérialisé vs
> tables dédiées) — voir §6.

## 1. Problème central : figer vs requêter

Un **bilan réalisé** est un **snapshot figé** vis-à-vis de son template
(R7.1, R11.4) : modifier un template/score/fond n'affecte pas les bilans déjà
réalisés. Un snapshot est donc idéal pour **figer et réafficher**, mais opaque
pour **interroger** une valeur dans le temps.

Or le **suivi d'indicateurs** (R9) exige l'inverse : retrouver, trier et agréger
les valeurs d'un même indicateur **à travers les bilans** d'un traitement
(tableau, graphique). R9.1 l'impose explicitement : historisation **requêtable**,
« **pas uniquement dans le snapshot figé** ».

**Décision :** on **sépare la structure (figée) des valeurs (requêtables)**.
Le snapshot décrit la structure du bilan ; les valeurs vivent dans une table
dédiée requêtable. Le suivi n'est alors qu'un filtre/agrégat sur les valeurs.

## 2. Identité des entités — DEUX uuid

Chaque **champ** d'un bilan réalisé porte **deux** identifiants, aux rôles
orthogonaux (il n'y a **pas** de troisième `champUuid` : supprimé car redondant) :

| Identifiant | Porté par | Commun à… | Rôle |
|---|---|---|---|
| **`bilanUuid`** | le bilan réalisé | tous les champs/valeurs de **ce** bilan | « dans quel bilan ? » (regroupe) |
| **`ligneeUuid`** | chaque champ | les copies successives du **même** champ, de bilan en bilan | « quel champ / quel indicateur ? » (identifie + relie dans le temps) |

Une **valeur** est donc localisée **sans ambiguïté** par le couple
**`(bilanUuid, ligneeUuid)`**.

### 2.1 Règle de génération des uuid

| Moment de création du champ | `ligneeUuid` |
|---|---|
| **Instanciation depuis un template** — bilan complet initial **OU** import d'une section en enrichissement live (R8.1) | **généré (neuf)** |
| **Copie de bilan** — intermédiaire / final (R8.4) | **conservé** (recopié du bilan source) |

Conséquences :
- Importer **deux fois la même section** dans un bilan produit **deux lignées
  distinctes** → pas de collision, et deux indicateurs distincts (comportement
  voulu : ce sont bien deux champs).
- La **continuité du suivi est généalogique** : deux bilans ne partagent un
  indicateur que s'ils descendent l'un de l'autre par « Copier le bilan ».
  Deux bilans créés **indépendamment** depuis le même template ont des lignées
  **différentes** pour le même champ → ils ne sont **pas** dans la même courbe.
  C'est une **règle d'usage** à exposer au kiné (pour chaîner un suivi : copier
  le bilan précédent).

## 3. Granularité des valeurs — « un champ = une lignée = une valeur »

**Règle :** une ligne de `bilan_valeurs` = **une valeur par champ et par bilan**.
Il n'existe donc jamais deux valeurs pour le même `(bilanUuid, ligneeUuid)`
→ ce couple est une clé **UNIQUE**.

Déclinaison par type :
- **Tableau** = pure **mise en forme** (nb lignes/colonnes, en-têtes). **Chaque
  case est un champ à part entière**, avec sa **propre lignée** et sa propre
  ligne de valeur. Un tableau 2×3 = 6 champs = 6 lignées = 6 valeurs.
  Un tableau « suivi » suit donc **chaque case** comme un indicateur indépendant.
- **Cases à cocher multiples** = **un seul champ** ; les choix sont **sérialisés**
  (JSON/liste) dans **une** valeur.
- **Score** = **un seul champ** ; sous-champs + définition figée **sérialisés** ;
  la **valeur chiffrée résultante** est exposée comme donnée de premier niveau
  (c'est elle qui est suivie).

Les champs composites (cases multiples, score) n'étant pas filtrables en SQL pur
(sous-valeurs sérialisées) est **acceptable** : seuls les champs à **valeur
chiffrée unique** (mesure, score) sont éligibles au suivi (R6.6).

## 4. Suivi & Mémo — la source de vérité est le TRAITEMENT (Lecture B)

Les attributs **`suivi`** et **`mémo`** (deux des quatre attributs de champ,
R6.1) ne sont **pas** stockés comme état propre du bilan/snapshot. Leur **source
de vérité unique** est une table au **niveau du traitement**.

- La **valeur par défaut** de ces attributs est héritée du **template** à
  l'instanciation et matérialisée au niveau traitement via le `ligneeUuid`.
- L'**interface** pour (dé)activer suivi/mémo est présentée **dans la réalisation
  du bilan**, mais l'écriture se fait dans la table niveau-traitement (façade).
- `suivi`/`mémo` valent pour **toute la lignée** dans le traitement, pas par
  bilan isolé.

### 4.1 Toutes les valeurs sont stockées ; le flag déclenche l'affichage

**Toutes** les valeurs (à valeur chiffrée : mesure, score) sont stockées dans
`bilan_valeurs` et requêtables, **indépendamment** du flag `suivi`.
Activer `suivi` ne conditionne **que l'affichage/agrégation** : la courbe est
reconstituée **rétroactivement** à partir des valeurs déjà présentes de la
lignée. Désactiver `suivi` **arrête l'affichage** mais **ne supprime jamais** les
valeurs (réactivable sans perte).

## 5. Schéma des tables (logique)

> Toutes les tables : `uuid` (PK métier), `dateCreation`, `dateMiseAJour`
> (sync-ready). L'`id` auto-incrémenté reste PK technique locale uniquement.

```
bilan                                 ← INSTANCE (snapshot figé vs template)
  uuid                                  (= bilanUuid)
  traitementUuid (FK → traitements.uuid)
  templateSourceUuid                    (traçabilité ; pas un lien vivant)
  titre, date, statut                   (R7.2–7.5)
  structureSnapshot                     (structure figée ; voir §6)
  dateCreation, dateMiseAJour

bilan_valeurs                         ← REQUÊTABLE (toutes les valeurs)
  uuid
  bilanUuid  (FK → bilan.uuid)
  ligneeUuid
  UNIQUE (bilanUuid, ligneeUuid)        ← règle « 1 champ = 1 lignée = 1 valeur »
  valeur                                (scalaire OU JSON pour composites)
  dateCreation, dateMiseAJour

traitement_indicateurs                ← SOURCE DE VÉRITÉ des flags suivi/mémo (B)
  uuid
  traitementUuid (FK → traitements.uuid)
  ligneeUuid                            (clé de rapprochement avec bilan_valeurs)
  libelle, unite                        (repris du champ d'origine, R9.2)
  suivi (bool)                          (état courant, niveau traitement)
  memo  (bool)
  dateCreation, dateMiseAJour

bilan_tags + bilan_tag_liens          ← librairie de tags DISTINCTE (R7.8),
                                         même patron que traitement_tags/_liens
```

### 5.1 Requête de suivi (courbe d'un indicateur sur un traitement)

Affichée si `traitement_indicateurs.suivi = true` pour la lignée :

```sql
SELECT b.date, v.valeur
FROM bilan_valeurs v
JOIN bilan b ON b.uuid = v.bilanUuid
WHERE b.traitementUuid = :traitement
  AND v.ligneeUuid    = :lignee
ORDER BY b.date;
```

## 6. Point encore ouvert — représentation de `structureSnapshot`

Deux options à trancher (hors de ce document) :
- **JSON sérialisé** : simple, mais structure semi-opaque ; certains attributs
  structurels ne sont pas filtrables en SQL sans désérialisation.
- **Tables dédiées** (sections / blocs / champs) : plus lourd, mais tout devient
  requêtable et plus naturellement sync-ready.

Ce choix interagit avec §3 (les **cases de tableau sont des champs** à part
entière avec lignée) et devra être cohérent avec la génération des `ligneeUuid`.

## 7. Traçabilité des décisions (résumé)

1. **Séparation structure (figée) / valeurs (requêtables)** — résout figer vs requêter (R9).
2. **Deux uuid** : `bilanUuid` (instance) + `ligneeUuid` (champ + lignée) ; `champUuid` supprimé (redondant).
3. **Génération des lignées** : neuves à l'instanciation-template (initiale ou enrichissement), **conservées** à la copie → continuité **généalogique** du suivi.
4. **Granularité** : 1 champ = 1 lignée = 1 valeur/bilan ; **case de tableau = champ** ; composites (cases multiples, score) **sérialisés** ; valeur chiffrée du score exposée pour le suivi.
5. **Suivi/Mémo = niveau traitement (Lecture B)** : source de vérité unique ; UI dans la réalisation ; toutes les valeurs stockées ; le flag **déclenche l'affichage** (rétroactif, sans perte).
