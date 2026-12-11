# Design « memo-suivi » — Onglet Mémo du traitement

> Référence : `requirements.md` de cette spec. Chemins de code relatifs à `kapsuivi/`.
> Conventions : `.kiro/steering/sync-ready.md` (uuid, FK par uuid, dateCreation, dateMiseAJour).
> Modèle de suivi : `.kiro/specs/bilan/design.md` §4 à §7.

## 1. Vue d'ensemble

L'onglet Mémo remplace le placeholder `Mémo — Phase 2c` dans
`lib/features/traitements/presentation/screens/traitement_detail_screen.dart` (index 0).
Il contient quatre cartes lues depuis trois sources :

| Carte | Source de lecture | Écriture |
|---|---|---|
| Rappel patient | `patients` (valeurs) + `traitement_memo_patient` (choix mémo) | Bascules dans la fiche patient (modal) |
| Note | `traitements.notes_libres` (voir §4, point à trancher) | Modal, bouton Valider |
| Bilan mémo | `traitement_champs_bilan` (memo=true) + `bilan_valeurs` + `bilans` | Aucune (lecture seule) |
| Suivi | Notes et photos du fil de l'onglet Suivi (spec `suivi`) | Aucune depuis cet onglet |

## 2. Modèle de données

### 2.1 Table `traitement_memo_patient` (nouvelle)

Attribut mémo d'un champ de fiche patient, propre à un traitement.

```
traitement_memo_patient
  uuid              TEXT NOT NULL UNIQUE          (UUID v4)
  traitementUuid    TEXT NOT NULL  FK → traitements.uuid  ON DELETE CASCADE
  champPatient      TEXT NOT NULL                 (clé stable, voir §2.2)
  actif             BOOLEAN NOT NULL DEFAULT 0
  dateCreation      DATETIME NOT NULL
  dateMiseAJour     DATETIME NOT NULL
  UNIQUE (traitementUuid, champPatient)
```

Choix :
- **Une ligne par couple (traitement, champ)**, même quand `actif = 0`. Désactiver ne supprime
  jamais la ligne. Ainsi aucune suppression n'est nécessaire, ce qui reste compatible avec les
  tombstones de la Phase 3 (sync-ready §3).
- Basculer = **upsert** de la ligne : création si absente, sinon mise à jour de `actif` et de
  `dateMiseAJour`.
- Pas de colonne sur `patients` : le choix est propre au traitement (hypothèse R2.1 validée).

### 2.2 Clés des champs patient éligibles (R2.1a)

Tous les champs de la table `Patients` sont éligibles. Les clés sont des constantes Dart stables,
déclarées dans un fichier unique (`lib/features/traitements/domain/memo_champs_patient.dart`).
Elles ne dépendent pas du nom de colonne SQL, pour que le renommage d'une colonne ne casse pas les
lignes existantes.

| Clé | Colonne | Libellé affiché |
|---|---|---|
| `nom` | `nom` | Nom |
| `prenom` | `prenom` | Prénom |
| `dateNaissance` | `dateNaissance` | Date de naissance |
| `numeroSecu` | `numeroSecu` | NIR |
| `email` | `email` | Courriel |
| `sexe` | `sexe` | Sexe |
| `medecinTraitant` | `medecinTraitant` | Médecin traitant |
| `antecedents` | `antecedents` | Antécédents |
| `antecedentsFamiliaux` | `antecedentsFamiliaux` | Antécédents familiaux |
| `traitementsEnCours` | `traitementsEnCours` | Traitements en cours |
| `activiteProfession` | `activiteProfession` | Activité / profession |
| `loisirs` | `loisirs` | Loisirs |
| `habitudesConsommation` | `habitudesConsommation` | Habitudes de consommation |

Les champs `id`, `uuid`, `dateCreation`, `dateMiseAJour`, `archive`, `avatarPath` ne sont pas
éligibles. `email` et `numeroSecu` sont des données sensibles : elles sont affichées seulement
dans l'onglet, comme le reste du traitement. Aucun journal ne les écrit.

### 2.3 Note : colonne existante `traitements.notes_libres`

La table `traitements` a déjà une colonne `notesLibres` (`TextColumn`, nullable,
`lib/features/traitements/data/models/traitement.dart` l.20). Elle n'est lue par aucun écran.

**Proposition** : réutiliser cette colonne pour la carte Note. Pas de nouvelle table, la note suit
la ligne `traitements` (déjà sync-ready). La modification passe par `TraitementRepository` et met à
jour `dateMiseAJour`.
*Alternative* : une table dédiée `traitement_notes` (uuid, traitementUuid, texte, dates). Elle
ferait une colonne de plus à migrer sans bénéfice pour l'instant, puisque la note est unique.
**Décision** : réutilisation de `notes_libres` (validée).

### 2.4 Lecture « Bilan mémo » (aucune nouvelle table)

Une lignée est mémo si `traitement_champs_bilan.memo = 1` pour `(traitementUuid, ligneeUuid)`.
La carte lit les **deux sources de valeurs** (bilan et prise hors bilan) et retient, par lignée,
la valeur la plus récente. Décisions validées :

