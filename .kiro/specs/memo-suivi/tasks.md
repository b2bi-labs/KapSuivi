# Tâches « memo-suivi » — Onglet Mémo du traitement

> Références : `requirements.md` (R) et `design.md` (§).
> Chaque étape se termine par `flutter analyze` sans erreur, et la fonctionnalité doit être
> vérifiée à l'écran.
> Tests : chaque tâche livre ses tests dans l'esprit des tests existants (design §7).

| # | Tâche | Dépend de | Requirements | Design |
|---|---|---|---|---|
| **M1** | Migration v6 : table `traitement_memo_patient` (sync-ready) | — | R2.2 | §2.1, §2.5 |
| **M2** | Clés des champs patient éligibles + calcul d'anniversaire (fonctions pures) | — | R2.1a, R4.2, R4.3 | §2.2, §4.1 |
| **M3** | `MemoRepository` : bascule mémo patient, flux des clés actives | M1 | R2.1, R2.3 | §3.1 |
| **M4** | Fiche patient réutilisable (`FichePatientVue`) + route inchangée | — | R1.2 | §3.2 |
| **M5** | Modal fiche patient depuis le traitement, bascules mémo | M3, M4 | R1.1, R1.2, R1.3 | §3.2, §3.3 |
| **M6** | Onglet Mémo : structure, masquage des cartes, remplacement du placeholder | — | R3.1, R3.2, R3.3 | §5 |
| **M7** | Carte Rappel patient (valeurs + indicateur gâteau ±7 jours) | M2, M3, M6 | R4.1 à R4.4 | §4.1 |
| **M8** | Carte Note : lecture, modal, bouton Valider | M6 | R3.4, R5.1 à R5.4 | §4.2 |
| **M9** | Carte Bilan mémo : dernière valeur par lignée (bilan et suivi) | M6 | R6.1 à R6.4 | §2.4, §4.3 |
| **M10** | Carte Suivi : stub masqué, puis contenu | M6 ; contenu après la spec `suivi` | R7.1, R7.2 | §4.4 |

## Détail

### M1 — Migration v6

- `schemaVersion` 5 → 6 dans `lib/core/database/app_database.dart`.
- Déclarer la table Drift `TraitementMemoPatient` (uuid unique, FK `traitementUuid` vers
  `traitements.uuid` avec cascade, `champPatient`, `actif`, `dateCreation`, `dateMiseAJour`,
  unicité `(traitementUuid, champPatient)`).
- Bloc `if (from < 6)` dans `onUpgrade` : `createTable` et index.
- Régénérer `app_database.g.dart` (`build_runner`, voir `.kiro/steering/tech.md`).
- Vérifier : ouverture d'une base existante (v5) sans erreur, puis lecture de tous les traitements.

### M2 — Clés et anniversaire

- `domain/memo_champs_patient.dart` : enum ou constantes des 13 clés et de leurs libellés (§2.2).
- `domain/anniversaire.dart` : `IndicateurAnniversaire? indicateurAnniversaire(DateTime dateNaissance, DateTime aujourd'hui)`.
  Renvoie `null`, ou un objet avec `jours` et `passe` (vrai si « il y a »).
- Points à respecter : fenêtre de ±7 jours incluse ; anniversaire du jour = « aujourd'hui » ;
  29 février (§8.2 du design).

### M3 — MemoRepository

- Upsert par `(traitementUuid, champPatient)` : création avec `uuid` (package `uuid`) et
  `dateCreation`, sinon mise à jour de `actif` et de `dateMiseAJour`.
- Ne jamais supprimer une ligne (§2.1).
- Provider `memoRepositoryProvider` et `champsPatientMemoProvider` (`StreamProvider.family`).

### M4 — Fiche patient réutilisable

- Extraire le corps de `PatientDetailScreen` dans `FichePatientVue(patientId, {TraitementUuid? modeMemo})`.
- `PatientDetailScreen` reste la page routée `/patients/:id` et délègue à `FichePatientVue`.
- Pas de changement de comportement visible à ce stade. Contrôle manuel de la fiche avant M5.

### M5 — Modal et bascules

- Icône « Fiche patient » dans l'AppBar de `TraitementDetailScreen` (R1.1).
- `showAppFormModal(pleinEcran: true)` avec `FichePatientVue(modeMemo: traitementUuid)`.
- En `modeMemo`, une bascule par ligne de champ, qui appelle `basculerChampPatientMemo`.
- Une bascule ne touche jamais la valeur du champ (R2.3). Contrôle : la fiche patient garde ses
  valeurs après plusieurs bascules.

### M6 — Structure de l'onglet

- `presentation/memo/onglet_memo.dart` : quatre cartes dans l'ordre R3.1.
- Remplacer le placeholder `Mémo — Phase 2c` dans `traitement_detail_screen.dart` (index 0).
- Masquage par carte : `Rappel patient`, `Bilan mémo` et `Suivi` se masquent quand vides ; `Note` reste visible (R3.4).

### M7 — Rappel patient

- Lire les clés actives, afficher les valeurs formatées (date, NIR formaté).
- Indicateur d'anniversaire : icône gâteau et libellé « dans x jours » / « il y a x jours » /
  « aujourd'hui », uniquement dans la fenêtre de ±7 jours (R4.2, R4.3).
- Masquée si aucune clé active et aucun indicateur (R3.3).

### M8 — Carte Note

- Lecture de `traitements.notes_libres` (§2.3, validé).
- Modal `showAppFormModal` avec un champ multiligne et un bouton **Valider** ; fermer sans valider annule (R5.2).
- Écriture via `TraitementRepository.updateNotesLibres` (met à jour `dateMiseAJour`).
- Invite affichée quand la note est vide (R5.4).

### M9 — Carte Bilan mémo

- Requête du design §2.4 (bilan et prise hors bilan) dans `MemoRepository.watchBilanMemo`.
- Affichage : libellé, valeur (par type), date et origine de la valeur (R6.4).
- Tests : traitement avec une valeur bilan et une prise hors bilan pour la même lignée (la plus
  récente gagne) ; deux valeurs à même date (la dernière saisie gagne).

### M10 — Carte Suivi

- Étape 1 : stub `carte_suivi.dart` masqué, pour que l'onglet soit complet sans elle.
- Étape 2, après le design de la spec `suivi` : notes et photos du dernier jour, clic vers l'onglet Suivi (R7.2).

## Ordre de livraison proposé

1. M1, M2, M4 en parallèle (sans dépendance).
2. M3, M6.
3. M5, M7, M8, M9.
4. M10 étape 1 ; M10 étape 2 après la spec `suivi`.

## Points ouverts

Aucun. Les décisions de conception sont validées.
