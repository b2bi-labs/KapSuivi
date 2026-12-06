# Architecture & modèle de données

## Arborescence `lib/`

```
lib/
├── main.dart                          # Initialisation DB + ProviderScope
├── core/
│   ├── common/
│   │   └── formula/                   # Moteur de formules de score (common, testable seul)
│   │       ├── formula.dart           # Barrel d'export public
│   │       ├── formula_engine.dart    # Façade : compile / check / evaluate
│   │       ├── formula_error.dart     # FormulaError / FormulaErrorKind
│   │       ├── lexer.dart, token.dart, ast.dart, parser.dart, evaluator.dart
│   ├── constants/app_constants.dart   # Constantes globales (PIN, sécurité, stockage)
│   ├── database/
│   │   ├── app_database.dart          # AppDatabase (Drift) + provider + extensions métier + vue suivi
│   │   └── app_database.g.dart        # Généré par build_runner (ne pas éditer)
│   ├── router/app_router.dart         # GoRouter + guards auth
│   ├── security/
│   │   ├── encryption_service.dart    # Clé maître en mémoire, enveloppe, vérificateur à chaud, changement de PIN
│   │   ├── enveloppe_cle.dart         # Enveloppe de la clé maître (format, plancher d'itérations, somme de contrôle)
│   │   ├── derivation_pin.dart        # PBKDF2 : natif Android (canal), Dart pur en isolate ailleurs
│   │   ├── format_enc.dart            # Format des médias chiffrés .enc (v2 ChaCha20-Poly1305 seulement)
│   │   ├── gestionnaire_cles.dart     # Point d'accès unique aux clés (clé maître, disponible après le PIN)
│   │   └── auth_service.dart          # PIN + biométrie + session + verrouillage différé
│   ├── theme/
│   │   ├── app_colors.dart            # Palette de couleurs
│   │   ├── app_theme.dart             # ThemeData light + dark (Material 3)
│   │   └── theme_mode_provider.dart   # Thème choisi (clair / sombre / système), persisté en secure storage
│   ├── orthographe/
│   │   ├── service_orthographe.dart   # Moteur local (Hunspell, isolate) : dictionnaire recopié, vérification d'un texte
│   │   ├── champ_orthographe.dart     # ControleurOrthographe (soulignement), ChampOrthographe + menuContextuelOrthographe (corrections)
│   │   └── orthographe_provider.dart  # Réglage « correction orthographique » (secure storage, activé par défaut)
│   ├── utils/
│   │   ├── ins_validator.dart         # Validation NIR (clé 97, Corse 2A/2B)
│   │   ├── text_utils.dart            # Casse des noms + normalisation de recherche (casse/accents)
│   │   ├── media_service.dart         # Médias chiffrés (.enc) + copie NON chiffrée (fonds body chart)
│   │   └── reinitialisation_donnees.dart # Suppression de toutes les données (écran « Données illisibles », Windows)
│   └── widgets/
│       ├── app_card.dart              # Carte cliquable (hover arrondi + curseur main)
│       ├── app_form_modal.dart        # Point d'entrée unique des modaux (à utiliser au maximum, jamais showDialog direct)
│       ├── app_search_field.dart      # Barre de recherche des listes + AucunResultat
│       ├── app_snackbar.dart          # showAppSnackBar : messages succès / erreur / info
│       ├── mode_immersif_android.dart # Plein écran immersif Android (immersiveSticky), réappliqué à la reprise
│       ├── pin_keyboard_listener.dart # Saisie du PIN au clavier physique (lock + setup)
│       └── section_tab_bar.dart       # Barre d'onglets interne (icône + label, pastille secondary)
├── features/
│   ├── auth/presentation/
│   │   ├── providers/auth_provider.dart
│   │   ├── screens/{pin_setup_screen,lock_screen}.dart
│   │   └── widgets/pin_pad.dart
│   ├── bilan/                         # Phase 2a (en cours)
│   │   ├── data/
│   │   │   ├── models/               # Tables Drift sync-ready du Bilan (voir § Modèle — Bilan)
│   │   │   │   ├── template.dart, score.dart, fond_body_chart.dart
│   │   │   │   ├── bilan.dart        # TraitementChampsBilan, Bilans, BilanValeurs
│   │   │   │   ├── session_suivi.dart# SessionsSuivi, SuiviValeurs
│   │   │   │   ├── bilan_tag.dart    # BilanTags, BilanTagLiens
│   │   │   │   ├── score_definition.dart  # Modèle métier JSON d'un score (Dart pur, v2)
│   │   │   │   ├── template_definition.dart # Structure d'un modèle de bilan (Dart pur, arbre JSON v1)
│   │   │   │   ├── agencement_bilan.dart  # Agencement figé d'un bilan réalisé (Dart pur, JSON v1)
│   │   │   │   ├── definition_champ.dart, instanciation.dart # Lignée de champ + instanciation d'un modèle (Dart pur)
│   │   │   │   ├── valeur_champ.dart      # Valeurs saisies par famille de stockage (Dart pur)
│   │   │   │   └── statut_bilan.dart      # Statut manuel d'un bilan (Dart pur)
│   │   │   └── repositories/{fond_body_chart_repository, score_repository, template_repository, bilan_repository, valeur_bilan_repository}.dart
│   │   └── presentation/
│   │       ├── screens/
│   │       │   ├── base_bilan_screen.dart     # 3 onglets (Modèles / Scores / Body Charts)
│   │       │   ├── score_detail_screen.dart   # Éditeur WYSIWYG d'un score (hors shell)
│   │       │   ├── template_detail_screen.dart # Éditeur d'un modèle de bilan (hors shell)
│   │       │   └── bilan_detail_screen.dart   # Réalisation d'un bilan (hors shell, enregistrement automatique)
│   │       └── widgets/
│   │           ├── body_charts_library_view.dart, scores_library_view.dart, templates_library_view.dart
│   │           ├── nom_form.dart              # Saisie d'un nom (création / renommage)
│   │           ├── choix_compact.dart         # Choix compact (bouton segmenté) — scores + modèles
│   │           ├── rappel_sauvegarde.dart     # BoutonSauvegarde (pulse après 10 min) + durée écoulée
│   │           ├── modele/                    # Éditeur de modèle de bilan
│   │           │   ├── palette_modele.dart    # Palette d'insertion (ElementPalette)
│   │           │   ├── element_card.dart      # Carte d'élément (récursive pour les blocs)
│   │           │   ├── champ_apercu.dart      # Rendu d'un champ / texte (aperçu, base de la saisie #7)
│   │           │   ├── champ_form.dart        # Formulaire de champ (choix : type convertible)
│   │           │   ├── texte_form.dart, bloc_form.dart
│   │           │   ├── glisser_deposer.dart   # Sources / zones de dépôt, indicateur d'insertion
│   │           │   └── element_form_commun.dart # Résultat, attributs, indicateurs d'attributs, boutons, ligne à interrupteur
│   │           ├── disposition/               # Mise en page partagée éditeur + réalisation
│   │           │   └── disposition_{bloc,tableau,colonnes}.dart
│   │           ├── saisie/                    # Réalisation d'un bilan
│   │           │   ├── controleur_bilan.dart  # État + file d'écriture (enregistrement au fil de l'eau)
│   │           │   └── indicateur_enregistrement.dart
│   │           ├── sections/                  # Partagé éditeur de modèle + réalisation
│   │           │   ├── section_navigator.dart # Navigateur de sections (onglets / rail) + mode Réorganiser, Ajouter / Importer
│   │           │   ├── section_pager.dart     # Boutons section précédente / suivante
│   │           │   └── assistant_import_sections.dart # Import de sections d'un autre modèle (modal : modèle → sections + aperçu)
│   │           └── score/                     # Éditeur de score
│   │               ├── question_card.dart     # Bloc réordonnable (poignée, id, actions)
│   │               ├── question_field.dart    # Rendu d'un élément (aperçu + saisie)
│   │               ├── sous_champ_form.dart   # Formulaire question / texte / résultat
│   │               ├── interpretation_section.dart, plage_form.dart, regle_form.dart
│   │               ├── formule_input.dart     # Saisie de formule vérifiée en direct
│   │               ├── couleur_picker.dart    # Palette partagée (AppColors.palette)
│   │               └── score_tester.dart      # Contenu du modal « Tester »
│   ├── documents/                     # Module Documents (spec `.kiro/specs/documents/`)
│   │   ├── data/
│   │   │   ├── models/{type_document, filtre_documents, requete_document}.dart  # filtre = Dart pur (JSON v1), table `requetes_documents`
│   │   │   └── repositories/{documents_repository, requete_document_repository}.dart
│   │   └── presentation/
│   │       ├── providers/filtre_documents_provider.dart  # filtre courant en mémoire + `documentsProvider`
│   │       ├── screens/documents_screen.dart
│   │       └── widgets/{carte_document, panneau_filtres, puces_filtre, puce_choix_filtre, menu_favoris, actions_requetes, requete_nom_form}.dart
│   ├── patients/
│   │   ├── data/{models/patient.dart, repositories/patient_repository.dart}
│   │   └── presentation/screens/{patients_screen,patient_detail_screen}.dart
│   ├── traitements/
│   │   ├── data/{models/traitement.dart, repositories/{traitement_repository,tag_repository}.dart}
│   │   └── presentation/{screens/traitement_detail_screen.dart, widgets/bilans_tab.dart}
│   ├── sauvegarde/                    # Sauvegarde / restauration `.ksbak`
│   │   ├── data/{pass_sauvegarde,pass_repository,recensement,export_service,restauration_service,base_en_clair,marqueur,fiche_pass_pdf}.dart
│   │   │   └── format/{flux_chiffre,format_ksbak,metadonnees_ksbak}.dart, models/pass_sauvegarde_table.dart (tables `pass_sauvegarde` et `instance`, singletons)
│   │   └── presentation/{operation_sauvegarde,flux_sauvegarde,formulaires_pass,pin_revalidation,confirmation_restauration,resultat_restauration_tile,notificateur_progression}.dart
│   ├── settings/
│   │   ├── data/{models/praticien.dart, repositories/praticien_repository.dart}
│   │   └── presentation/
│   │       ├── screens/{settings_screen, tags_settings_screen, praticien_settings_screen}.dart
│   │       └── widgets/signature_pad_form.dart
│   └── shell/presentation/app_shell.dart   # NavigationRail / BottomNav responsive
└── l10n/{app_fr.arb, app_en.arb}
```