- Date de référence : la date de la valeur (`bilans.date` ou `sessions_suivi.dateSuivi`).
- Égalité de date : la valeur dont `dateMiseAJour` est la plus récente l'emporte.
- La requête lit directement `bilan_valeurs` et `suivi_valeurs`, sans passer par la vue
  `v_valeurs_indicateur`. La vue ne réexpose ni `valeurData` ni `dateMiseAJour`, et la modifier
  imposerait une migration. Cette lecture reste à valider à l'implémentation.

```sql
WITH valeurs AS (
  SELECT b.traitementUuid, v.ligneeUuid, b.date AS dateValeur, v.dateMiseAJour,
         v.valeurNum, v.valeurData, 'bilan' AS origine, b.uuid AS sourceUuid
  FROM bilan_valeurs v JOIN bilan b ON b.uuid = v.bilanUuid
  UNION ALL
  SELECT s.traitementUuid, v.ligneeUuid, s.dateSuivi AS dateValeur, v.dateMiseAJour,
         v.valeurNum, v.valeurData, 'suivi' AS origine, s.uuid AS sourceUuid
  FROM suivi_valeurs v JOIN sessions_suivi s ON s.uuid = v.sessionSuiviUuid
),
renseignees AS (
  SELECT * FROM valeurs
  WHERE valeurNum IS NOT NULL OR valeurData IS NOT NULL
),
dernieres AS (
  SELECT r.*, ROW_NUMBER() OVER (
           PARTITION BY r.ligneeUuid
           ORDER BY r.dateValeur DESC, r.dateMiseAJour DESC) AS rang
  FROM renseignees r
  WHERE r.traitementUuid = :traitementUuid
)
SELECT t.ligneeUuid, t.libelle, t.type, t.unite,
       d.origine, d.sourceUuid, d.dateValeur, d.valeurNum, d.valeurData
FROM traitement_champs_bilan t
JOIN dernieres d ON d.ligneeUuid = t.ligneeUuid AND d.rang = 1
WHERE t.traitementUuid = :traitementUuid
  AND t.memo = 1;
```

Index requis : `bilan_valeurs(ligneeUuid)` (bilan design §10.15) et `suivi_valeurs(ligneeUuid)`.
Le filtre `traitementUuid` de `dernieres` est appliqué avant le classement, pour que le classement
ne porte que sur les valeurs du traitement.

### 2.5 Migration

- `schemaVersion` passe de **5** à **6** (`lib/core/database/app_database.dart` l.82).
- Bloc `if (from < 6)` dans `onUpgrade` : création de `traitement_memo_patient` et de son index.
  Aucun backfill : la table est vide au départ, et l'absence de ligne vaut `actif = false`.
- La colonne `notes_libres` existe déjà, donc aucune modification de `traitements` si l'option
  §2.3 est retenue.
- Vérification : une base v5 avec des traitements se migre vers v6 sans perte de données
  (test automatisé à décider, voir §7).

## 3. Architecture de code

```
lib/features/traitements/
  domain/memo_champs_patient.dart        clés et libellés des champs patient (§2.2)
  domain/anniversaire.dart               calcul pur de l'indicateur (§4.2)
  data/models/traitement_memo_patient.dart   table Drift (§2.1)
  data/repositories/memo_repository.dart     lecture/écriture du mémo (§3.1)
  presentation/memo/
    onglet_memo.dart                     les quatre cartes, masquage (R3.3)
    carte_rappel_patient.dart
    carte_note.dart                      carte + modal d'édition
    carte_bilan_memo.dart
    carte_suivi.dart                     stub tant que la spec suivi n'est pas livrée

lib/features/patients/presentation/
  fiche/fiche_patient_vue.dart           corps réutilisable de la fiche (§3.2)
  screens/patient_detail_screen.dart     page routée, enveloppe de fiche_patient_vue
```

### 3.1 `MemoRepository`

Même patron que les autres repositories : classe qui reçoit `AppDatabase`, sans DAO Drift.

- `Stream<Set<String>> watchChampsPatientMemo(traitementUuid)` : clés dont `actif = 1`.
- `Future<void> basculerChampPatientMemo(traitementUuid, champPatient, actif)` : upsert
  (génère `uuid` et `dateCreation` à la création, renseigne `dateMiseAJour`).
- `Stream<List<LigneBilanMemo>> watchBilanMemo(traitementUuid)` : requête du §2.4.
- Note : passe par `TraitementRepository.updateNotesLibres(uuid, texte)` (§2.3), qui met à jour
  `dateMiseAJour`.

Les providers Riverpod suivent les providers existants (`traitementRepositoryProvider` et
`traitementByIdProvider`). Les flux sont des `StreamProvider.family` indexés par `traitementUuid`.

### 3.2 Fiche patient en modal (R1)

`PatientDetailScreen` est aujourd'hui une page routée et autonome (Scaffold). Pour l'ouvrir en
modal sans dupliquer le code :

