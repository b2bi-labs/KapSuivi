# Tâches « suivi » — Onglet Suivi du traitement

## État d'avancement (6 décembre 2026)

**S1 à S10 faits.** Écarts par rapport au texte ci-dessous :

- **Numéro de schéma** : « v7 » est périmé ; `suivi_notes` est créée par la **migration v9** commune avec le mémo (voir `memo-suivi/tasks.md`).
- **`photoExt` supprimée** : le fichier est toujours `media/suivi/<photoId>.enc`, l'extension d'origine n'a aucun usage. La contrainte `CHECK (texte ou photo)` est écrite en `check()` de colonne (Drift ignore `customConstraints` pour les tables Dart).
- **Ordre du fil** : `NoteFil.ordre` (clé locale) départage des notes envoyées dans la même seconde (la base garde les dates à la seconde).
- **Plusieurs photos** : la barre garde jusqu'à 10 photos en attente ; le texte accompagne la première, les autres partent comme messages distincts (R4.4).
- **Sauvegarde `.ksbak`** : `Recensement` recense `suivi/<photoId>.enc` (colonne `suivi_notes.photo_id`, type `idMediaSuivi`), exclut les notes orphelines et les élague de l'instantané. Les compteurs ne changent pas.
- **Suppressions** : supprimer un traitement ou un patient supprime aussi les fichiers photos de ses notes (ids relevés avant la cascade SQL).
- **Mise en page** (révisée) : le panneau des courbes est **à gauche**. Paysage ≥ 720 px : panneau à gauche, fil à droite (60 % de la largeur, 480 px minimum) ; sinon tiroir qui coulisse depuis la gauche (voile, croix, glissement vers la gauche), ouvert par le bouton « Courbes » ou un événement de mesure. Le panneau n'est qu'une structure (`bilan` R9).
- **Dates** (révisé) : plus de date dans les bulles (l'heure seulement) ; un séparateur par jour dans le fil, « Aujourd'hui / Hier / Il y a X jours » suivi de la date `JJ/MM/AAAA` entre parenthèses (`libelleJour`).
- **Menu des notes** (révisé) : appui long ou clic droit sur la bulle (Modifier, Copier le texte, Supprimer), plus de bouton « ⋮ ».
- Tests : `fil_suivi_test`, `suivi_repository_test`, `onglet_suivi_widget_test`.

> Références : `requirements.md` (R) et `design.md` (§).
> Tests : chaque tâche livre ses tests dans l'esprit des tests existants (design §7).
> Chaque étape se termine par `flutter analyze` sans erreur, et la fonctionnalité est vérifiée à l'écran.
> Ordre : la migration mémo (`memo-suivi` M1) doit être livrée avant S1.

| # | Tâche | Dépend de | Requirements | Design |
|---|---|---|---|---|
| **S1** | Migration v7 : table `suivi_notes` (sync-ready, suppression physique en dette D13) | `memo-suivi` M1 | R4.5, R4.6 | §2.1, §2.4 |
| **S2** | Modèle de fil : `Evenement`, `NoteFil`, fusion et tri (fonctions pures) | — | R2.1, R3 | §3.2 |
| **S3** | `SuiviRepository` : CRUD des notes, événements calculés, flux du fil | S1, S2 | R2, R3, R4.2, R4.6 | §3.1, §2.2 |
| **S4** | Photos chiffrées : stockage, lecture, suppression avec la note | S3 | R4.3, R4.4, R5 | §2.3 |
| **S5** | Mise en page responsive (paysage côte à côte, portrait en tiroir) | — | R1.1 à R1.3 | §4.1 |
| **S6** | Fil : bulles envoyé / reçu, dates, tri | S3, S5 | R2.2 à R2.4 | §4.3 |
| **S7** | Barre de saisie : envoi, modification, suppression, bouton + (Photo, Prise de mesure) | S3, S4, S6 | R4.1 à R4.9 | §4.3 |
| **S8** | Clic sur un événement : bilan ou panneau des courbes positionné | S6, S9 | R3.4, R6.1, R6.2 | §3.3 |
| **S9** | Panneau des courbes, structure seule (zone, ouverture, fermeture) | S5 | R6.1 à R6.3 | §4.2 |
| **S10** | Carte Suivi du Mémo (`memo-suivi` R7) | S3, `memo-suivi` M6 | R7 de `memo-suivi` | §5 |

## Détail

### S1 — Migration v7

- `schemaVersion` 6 → 7 dans `lib/core/database/app_database.dart`.
- Table Drift `SuiviNotes` : uuid unique, FK `traitementUuid` (cascade), `dateNote`, `texte`
  nullable, `photoId` nullable, `photoExt` nullable, `dateCreation`, `dateMiseAJour`.
- `CHECK (texte IS NOT NULL OR photoId IS NOT NULL)` (R4.5).
- Bloc `if (from < 7)` : `createTable`, index `(traitementUuid, dateNote)`.
- Régénérer `app_database.g.dart`.
- Vérifier la migration depuis une base v6.

### S2 — Modèle de fil

- `Evenement` (bilan créé, mesure suivie), `NoteFil`, et `ItemFil` qui les réunit.
- Fusion et tri : date croissante, à date égale l'événement passe avant la note (§3.2).
- Pas de dépendance Flutter : fonctions pures, testables seules.

### S3 — SuiviRepository

- `watchFil(traitementUuid)` : combine `suivi_notes` (stream) et les événements calculés.
- Événements : `bilans` (un par bilan) et `bilan_valeurs` dont la lignée a `suivi = 1` (§2.2).
- `envoyerNote`, `modifierNote`, `supprimerNote`. Modifier met à jour `dateMiseAJour`, pas `dateNote`.
- `supprimerNote` : `DELETE` de la ligne (dette D13 : à remplacer par un tombstone avant la Phase 3).
- `watchDernierJourAvecNote` pour la carte du Mémo (S10).

### S4 — Photos

- `MediaService.saveEncrypted(octets, 'suivi/<photoId>')`, `choisirImage(maxCote 1600, qualite 85)`.
- Suppression locale du fichier `.enc` à la suppression de la note ou au retrait de la photo (`supprimerMediaRelatif`).
- Fichiers temporaires supprimés, y compris en cas d'erreur (`bilan` §10.16).

### S5 — Mise en page

- Paysage : `Row` fil (flex 2) + panneau (flex 3).
- Portrait : tiroir qui coulisse (`AnimatedSlide`), fermeture par geste, croix ou clic extérieur.
- Vérifier sur téléphone et tablette, les deux orientations.

### S6 — Fil

- `BulleNote` (aligné à droite, envoyé), `BulleEvenement` (aligné à gauche, reçu).
- Date affichée pour chaque message (R2.4).
- Défilement automatique vers le bas à l'arrivée d'un message.

### S7 — Barre de saisie

- Bouton **+** à gauche, menu : **Photo** et **Prise de mesure** (action absente, R4.9).
- Envoi désactivé sans texte ni photo (R4.5).
- Modifier et supprimer une note envoyée (R4.6), depuis la bulle.

### S8 — Clic sur un événement

- Bilan : navigation vers le détail du bilan.
- Mesure : ouvre le panneau des courbes sur `ligneeUuid`. La position du fil est conservée à la fermeture (R6.2).

### S9 — Panneau des courbes (structure)

- Zone, titre, bouton de fermeture, message « courbes disponibles après l'historique des indicateurs ».
- Le contenu (tableau, courbe) est livré avec `bilan` R9, après cette passe.

### S10 — Carte Suivi du Mémo

- Dépend de `memo-suivi` M6 (structure des cartes).
- Notes et photos du dernier jour ayant une note, sans événements (`memo-suivi` R7.1).
- Clic : bascule sur l'onglet Suivi (index 2).

## Ordre de livraison proposé

1. S1, S2, S5 en parallèle (sans dépendance entre eux).
2. S3, S9.
3. S4, S6.
4. S7, S8.
5. S10, après `memo-suivi` M6.

## Points ouverts

Aucun.
