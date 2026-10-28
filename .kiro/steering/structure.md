# Architecture & modèle de données

## Arborescence `lib/`

```
lib/
├── main.dart                          # Initialisation DB + ProviderScope
├── core/
│   ├── constants/app_constants.dart   # Constantes globales (PIN, sécurité, stockage)
│   ├── database/
│   │   ├── app_database.dart          # AppDatabase (Drift) + provider + extensions métier
│   │   └── app_database.g.dart        # Généré par build_runner (ne pas éditer)
│   ├── router/app_router.dart         # GoRouter + guards auth
│   ├── security/
│   │   ├── encryption_service.dart    # AES-256-GCM + PBKDF2
│   │   └── auth_service.dart          # PIN + biométrie + session + verrouillage différé
│   ├── theme/
│   │   ├── app_colors.dart            # Palette de couleurs
│   │   └── app_theme.dart             # ThemeData light + dark (Material 3)
│   ├── utils/
│   │   ├── ins_validator.dart         # Validation NIR (clé 97, Corse 2A/2B)
│   │   └── media_service.dart         # Médias chiffrés (.enc) : avatars, futurs bilans
│   └── widgets/
│       └── section_tab_bar.dart       # Barre d'onglets interne (icône + label, pastille secondary)
├── features/
│   ├── auth/presentation/
│   │   ├── providers/auth_provider.dart
│   │   ├── screens/{pin_setup_screen,lock_screen}.dart
│   │   └── widgets/pin_pad.dart
│   ├── patients/
│   │   ├── data/{models/patient.dart, repositories/patient_repository.dart}
│   │   └── presentation/screens/{patients_screen,patient_detail_screen}.dart
│   ├── traitements/
│   │   ├── data/{models/traitement.dart, repositories/{traitement_repository,tag_repository}.dart}
│   │   └── presentation/screens/traitement_detail_screen.dart
│   ├── settings/
│   │   ├── data/{models/praticien.dart, repositories/praticien_repository.dart}
│   │   └── presentation/
│   │       ├── screens/{settings_screen, tags_settings_screen, praticien_settings_screen}.dart
│   │       └── widgets/signature_pad_dialog.dart
│   └── shell/presentation/app_shell.dart   # NavigationRail / BottomNav responsive
└── l10n/{app_fr.arb, app_en.arb}
```

## Conventions

- **Feature-first** : chaque domaine sous `features/<feature>/` avec `data/` (models + repositories) et `presentation/` (screens + widgets + providers).
- **Repositories** exposent des **StreamProviders** Riverpod pour un UI réactif (Drift `.watch()`).
- **Widgets partagés** transverses dans `core/widgets/` (ex. `SectionTabBar`).
- **Getters métier** (`nomComplet`, `initiales`, `estActif`) en extensions dans `app_database.dart`, jamais dans le `.g.dart`.
- Le **détail traitement** est hors ShellRoute (plein écran, rail principal masqué) et rappelle le nom du patient.

## Convention « sync-ready » (obligatoire pour toute nouvelle table)

Toute table créée dans la base DOIT être **sync-ready** dès sa création, même si
la synchronisation (Phase 3) n'est pas encore implémentée. En résumé :

- **`uuid TEXT NOT NULL UNIQUE`** (UUID v4) sur chaque table ; l'`id`
  auto-incrémenté reste local et ne sert **jamais** d'identité métier.
- **Toute FK entre tables se fait par `uuid`** (colonne `<entité>Uuid` → `uuid`
  cible), **jamais** par `id`. Pas d'exception « liaison locale » dans le
  périmètre métier. L'`id` reste la PK technique interne (perf `rowid`).
- **`dateCreation` + `dateMiseAJour`** (mise à jour à chaque save).
- Ne rien figer qui empêche l'ajout futur des métadonnées CRDT (HLC par champ,
  device_id, tombstones) — **ces métadonnées ne s'implémentent PAS maintenant**.

Détail complet, justification et checklist : **`.kiro/steering/sync-ready.md`**
(dérivé de `.kiro/specs/synchronisation/requirements.md`). Les tables
`patients`, `traitements` et `traitement_tags` ci-dessous portent déjà `uuid` +
`dateCreation`/`dateMiseAJour`.