## Conventions

- **Feature-first** : chaque domaine sous `features/<feature>/` avec `data/` (models + repositories) et `presentation/` (screens + widgets + providers).
- **Modaux** : tout contenu modal (formulaire, assistant, sélecteur, saisie ponctuelle) utilise **`showAppFormModal`** (`core/widgets/app_form_modal.dart`) **au maximum** ; pas de `showDialog` + `Dialog` ni de `showModalBottomSheet` direct. Seule exception : les confirmations (`AlertDialog.adaptive`). Un clic en dehors d'un modal ne le ferme pas. Détail : `.kiro/steering/design.md` (« Formulaires modaux »).
- **Repositories** exposent des **StreamProviders** Riverpod pour un UI réactif (Drift `.watch()`).
- **Widgets partagés** transverses dans `core/widgets/` (ex. `SectionTabBar`).
- **Getters métier** (`nomComplet`, `initiales`, `estActif`) en extensions dans `app_database.dart`, jamais dans le `.g.dart`.
- Le **détail traitement** est hors ShellRoute (plein écran, rail principal masqué) et rappelle le nom du patient.
- Les **éditeurs de la Base Bilan** (score : `/base-bilan/scores/:uuid` ; modèle de bilan : `/base-bilan/modeles/:uuid`) sont également **hors ShellRoute**, en plein écran.
- **Modèles métier JSON** (ex. `ScoreDefinition`) : classes **Dart pur** (sans Flutter) à côté des tables, avec `encode`/`decode`, une clé `version` et la **migration à la lecture** des anciens formats — testables isolément.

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

