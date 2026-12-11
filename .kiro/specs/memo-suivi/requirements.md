# Spec « memo-suivi » — Onglet Mémo du traitement

> Périmètre de cette première passe : **le contenu de l'onglet Mémo** uniquement.
> L'onglet Suivi (notes datées, prises de valeur hors bilan) sera spécifié ensuite.
> La carte « Suivi » de l'onglet Mémo n'affiche qu'un extrait de cet onglet Suivi.
>
> Ordre de livraison voulu : structure des écrans Mémo et Suivi d'abord, puis insertion des
> champs suivis et de leur historique (`.kiro/specs/bilan/requirements.md`, Requirement 9).

## Introduction

L'onglet **Mémo** du traitement sert de tableau de bord rapide : rappels sur le patient,
une note libre, les dernières valeurs marquées « mémo » issues des bilans, et un accès au suivi.

## Glossaire

- **Champ mémo (fiche patient)** : champ de la fiche patient portant l'attribut mémo.
- **Champ mémo (bilan)** : champ de bilan portant l'attribut mémo (R6 de la spec `bilan`).
- **Note** : texte libre unique attaché à un traitement (distinct des notes datées de l'onglet Suivi).
- **Lignée** : identifiant d'un champ à travers les bilans d'un traitement (`ligneeUuid`, spec `bilan`, design §2).

## Requirements

### Requirement 1 — Accès à la fiche patient depuis le traitement

**User story:** En tant que kiné, je veux consulter la fiche patient depuis un traitement, sans quitter le traitement.

#### Acceptance Criteria

1. WHEN le kiné consulte un traitement THEN le système SHALL proposer un bouton, dans l'en-tête du traitement, qui ouvre la **fiche patient dans un modal**.
2. WHEN la fiche patient est ouverte dans ce modal THEN le système SHALL permettre au kiné de **marquer ou démarquer les champs en mémo**, selon le même principe que les champs de bilan (bascule de l'attribut mémo).
3. The modal SHALL ne pas modifier les données patient autrement que par l'attribut mémo ; l'édition complète reste dans la fiche patient.

### Requirement 2 — Attribut mémo des champs de la fiche patient

**User story:** En tant que kiné, je veux choisir quels éléments de la fiche patient sont rappelés dans chaque traitement.

#### Acceptance Criteria

1. The système SHALL stocker l'attribut mémo d'un champ de fiche patient **par traitement**, indépendamment des bilans. *(Hypothèse à confirmer : le rappel est propre au traitement, pas au patient.)*
1a. **Tous** les champs de la fiche patient SHALL être éligibles au mémo, y compris le NIR, sur le même principe que les champs de bilan.
2. The table qui porte cet attribut SHALL être **sync-ready** (`.kiro/steering/sync-ready.md` : `uuid`, `dateCreation`, FK par uuid).
3. WHEN l'attribut mémo d'un champ de fiche patient change THEN le système SHALL NOT modifier la valeur de ce champ.

### Requirement 3 — Structure de l'onglet Mémo

**User story:** En tant que kiné, je veux voir les informations utiles d'un traitement d'un coup d'œil.

#### Acceptance Criteria

1. The onglet Mémo SHALL afficher quatre cartes, dans cet ordre : **Bilan mémo**, **Note**, **Suivi**, **Rappel patient**. La carte Bilan mémo est deux fois plus large que les autres (deux colonnes quand la mise en page en compte au moins deux) et affiche chaque valeur en entier, sans troncature.
2. The onglet Mémo SHALL être l'onglet **Mémo** de la fiche traitement déjà défini (ordre : Mémo, Bilans, Suivi, Exercices).
3. WHEN une carte n'a aucun contenu à afficher THEN le système SHALL la **masquer** (pas d'état vide). Cas visés : Rappel patient sans champ mémo ni anniversaire dans la fenêtre ; Bilan mémo sans valeur ; Suivi sans note.
4. The carte **Note** SHALL toujours être affichée, même vide, car elle sert de point d'entrée à la saisie de la note.

### Requirement 4 — Carte Rappel patient

**User story:** En tant que kiné, je veux voir d'un coup d'œil les éléments de la fiche patient à garder en tête, et son anniversaire s'il est proche.

#### Acceptance Criteria

1. The carte SHALL afficher la **valeur** de chaque champ de fiche patient marqué mémo pour ce traitement.
2. WHEN la date d'anniversaire du patient est à **7 jours au plus** de la date du jour (avant ou après) THEN la carte SHALL afficher un **indicateur d'anniversaire** avec une icône gâteau et le libellé :
   - « dans x jours » si l'anniversaire est à venir ;
   - « il y a x jours » si l'anniversaire est passé.
3. WHEN la date d'anniversaire est en dehors de cette fenêtre de ±7 jours THEN la carte SHALL NOT afficher d'indicateur d'anniversaire.
4. *(Hypothèse : l'anniversaire du jour s'affiche « aujourd'hui ».)*

### Requirement 5 — Carte Note

**User story:** En tant que kiné, je veux garder une note courte et persistante sur le traitement.

#### Acceptance Criteria

1. The carte SHALL contenir **une seule note** par traitement, sous forme de **champ multiligne**.
2. WHEN le kiné active la carte THEN le système SHALL ouvrir l'édition de la note **dans un modal**. La note SHALL être enregistrée par un bouton **Valider** du modal ; fermer le modal sans valider SHALL annuler la modification.
3. The note SHALL être **distincte** des notes datées de l'onglet Suivi.
4. WHEN la note est vide THEN la carte SHALL afficher un texte d'invite.

### Requirement 6 — Carte Bilan mémo

**User story:** En tant que kiné, je veux voir la dernière valeur connue de chaque information marquée mémo dans les bilans du traitement.

#### Acceptance Criteria

1. The carte SHALL afficher, pour chaque **lignée** de champ marqué mémo dans le traitement, la **dernière valeur** saisie.
2. La « dernière valeur » SHALL être la valeur la plus récente de la lignée, **toutes sources confondues** : valeur saisie dans un bilan **et** prise de valeur hors bilan (session de suivi). La date de référence est la date de la valeur (date du bilan ou date de la session de suivi).
3. WHEN deux valeurs d'une même lignée ont la **même date** THEN la carte SHALL retenir la **dernière saisie** (`dateMiseAJour` la plus récente).
4. The carte SHALL indiquer, pour chaque valeur, sa **date** et son **origine** (bilan ou suivi).
5. The attribut mémo SHALL être lu depuis `traitement_champs_bilan` (une seule source, design `bilan` §4).

### Requirement 7 — Carte Suivi

**User story:** En tant que kiné, je veux voir les dernières notes de suivi depuis l'onglet Mémo et y accéder en un clic.

#### Acceptance Criteria

1. The carte SHALL afficher **toutes les notes et photos** du **dernier jour** où l'onglet Suivi contient au moins une note. Les événements (messages reçus) SHALL NOT être affichés dans cette carte.
2. WHEN le kiné clique sur la carte THEN le système SHALL ouvrir l'**onglet Suivi** du traitement.

### Hors scope de cette passe

- Contenu de l'onglet Suivi (notes datées, prises de valeur hors bilan).
- Historique et graphique des champs suivis (R9 de `bilan`), et leur insertion dans l'onglet Suivi.
- Attributs « suivi » des champs de fiche patient (non demandés).

## Points ouverts

Aucun pour l'instant. Une validation de l'hypothèse « aujourd'hui » (R4.4) reste à confirmer.
