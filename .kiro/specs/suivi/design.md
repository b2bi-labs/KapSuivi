# Design « suivi » — Onglet Suivi du traitement

> Référence : `requirements.md` de cette spec. Chemins de code relatifs à `kapsuivi/`.
> Conventions : `.kiro/steering/sync-ready.md`. Modèle des valeurs : `.kiro/specs/bilan/design.md` §5 à §8.
> Contenu de l'onglet Mémo et carte Suivi : `.kiro/specs/memo-suivi/`.

## 1. Vue d'ensemble

L'onglet Suivi (index 2 de `SectionTabBar`, `traitement_detail_screen.dart`, aujourd'hui
placeholder) combine deux zones :

| Zone | Contenu | Source |
|---|---|---|
| **Fil** | Notes envoyées (table dédiée) et événements reçus (calculés) | `suivi_notes` + bilans + valeurs |
| **Panneau des courbes** | Courbes des champs suivis | Structure seule dans cette passe ; contenu après `bilan` R9 |

Le fil est **calculé à la lecture** pour les événements (décision validée) : aucune table ne
stocke d'événement. Seules les notes sont persistées.

## 2. Modèle de données

### 2.1 Table `suivi_notes` (nouvelle)

```
suivi_notes
  uuid              TEXT NOT NULL UNIQUE           (UUID v4)
  traitementUuid    TEXT NOT NULL  FK → traitements.uuid  ON DELETE CASCADE
  dateNote          DATETIME NOT NULL              (date d'envoi, affichée dans le fil)
  texte             TEXT NULL                      (texte libre, multiligne)
  photoId           TEXT NULL                      (uuid du média chiffré, §2.3)
  photoExt          TEXT NULL                      ('jpg')
  dateCreation      DATETIME NOT NULL
  dateMiseAJour     DATETIME NOT NULL
  CHECK (texte IS NOT NULL OR photoId IS NOT NULL)  (R4.5)
```

- **Une photo au plus par note** (R4.4). Plusieurs photos = plusieurs notes.
- `dateNote` est distincte de `dateCreation` : la modification d'un texte (R4.6) ne change pas
  la place du message dans le fil. Hypothèse, à confirmer à l'implémentation.
- Modifier met à jour `texte` (ou `photoId`) et `dateMiseAJour`.
- **Suppression physique** (`DELETE`), en attendant les tombstones. Aucune table du projet n'en a
  encore : la suppression de notes suit la pratique actuelle des bilans. C'est la dette S-SYNC
  (`.kiro/steering/sync-ready.md`, D13), à solder avant la Phase 3.

### 2.2 Événements (calculés, aucune table)

Le fil lit deux sources et les convertit en `Evenement` (classe Dart, pas une table).

| Événement | Source SQL | Date | Clic |
|---|---|---|---|
| **Bilan créé** | `bilans` (un par bilan du traitement) | `bilans.dateCreation` | ouvre le bilan (`/patients/:id/traitements/:tid/bilans/:bilanUuid`) |
| **Mesure suivie** | `bilan_valeurs` JOIN `traitement_champs_bilan` (`suivi = 1`) | `bilan_valeurs.dateCreation` | ouvre le panneau des courbes, positionné sur la `ligneeUuid` |

Règles :
- Un événement « Mesure suivie » est créé **une fois** par ligne `bilan_valeurs`, à sa première
  saisie. Modifier une valeur existante ne crée pas de nouvel événement (même ligne).
- Un événement est identifié par `source:uuid` (exemple : `bilan:<uuid>`, `valeur:<uuid>`), pour
  que le fil reste stable à chaque lecture.
- Supprimer un bilan supprime ses événements, puisqu'ils sont calculés (R3.1 cohérent avec
  `bilan` 10.14).
- **Prises hors bilan** (`sessions_suivi`, `suivi_valeurs`) : leurs événements seront ajoutés au
  même calcul, quand la saisie hors bilan sera spécifiée. Hors périmètre de cette passe (le
  bouton **Prise de mesure** reste sans action).

### 2.3 Photos chiffrées

Même mécanisme que les médias de bilan (`bilan` design §10.16) :
- `MediaService.saveEncrypted(octets, 'suivi/<photoId>')` → `media/suivi/<photoId>.enc`.
- Capture et compression : `MediaService.choisirImage(source, maxCote: 1600, qualite: 85)`.
- Le média n'est jamais modifié. Quand la note est supprimée ou que sa photo est retirée, le
  fichier `.enc` est supprimé localement (réutilisation de `supprimerMediaRelatif`).
- Chemins relatifs. Déchiffrement en mémoire (`MemoryImage`) pour l'affichage.
- Fichiers temporaires de capture supprimés après chiffrement, même en erreur.

### 2.4 Migration

- `schemaVersion` : 6 (migration mémo, `memo-suivi` §2.5) → **7**.
- Bloc `if (from < 7)` : création de `suivi_notes` et de son index `(traitementUuid, dateNote)`.
- Ordre : la migration v6 (mémo) doit être livrée avant cette migration.
- Aucune modification des tables existantes `sessions_suivi` et `suivi_valeurs`.