Les liens entre tables sont tous exprimés par `uuid` depuis `schemaVersion` 4
(`traitements.patientUuid`, `traitement_tag_liens.traitementUuid`/`tagUuid`,
identité stable `uuid` du praticien). Reste : `traitement_tags` sans
`dateMiseAJour` (cf. sync-ready).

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
| patientUuid | String | FK → `patients.uuid` (par `uuid`, sync-ready), ON DELETE CASCADE |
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

Liaison N-N via `traitement_tag_liens` (`traitementUuid` + `tagUuid`, FK par
`uuid`, ON DELETE CASCADE). Le tag n'a pas encore de `dateMiseAJour`.

## Modèle — Praticien (table `praticiens`, singleton)

Table **singleton** : une seule ligne (id fixé à 1). Usage solo. Données destinées à l'en-tête des PDF (Phases 2a bilan + 4 prescription).

| Champ | Type | Obligatoire | Notes |
|---|---|---|---|
| id | int | — | Toujours 1 (ligne unique) |
| uuid | String | oui | UUID v4 stable (UNIQUE), conservé aux mises à jour |
| nomPrenom | String | oui | « NOM Prénom » (un seul champ) |
| profession | String | oui | — |
| adresse | String? | non | Multiligne |
| telephone | String? | non | — |
| messagerieSecurisee | String? | non | MSSanté ; format email validé |
| courriel | String? | non | Format email validé |
| numeroAdeli | String? | non | — |
| numeroRpps | String? | non | — |
| signaturePath | String? | non | Chemin média chiffré (`signatures/praticien.enc`) |
| dateCreation | DateTime | oui | Posée à la première saisie, conservée ensuite |
| dateMiseAJour | DateTime | oui | — |