⚠️ **Dette technique à reprendre avant la Phase 3** : les liens existants sont
encore exprimés par `id` et devront passer en `uuid` (`traitements.patientId` →
`patientUuid` ; `traitement_tag_liens` `traitementId`/`tagId` → `traitementUuid`/
`tagUuid`). Hors scope tant que la synchro n'est pas lancée, mais obligatoire
avant toute sync réelle. Les **nouvelles** tables (Bilan et au-delà) appliquent
la règle « FK par `uuid` » dès leur création.

## Modèle — Patient (table `patients`)

Champs organisés en 3 blocs métier (Administratif / Données de santé / Mode de vie).

| Champ | Type | Obligatoire | Bloc | Notes |
|---|---|---|---|---|
| id | int | auto | — | PK AUTOINCREMENT |
| uuid | String | oui | — | UUID v4, UNIQUE |
| nom | String | oui | Administratif | Stocké en MAJUSCULES |
| prenom | String | oui | Administratif | Stocké en Title Case |
| dateNaissance | DateTime | oui | Administratif | — |
| numeroSecu | String? | non | Administratif | NIR 15 car., clé validée, Corse 2A/2B |
| email | String? | non | Administratif | Format validé |
| sexe | String? | non | Administratif | 'M', 'F', 'ND' ou null ; pré-rempli par le NIR si null |
| medecinTraitant | String? | non | Santé | — |
| antecedents | String? | non | Santé | Antécédents du patient (texte long) |
| antecedentsFamiliaux | String? | non | Santé | Texte long |
| traitementsEnCours | String? | non | Santé | Texte long |
| activiteProfession | String? | non | Mode de vie | Texte long |
| loisirs | String? | non | Mode de vie | Texte long |
| habitudesConsommation | String? | non | Mode de vie | Texte long |
| avatarPath | String? | non | — | Chemin média chiffré |
| dateCreation | DateTime | oui | — | Auto |
| dateMiseAJour | DateTime | oui | — | Mis à jour à chaque save |
| archive | bool | oui | — | Défaut false |

**Création** : seul le bloc Administratif est demandé (obligatoires : nom, prénom, dateNaissance).
**Édition** : par bloc, via un crayon dans l'en-tête de chaque bloc (formulaire modal via `showAppFormModal`).
**Affichage** : les 3 blocs en flex-wrap (plusieurs colonnes si large, une colonne si étroit).

## Modèle — Traitement (table `traitements`)

| Champ | Type | Notes |
|---|---|---|
| id, uuid | int / String | — |
| patientId | int | FK → patients, ON DELETE CASCADE — ⚠️ à migrer en `patientUuid` (FK par `uuid`) avant Phase 3 |
| titre | String | obligatoire |
| dateDebut | DateTime | auto à la création |
| dateFin | DateTime? | null = actif ; renseignée = clôturé |
| notesLibres | String? | — |
| dateCreation, dateMiseAJour | DateTime | — |

## Modèle — Tag (table `traitement_tags`)

| Champ | Type | Notes |
|---|---|---|
| id, uuid | int / String | — |
| nom | String | — |
| couleur | int | ARGB (ex. 0xFF005F73) |

Liaison N-N via `traitement_tag_liens` (traitementId + tagId, ON DELETE CASCADE).
⚠️ Liens encore exprimés par `id` : à migrer en `traitementUuid` + `tagUuid` (FK
par `uuid`) avant la Phase 3 (cf. sync-ready).

## Modèle — Praticien (table `praticiens`, singleton)

Table **singleton** : une seule ligne (id fixé à 1, `insertOnConflictUpdate`). Usage solo. Données destinées à l'en-tête des PDF (Phases 2a bilan + 4 prescription).

| Champ | Type | Obligatoire | Notes |
|---|---|---|---|
| id | int | — | Toujours 1 (ligne unique) |
| nomPrenom | String | oui | « NOM Prénom » (un seul champ) |
| profession | String | oui | — |
| adresse | String? | non | Multiligne |
| telephone | String? | non | — |
| messagerieSecurisee | String? | non | MSSanté ; format email validé |
| courriel | String? | non | Format email validé |
| numeroAdeli | String? | non | — |
| numeroRpps | String? | non | — |
| signaturePath | String? | non | Chemin média chiffré (`signatures/praticien.enc`) |
| dateMiseAJour | DateTime | oui | — |

Accès via `PraticienRepository` (`watch()` stream, `save()` upsert) et `praticienProvider`.