1. Extraire le corps de la fiche dans `FichePatientVue(patientId, modeMemo: TraitementUuid?)`.
2. `PatientDetailScreen` devient une enveloppe Scaffold autour de `FichePatientVue` (route
   inchangée, `/patients/:id`).
3. L'ouverture depuis le traitement passe par `showAppFormModal(pleinEcran: true, body: ...)`
   (`lib/core/widgets/app_form_modal.dart`).
4. En `modeMemo`, chaque ligne de champ affiche une **bascule mémo** (icône, active/inactive). La
   bascule appelle `basculerChampPatientMemo`. Aucune autre édition n'est proposée dans ce mode.
   L'édition complète reste accessible hors de ce mode (R1.3).

Dans le modal, les écritures de la bascule ne modifient que `traitement_memo_patient`. La valeur
du champ patient n'est pas touchée (R2.3).

### 3.3 Bouton d'accès (R1.1)

Une icône « Fiche patient » est ajoutée dans les `actions` de l'AppBar de `TraitementDetailScreen`.
Elle ouvre la modal décrite en §3.2 avec le `patientId` du traitement.

## 4. Cartes

### 4.1 Rappel patient

- Valeurs : pour chaque clé `actif` de `traitement_memo_patient`, afficher le libellé et la valeur
  formatée (date au format `dd/MM/yyyy`, NIR formaté `X XX XX XX XXX XXX XX` comme dans la fiche).
- Indicateur d'anniversaire : calcul pur `indicateurAnniversaire(dateNaissance, aujourd'hui)` dans
  `domain/anniversaire.dart`.
  - Prochaine occurrence `P` = anniversaire de l'année courante, ou de l'année suivante s'il est
    déjà passé. Occurrence précédente `Q` = anniversaire de l'année courante, ou de l'année
    précédente s'il n'est pas encore arrivé.
  - Si `P - aujourd'hui <= 7 jours` : libellé « dans x jours » (« aujourd'hui » si x = 0).
  - Si `aujourd'hui - Q <= 7 jours` : libellé « il y a x jours ».
  - Sinon : `null`, pas d'indicateur (R4.3).
  - Icône gâteau, comme spécifié.
  - 29 février : l'anniversaire est fixé au 1er mars les années non bissextiles (validé).
- Masquage (R3.3) : la carte est masquée si aucun champ n'est actif **et** aucun indicateur n'est
  affiché.

### 4.2 Note

- Affichage : le texte de `notes_libres` (limité à quelques lignes), ou une invite si vide (R5.4).
- Clic : ouvre `showAppFormModal` avec un `TextField` multiligne pré-rempli.
- Bouton **Valider** : écrit la note. Fermer sans valider annule (R5.2). Pas de sauvegarde
  automatique.
- La carte est toujours affichée (R3.4).

### 4.3 Bilan mémo

- Une ligne par lignée mémo : libellé, valeur formatée selon le type (mesure : valeur + unité ;
  autres types : `valeurData` résumé), date et origine (bilan ou suivi) de la valeur (R6.3, R6.4).
- Masquée si aucune lignée n'a de valeur (R3.3).
- Clic : pas d'action dans cette passe.

### 4.4 Suivi

- Source : notes et photos du dernier jour contenant au moins une note du fil de l'onglet Suivi
  (`memo-suivi` R7.1, `suivi` R4 et R5). Les événements sont exclus.
- **Dépendance** : cette carte ne peut être implémentée qu'après le design de la spec `suivi`.
  D'ici là, `carte_suivi.dart` est un stub masqué (R3.3).
- Clic : bascule sur l'onglet Suivi (index 2 de `SectionTabBar`).

## 5. Ordre des cartes et onglet

`OngletMemo` affiche les cartes dans l'ordre Bilan mémo, Note, Suivi, Rappel patient (R3.1). La carte Bilan mémo occupe deux colonnes (`ColonnesCartes.nbColonnes`, une seule en écran étroit) et affiche ses valeurs en entier. Le
masquage se fait carte par carte. La Note n'est jamais masquée (R3.4).

## 6. Sécurité (esprit HDS)

- Les données patient affichées dans l'onglet sont dans la base chiffrée SQLCipher. Rien de
  nouveau n'est stocké hors base.
- Aucune donnée mémo n'est écrite dans les logs ni dans les notifications.

## 7. Tests

Tests dans l'esprit des tests existants du projet (la spec `bilan` en prévoit à chaque étape) :

- **Unitaires** : calcul d'anniversaire (fenêtre ±7 jours, 29 février, anniversaire du jour) ;
  clés et libellés des champs patient ; requête du §2.4 (dernière valeur, départage à même date,
  mélange bilan / suivi) ; migration v5 vers v6.
- **Repository** : bascule mémo (upsert, pas de suppression) sur base de test.
- **Widget** : masquage des cartes, bascules du modal fiche patient, carte Note (Valider / annuler).

## 8. Points à confirmer

Tous les points de conception sont validés. Rien n'est en attente pour ce design.