Accès via `PraticienRepository` (`watch()` stream, `save()` upsert) et `praticienProvider`.

Sync-ready depuis `schemaVersion` 4 : `save()` insère la ligne (uuid généré) à la
première saisie, puis met à jour sans toucher `uuid` ni `dateCreation`.

## Modèle — Bilan (Phase 2a)

Tables créées à la tâche #1 du plan Bilan, toutes **sync-ready** (`uuid` métier +
`dateCreation`/`dateMiseAJour`, `id` auto-incrémenté en PK locale) et avec
**toutes les FK par `uuid`**. Le détail du modèle (deux uuid par champ, structure
hybride, stockage des valeurs, gel asymétrique score/body chart) est figé dans
**`.kiro/specs/bilan/design.md`** — non dupliqué ici. Vue d'ensemble des tables
(`lib/features/bilan/data/models/`) :

| Table (classe Drift) | Rôle | Réf. design |
|---|---|---|
| `templates` (`Templates`) | Librairie de modèles ; structure en JSON ; colonne `favori` (en tête de liste, ajoutée en #6.1 — `schemaVersion` 3) ; structure lue via `TemplateDefinition` | §9.1 |
| `scores` (`Scores`) | Librairie de scores partagés ; définition JSON v2 (`ScoreDefinition` : éléments ordonnés + interprétation) | §9.2 |
| `fonds_body_chart` (`FondsBodyChart`) | Librairie de fonds **non chiffrés** ; masquage logique | §9.3 |
| `traitement_champs_bilan` (`TraitementChampsBilan`) | Définition immuable des champs (par lignée) + attributs `suivi`/`memo` niveau traitement + `definitionScoreFigee` | §3, §4 |
| `bilans` (`Bilans`) | Instance de bilan réalisé ; agencement figé en JSON (+ attributs `desactive`/`invisiblePdf` par bilan) | §3, §7 |
| `bilan_valeurs` (`BilanValeurs`) | Valeur saisie dans un bilan ; stockage hybride `typeValeur`/`valeurNum`/`valeurData` | §5, §8.1 |
| `sessions_suivi` (`SessionsSuivi`) | Prise de valeurs hors bilan (traitementUuid + dateSuivi) ; **créée, usage branché en 2c** | §5 |
| `suivi_valeurs` (`SuiviValeurs`) | Valeur hors bilan ; même stockage hybride | §5, §8.1 |
| `bilan_tags` + `bilan_tag_liens` (`BilanTags`, `BilanTagLiens`) | Librairie de tags de bilan **distincte** + liaison N-N (FK par `uuid`, lien avec `uuid` propre + dates depuis la v4) | R7.8 |

Vue SQL **`v_valeurs_indicateur`** (`UNION ALL` de `bilan_valeurs` et
`suivi_valeurs`, réexposant `traitementUuid`) : source unique de lecture du suivi
d'indicateurs. Déclarée en SQL brut dans `app_database.dart` (les vues `UNION` ne
sont pas exprimables via l'API de vues Dart de Drift). `schemaVersion` = **9** (v9 : tables `traitement_memo_patient` et `suivi_notes` (voir « Modèle — Mémo et suivi ») et index `idx_suivi_notes_traitement` ; v8 : table `requetes_documents` (voir « Modèle — Requêtes de documents ») et index `idx_bilans_traitement`, `idx_traitements_patient`, `idx_bilan_tag_liens_tag`, `idx_traitement_tag_liens_tag` ; v7 : colonnes `export_pdf_note`, `export_pdf_annexes_scores`, `export_pdf_ignorer_vides` de `traitements`, derniers choix d'export PDF du traitement ; v6 : tables singletons `pass_sauvegarde` et `instance`, voir « Modèle — Sauvegarde » ; v3 : `templates.favori` ; v4 : FK par `uuid`, uuid du praticien, uuid + dates de `bilan_tag_liens` ; v5 : réparation de `bilan_tag_liens` pour les bases restées en v4 sans `uuid`, rejouée seulement si la colonne manque) ;
`PRAGMA foreign_keys = ON` appliqué en `beforeOpen` (les FK par `uuid` l'exigent).

**Moteur de formules de score** : `core/common/formula/` (composant « common »
testable isolément). Façade `FormulaEngine` (`compile`/`check`/`evaluate`).
Grammaire : `+ - * / MOD`, comparaisons, `AND/OR/NOT`, `IF` ternaire, `MIN`/`MAX` ;
littéraux numériques (booléen = 0/1) ; identifiants **locaux au score**
(découplés des `ligneeUuid`). Erreurs sans plantage (R4.9).

## Modèle — Sauvegarde (`schemaVersion` 6)

Deux tables **singletons** (une ligne, `id` = 1), sync-ready (`uuid`, `dateCreation`, `dateMiseAJour`) :

| Table (classe Drift) | Rôle |
|---|---|
| `pass_sauvegarde` (`PassSauvegardes`) | Pass de sauvegarde (secret 128 bits en Crockford Base32), créé à la demande ; accès via `PassRepository` |
| `instance` (`Instances`) | `instance_id` de l'appareil (UNIQUE) ; recréé à chaque restauration, jamais repris d'une sauvegarde ; utilisé par la synchronisation (Phase 3) |

Les chemins de médias en base sont **relatifs et en `/`** (chiffrés : relatifs à `media/` ; non chiffrés : relatifs à Application Support). Format du fichier `.ksbak` et règles : `.kiro/specs/sauvegarde-restauration/design.md`.

## Modèle — Mémo et suivi (`schemaVersion` 9)

Deux tables **sync-ready** (`uuid`, FK par `uuid` vers `traitements.uuid` en cascade, `dateCreation`, `dateMiseAJour`), dans `features/traitements/data/models/` :

| Table (data class) | Rôle |
|---|---|
| `traitement_memo_patient` (`MemoPatient`) | Champ de la fiche patient épinglé pour un traitement : `champPatient` (clé stable de `ChampPatientMemo`, pas un nom de colonne), `actif`. Unique `(traitementUuid, champPatient)`. **Jamais supprimée** : désactiver met `actif` à faux. |
| `suivi_notes` (`SuiviNote`) | Note du fil de suivi : `dateNote` (envoi, distincte de `dateCreation`), `texte?`, `photoId?` ; `CHECK` texte ou photo. Photo : `media/suivi/<photoId>.enc`. Suppression physique (dette D13). |

La **note du traitement** (carte Note du Mémo) est la colonne existante `traitements.notes_libres`. Les **événements** du fil (bilan créé, valeur d'un champ suivi) sont **calculés** à la lecture : aucune table. Domaine pur : `features/traitements/domain/` (`anniversaire.dart`, `memo_champs_patient.dart`, `fil_suivi.dart`). Dépôts : `MemoRepository`, `SuiviRepository`. Écrans : `presentation/memo/` et `presentation/suivi/`.

## Modèle — Requêtes de documents (`schemaVersion` 8)

Table `requetes_documents` (`RequetesDocuments`, data class `RequeteDocument`), sync-ready, sans FK :
`id`, `uuid`, `nom` (1 à 60 caractères, non unique en base), `filtre` (JSON `FiltreDocuments`, clé
`version`, tri compris), `dateCreation`, `dateMiseAJour`. Le filtre (`features/documents/data/models/
filtre_documents.dart`, Dart pur) cite les tags par `uuid`, lit tolérant (JSON illisible → filtre vide).
Le filtre **courant** de l'écran n'est jamais persisté (mémoire de session).
Lecture : `DocumentsRepository` (SQL pour tous les critères sauf le nom, filtré en Dart ; patients
archivés exclus).

## Modèle — Définition d'un score (`ScoreDefinition`, JSON v2)

Stockée dans `scores.definition` ; classe Dart pur
`features/bilan/data/models/score_definition.dart`. Détail fonctionnel :
`requirements.md` R4.10–R4.14 ; stockage des valeurs réalisées : design §8.1.

| Élément (`SousChampScore.type`) | Identifiant | Contenu |
|---|---|---|
| `mesure` | `q…` | libellé, unité, min/max optionnels |
| `cases` (libellé « **Choix multiple** ») | `q…` | options valuées ; valeur = **somme** des cochées ; `compact` |
| `radio` (« Choix unique ») | `q…` | options valuées ; valeur = option choisie ; `compact` |
| `texte` | — | contenu ; `style` texte/titre, `gras`, `italique` |
| `resultat` (« Résultat de score ») | `r…` | formule (questions + autres résultats), décimales, unité |

- Question **non renseignée = 0**. Références circulaires entre résultats =
  erreur. Option `compact` : libellés d'option d'**un seul mot**.
- **Une** `Interpretation` : mode `simple` (`resultat` + plages `[min ; max[`,
  max inclus pour la dernière) ou `avance` (règles ordonnées, première
  condition ≠ 0) ; plages **et** règles conservées quel que soit le mode.
- Format **v1** (formule unique au niveau du score) **migré à la lecture** : la
  formule devient le résultat `r1`.
- `ScoreRepository.supprimer` est **refusé** si un modèle de bilan référence le
  score (uuid présent dans `templates.structure`).