## 3. Architecture de code

```
lib/features/traitements/   (ou features/suivi/ si l'on préfère séparer)
  domain/evenement_suivi.dart              classe Evenement (sealed : EvenementBilan, EvenementMesure)
  domain/fil_suivi.dart                    fusion notes + événements, tri (§3.2)
  data/models/suivi_note.dart              table Drift SuiviNotes (§2.1)
  data/repositories/suivi_repository.dart  notes CRUD, événements calculés, photo
  presentation/suivi/
    onglet_suivi.dart                      mise en page responsive (§4)
    fil_suivi.dart                         liste des messages, saisie en bas
    bulle_note.dart                        message envoyé (droite)
    bulle_evenement.dart                   message reçu (gauche), clic
    barre_saisie.dart                      champ, bouton +, envoi (§4.3)
    panneau_courbes.dart                   zone courbes, structure (§4.2)
```

### 3.1 `SuiviRepository`

- `Stream<List<ItemFil>> watchFil(traitementUuid)` : notes + événements, triés (§3.2).
- `Future<void> envoyerNote(traitementUuid, {texte, photoOctets?})` : crée la note, chiffre la photo.
- `Future<void> modifierNote(uuid, {texte, photoOctets?, retirerPhoto})`.
- `Future<void> supprimerNote(uuid)` : `DELETE` de la ligne, puis suppression locale du média.
- `Stream<DateTime?> watchDernierJourAvecNote(traitementUuid)` : alimente la carte Suivi du
  Mémo (`memo-suivi` R7.1, sans événements).

### 3.2 Fusion et tri

`ItemFil` = `NoteFil` ou `Evenement`, avec une date de tri. Tri : date croissante, puis type
(événement avant note à date égale, pour qu'une note envoyée juste après un bilan reste en dessous).
Le tri est fait en Dart, les volumes d'un traitement sont faibles.

### 3.3 Clic sur un événement (R3.4)

- Événement bilan : navigation vers `/patients/:id/traitements/:tid/bilans/:bilanUuid`.
- Événement mesure : ouvre le panneau des courbes positionné sur `ligneeUuid`. En portrait,
  le panneau coulisse ; en paysage, il est affiché à côté du fil. Le positionnement est
  mémorisé dans l'état de l'onglet, pour être conservé quand on ferme le panneau (R6.2).

## 4. Mise en page

### 4.1 Responsive

- **Paysage** : `Row` avec le fil (flex 2) et le panneau des courbes (flex 3, visible).
- **Portrait** : fil en plein, panneau des courbes en `Stack` ou tiroir latéral qui coulisse
  depuis la droite (`AnimatedSlide`). Fermeture par geste, croix, ou clic à l'extérieur.
- Seuil paysage/portrait : `MediaQuery.orientationOf(context)`.

### 4.2 Panneau des courbes (structure)

- Zone vide avec titre et bouton de fermeture, plus un message « Courbes disponibles après
  l'historique des indicateurs ». Le contenu vient après `bilan` R9.
- Ouverture par un événement mesure, ou par un bouton dans l'AppBar de l'onglet.

### 4.3 Barre de saisie

- Bas du fil : bouton **+** à gauche, champ multiligne, bouton d'envoi.
- **+** ouvre un menu contextuel (`PopupMenuButton` ou menu ancré) :
  - **Photo** : `choisirImage`, puis ajoute la photo à la saisie en cours (R4.8).
  - **Prise de mesure** : visible, sans action (R4.9).
- Envoi désactivé tant qu'il n'y a ni texte ni photo (R4.5).

## 5. Carte Suivi du Mémo (rappel)

`SuiviRepository.watchDernierJourAvecNote` + la liste des notes de ce jour, sans événements
(`memo-suivi` R7.1). Clic : bascule sur l'index 2 de `SectionTabBar`. La carte est masquée
s'il n'existe aucune note (R3.3 de `memo-suivi`).

## 6. Sécurité (esprit HDS)

- Texte des notes et photos : base SQLCipher pour le texte, fichiers `.enc` pour les photos.
- Aucune note ni nom de média dans les logs.
- Photos déchiffrées seulement en mémoire.

## 7. Tests

Dans l'esprit des tests existants (validé) :
- **Unitaires** : fusion et tri du fil (égalité de dates, type), règle « une mesure = une ligne
  `bilan_valeurs` », `dernierJourAvecNote`.
- **Repository** : CRUD des notes sur base de test ; suppression = `DELETE`, média local supprimé.
- **Widget** : bulles envoyé / reçu, menu du +, envoi désactivé sans contenu, mise en page
  paysage et portrait, clic sur un événement.

## 8. Points à confirmer

1. **Suppressions physiques** : les notes suivent la dette D13 (`sync-ready.md`). Les bilans et leurs
   valeurs suivent les dettes D1 à D4. Cette spec ne les modifie pas.
2. **`dateNote` distincte de `dateCreation`** : validé.
