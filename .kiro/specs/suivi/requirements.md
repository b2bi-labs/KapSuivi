# Spec « suivi » — Onglet Suivi du traitement

> Périmètre de cette passe : **la structure de l'onglet Suivi** (fil de messages, panneau des
> courbes, photos). Les courbes et l'historique des champs suivis (`.kiro/specs/bilan/requirements.md`,
> Requirement 9) sont livrés **après** cette structure et y seront insérés.
>
> Contenu de l'onglet Mémo : `.kiro/specs/memo-suivi/requirements.md`.

## Introduction

L'onglet Suivi du traitement est un **fil de messages** façon SMS. Les notes que le kiné rédige
apparaissent comme des messages envoyés. Les événements du traitement (bilan créé, mesure saisie)
apparaissent comme des messages reçus. Un panneau dédié affiche les courbes des champs suivis.

## Glossaire

- **Note** : message envoyé par le kiné. Texte, avec une photo optionnelle.
- **Événement** : message reçu, généré automatiquement par le système à partir d'une action sur le traitement.
- **Fil** : liste chronologique des notes et des événements du traitement.
- **Panneau des courbes** : panneau qui affiche l'historique des champs suivis.

## Requirements

### Requirement 1 — Structure de l'onglet

**User story:** En tant que kiné, je veux un seul endroit pour suivre les échanges et les courbes d'un traitement.

#### Acceptance Criteria

1. The onglet Suivi SHALL être composé de deux zones : le **fil** de messages et le **panneau des courbes**.
2. WHEN l'écran est en **paysage** THEN le fil et le panneau des courbes SHALL être affichés **côte à côte**.
3. WHEN l'écran est en **portrait** THEN le panneau des courbes SHALL être un **panneau latéral qui coulisse** par-dessus le fil, à l'ouverture comme à la fermeture.

### Requirement 2 — Fil de messages

**User story:** En tant que kiné, je veux relire la chronologie d'un traitement comme une conversation.

#### Acceptance Criteria

1. The fil SHALL afficher les notes et les événements dans **l'ordre chronologique**, le plus récent en bas. *(Hypothèse de style SMS, à confirmer.)*
2. The note SHALL apparaître comme un **message envoyé** (aligné à droite).
3. The événement SHALL apparaître comme un **message reçu** (aligné à gauche).
4. The fil SHALL afficher une **date** pour chaque message.

### Requirement 3 — Événements

**User story:** En tant que kiné, je veux que les actions importantes apparaissent dans le fil sans que je les saisisse.

#### Acceptance Criteria

1. The système SHALL générer **automatiquement** un événement dans le fil lorsqu'un bilan est créé dans le traitement.
2. The système SHALL générer **automatiquement** un événement dans le fil lorsqu'une valeur d'un champ suivi est saisie dans un bilan. *(Périmètre des événements « mesure » : à confirmer avec les prises hors bilan.)*
3. The événement SHALL NOT être modifiable ni supprimable depuis le fil.
4. WHEN le kiné clique sur un événement THEN le système SHALL **ouvrir l'élément source** : le bilan pour un événement de bilan, le panneau des courbes positionné sur le champ pour un événement de mesure.

### Requirement 4 — Saisie d'une note

**User story:** En tant que kiné, je veux écrire une note et y joindre une photo, comme un message.

#### Acceptance Criteria

1. The fil SHALL contenir, en bas, un **champ de saisie** de texte multiligne et un bouton d'envoi.
2. WHEN le kiné envoie une note THEN la note SHALL être ajoutée au fil avec la date et l'heure de l'envoi.
3. The note SHALL pouvoir contenir **une photo** en plus du texte, ou être **une photo seule** sans texte.
4. WHEN le kiné veut envoyer **plusieurs photos** THEN le système SHALL les envoyer comme **plusieurs messages** distincts. *(Hypothèse : une note porte au plus une photo.)*
5. The note SHALL contenir du texte **ou** une photo : au moins l'un des deux est requis pour l'envoi.
6. The kiné SHALL pouvoir **modifier** et **supprimer** une note envoyée.
7. The champ de saisie SHALL être précédé d'un bouton **+** qui ouvre un **menu contextuel** avec deux entrées : **Photo** et **Prise de mesure**.
8. L'entrée **Photo** SHALL ajouter une photo à la note en cours de saisie (R5).
9. L'entrée **Prise de mesure** SHALL être présente dans le menu, mais son action n'est **pas implémentée** dans cette passe : elle est réservée aux prises de valeur hors bilan (point ouvert levé, voir ci-dessous).

### Requirement 5 — Photos

**User story:** En tant que kiné, je veux joindre des photos au suivi sans les exposer.

#### Acceptance Criteria

1. The photo d'une note SHALL être **chiffrée** selon les mêmes règles que les médias des bilans (`.kiro/specs/bilan/design.md` §10.16 et `.kiro/steering/security.md`).
2. The photo SHALL être compressée avant stockage, comme les photos de bilan (4 max à 1600 px / 85 %, `.kiro/specs/bilan/tasks.md` tâche 7.4). *(Hypothèse : mêmes paramètres.)*

### Requirement 6 — Panneau des courbes

**User story:** En tant que kiné, je veux voir l'évolution d'un champ suivi sans quitter le fil.

#### Acceptance Criteria

1. The panneau des courbes SHALL s'ouvrir par le **clic sur un événement de mesure** du fil, positionné sur le champ concerné.
2. The panneau SHALL pouvoir être fermé sans perdre la position du fil.
3. Dans cette passe, le panneau SHALL être **structuré** (zone, ouverture, fermeture) ; le contenu des courbes est livré après l'historique (`bilan` R9).

### Requirement 7 — Lien avec l'onglet Mémo

1. The carte Suivi de l'onglet Mémo (`memo-suivi` R7) SHALL afficher les **notes** du dernier jour contenant une note, et un clic SHALL ouvrir l'onglet Suivi.

## Hors scope de cette passe

- Courbes et tableaux d'historique des champs suivis (`bilan` R9).
- Vidéo dans les messages (le bilan la reporte, tâche 7.4b).

## Points ouverts

Aucun pour l'instant.

## Décisions prises

- Une note envoyée peut être modifiée et supprimée (R4.6).
- La carte Suivi du Mémo n'affiche que les notes et photos du dernier jour contenant une note, sans les événements (`memo-suivi` R7.1).
- Le bouton **+** du champ de saisie ouvre un menu **Photo** / **Prise de mesure** (R4.7 à R4.9). L'entrée « Prise de mesure » est visible mais non implémentée ; sa logique relève des prises de valeur hors bilan (R9.6 de `bilan`), à spécifier plus tard.
