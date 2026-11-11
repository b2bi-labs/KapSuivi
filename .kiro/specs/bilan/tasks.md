# Bilan — Plan de tâches (Phase 2a)

> Séquence d'implémentation de la **Phase 2a** (Bilan + export PDF), établie après
> figement du modèle de données. Références :
> - Exigences : `.kiro/specs/bilan/requirements.md`
> - Modèle de données : `.kiro/specs/bilan/design.md`
> - Convention tables : `.kiro/steering/sync-ready.md`
>
> Les Phases **2b** (suivi & indicateurs dans le bilan) et **2c** (onglet Suivi /
> Mémo / indicateurs transverses) viennent après (cf. `.kiro/steering/product.md`).

## Ordre des tâches

L'ordre suit les **dépendances** : fonds et scores sont des dépendances des
templates ; le template est la dépendance de la réalisation ; la copie suppose la
réalisation ; l'export rend ce qui existe.

| # | Tâche | Dépend de | Requirements | Tables / composants |
|---|---|---|---|---|
| **1** | **Tables Drift** — toutes les tables du modèle + la vue | — | §design complet | `template`, `score`, `fond_body_chart`, `traitement_champs_bilan`, `bilan`, `bilan_valeurs`, `suivi_valeurs`, vue `v_valeurs_indicateur`, `bilan_tags` + `bilan_tag_liens` |
| **2** | **Moteur de formules de score** (common) — parseur + évaluateur `+ - * / MOD IF MIN MAX`, références de sous-champs, gestion d'erreurs (syntaxe, référence inconnue, division par zéro) | 1 (ou autonome) | R4.2, R4.3, R4.9 | composant isolé « common », testable seul |
| **3** | **Navigation « Base Bilan » + onglet Bilans** (coquilles) | 1 | R1.1, R7.9 | item de nav (3 librairies), onglet Bilans du traitement |
| **4** | **Librairie de fonds de body chart** (CRUD, prédéfinis, import NON chiffré) | 1, 3 | R5.1, R5.2 | `fond_body_chart` |
| **5** | **Librairie de scores** (CRUD ; éditeur WYSIWYG : questions valuées, textes, **résultats de score** multiples via #2 ; interprétation simple/avancée) | 1, 2, 3 | R4.1, R4.4–R4.7, R4.10–R4.14 | `score` |
| **6** | **Librairie + éditeur de templates** (sections affichées une à une via un **navigateur réordonnable** — onglets **et** rail latéral implémentés avec bascule temporaire, choix à l'usage (design §9.6.1) — + boutons **précédente / suivante** en haut et en bas → **blocs titrés imbricables** / tableaux → 11 types de champs, dont score→#5 et body chart→#4 ; défauts des 4 attributs). Élément **texte** statique (titre/paragraphe). **Palette latérale** escamotable (permanente ≥ 1100 px, sinon tiroir) (clic = insertion en dernier, glisser-déposer = position choisie). Modèle Dart pur `TemplateDefinition` (JSON récursif versionné). Liste des modèles avec **barre de recherche par titre** (`AppSearchField`, comme scores et body charts) et **favoris** : bascule depuis la carte (écriture immédiate), favoris en tête de liste puis ordre alphabétique (colonne `favori`, migration `schemaVersion` 3) | 1, 3, 4, 5 | R1.2–R1.14, R2 (dont amendement R2.7–R2.20), R3, R6.1–R6.2 | `template` (JSON + colonne `favori`) + réfs `scoreUuid`/`fondUuid` |
| **7** | **Réalisation d'un bilan** (instanciation depuis template → snapshot ; **navigateur de sections + précédente/suivante** (R7.10, widgets partagés avec #6) ; saisie par type ; statut ; tags ; attributs désactivé/invisible PDF par bilan) | 6 | R7, R3 (saisie), R6.3–R6.4, R4.8/R5.4 (gel) | `bilan`, `traitement_champs_bilan`, `bilan_valeurs`, `bilan_tags`/`_liens` |
| **8** | **Enrichissement live + « Copier le bilan »** (import de section → nouvelles lignées ; copie → lignées conservées) | 7 | R8 | `bilan`, `traitement_champs_bilan`, `bilan_valeurs` |
| **9** | **Export PDF** (en-tête praticien + texte libre + patient + rendu par type ; body chart aplati ; `open_filex`, sans `share_plus`) | 7 (8 utile) | R10, R11.3 | moteur de rendu PDF par type |

## Notes transverses

- **sync-ready** : chaque table créée en #1 porte `uuid` + `dateCreation` +
  `dateMiseAJour` ; l'`id` auto-incrémenté reste PK technique locale (cf. steering).
- **Deux uuid** par champ (`bilanUuid` + `ligneeUuid`) ; `ligneeUuid` généré à
  l'instanciation-template (initiale ou enrichissement), conservé à la copie
  (continuité généalogique — §2/§8 du design).
- **Gel asymétrique** : score figé au niveau lignée (`definitionScoreFigee`) ;
  body chart (fond + annotation vectorielle) au niveau bilan (§9.4 du design).
- **Valeurs** : `typeValeur` + `valeurNum` (REAL, requêtable) + `valeurData` (JSON) ;
  résultat de score dupliqué dans `valeurNum` (§8.1 du design).
- **Invariants d'intégrité** des FK logiques en JSON (agencement, réfs score/fond) :
  création atomique + pas de suppression orpheline + comptage de références pour
  les fonds (§3.1 et §9.3 du design).
- **Plateformes** : vidéo (`video_compress`) non supportée sur Windows ; caméra
  non native sur desktop → conditionner par plateforme (cf. `tech.md`).

## Phase 2a — statut

> **Ordre de livraison de 6.6** : 6.6c (échelle) → 6.6a (tableau) → 6.6b (colonnes) → 6.6d (score) → 6.6e (body chart).

- [x] **#7 Réalisation d'un bilan** *(toutes les étapes faites sauf 7.4b vidéo, reportée)*
   *(spécifié : R3.31, R3.47–R3.54, R6, R7,
  R11 ; design §10 ; points §10.17 validés, dont #10 gestes d'annotation par
  `InteractiveViewer` hybride avec prototype d'abord et #12 `video_player`
  ajouté sans lecture sous Windows)*. Aucune nouvelle table ; schéma prêt
  (`schemaVersion` 4, dont `bilan_tag_liens` sync-ready). Chaque étape se
  termine par `flutter analyze` propre et des tests au vert.
  - [x] **7.0 Dispositions partagées** (§10.7) : extraire `DispositionBloc`,
    `DispositionTableau`, `DispositionColonnes` dans `widgets/disposition/`.
    L'éditeur garde des enveloppes minces. **Aucun changement de
    comportement** ; filet : `template_editor_*`, `tableau_colonnes_widget_test`,
    `assistant_import_sections_widget_test`. *Fait : `widgets/disposition/`
    (3 widgets) ; `ElementCard` garde des enveloppes minces ; les 224 tests
    existants passent sans modification.*
  - [x] **7.1 Modèles Dart purs et repositories** (§10.2–§10.4, §10.14) :
    `AgencementBilan` (JSON v1, `parcourir()` avec états effectifs),
    `DefinitionChamp`, `instancier` (fonction pure), `ValeurChamp` (familles
    `num` / `texte` / `choix` / `choixMultiple` / `medias` / `bodyChart` /
    `score`), `StatutBilan` ; `BilanRepository` (`creerDepuisModele`
    atomique, `charger`, `appliquer`, suppression avec lignées orphelines),
    `ValeurBilanRepository` (SELECT puis update ou insert). Corriger les
    commentaires obsolètes de `type` dans `bilan.dart`. Tests écrits en
    premier, sans UI. *Fait : `statut_bilan`, `agencement_bilan`,
    `definition_champ`, `instanciation`, `valeur_champ`, `bilan_repository`
    (dont `problemesAvantCreation`), `valeur_bilan_repository` ; tests
    `agencement_instanciation_test`, `valeur_champ_test`,
    `bilan_repository_test`.*
  - [x] **7.2 Onglet Bilans, création et écran du bilan** (§10.1, §10.6,
    §10.12) : `BilansTab` (liste titre / date / statut / tags), création
    immédiate depuis un modèle (avertissement si un score est introuvable),
    `BilanDetailScreen` hors shell (route
    `/patients/:id/traitements/:traitementId/bilans/:bilanUuid`),
    `ControleurBilan` (valeurs observables par champ, file d'écriture
    sérielle, délais 600 / 150 ms, `flush` sur section, cycle de vie et
    retour), `IndicateurEnregistrement`, navigateur de sections et pager
    partagés, titre / date (plafonnée au jour) / statut. *Fait ; 305 tests au
    vert. Le contenu d'une section est un aperçu sommaire provisoire
    (`_ContenuProvisoire`) en attendant 7.3 ; les **tags** de la liste et du
    bandeau arrivent en 7.7. Tests :
    `controleur_bilan_test`, `bilan_detail_screen_test`, `bilans_tab_test`.*
    *Ajustements après essai : titres « {modèle} - Initial » / « - Suivi »
    (sans « Bilan » ni date) ; formulaire « Nouveau bilan » à deux onglets
    (**Depuis un bilan existant** = copie `copierBilan`, première partie de #8 ;
    **Depuis un nouveau modèle**) ; statut et date dans l'AppBar, sans
    préfixe ; renommage par un bouton dédié ; **suppression d'un bilan** dans le
    menu « ⋮ » (`BilanRepository.supprimer`, lignées orphelines retirées).*
  - [x] **7.3 Saisie des champs simples** (§10.8, §10.9) : arbre
    `ElementSaisie` / `ChampSaisie`, `EnteteElement` (rappel des attributs au
    repos, boutons au survol ou au focus, désactivé prioritaire), texte court /
    long, mesure, choix (unique, multiple, liste, compact, précisions),
    échelle (`ChampEchelle` interactif), blocs, tableaux et colonnes en saisie ;
    attributs `desactive` / `invisiblePdf` (agencement) et `memo` / `suivi`
    (lignée, mémo d'un tableau propagé aux cases). *Fait : `widgets/saisie/`
    (`element_saisie`, `entete_element` avec `BarreAttributs`, `champ_saisie`,
    `champ_texte_saisie` avec `ZoneTexteLiee`, `champ_choix_saisie`,
    `champ_echelle_saisie`) ; sélection dans `ControleurBilan` (un
    `PointerDown` par événement, le plus profond l'emporte ; `Focus` pour le
    clavier) ; `BoutonBasculeAttribut` rendu public et
    `IndicateursAttributs.depuis`. Photo, vidéo, score et body chart affichent
    une zone d'attente (7.4 à 7.6). Test : `saisie_champs_widget_test`.*
  - [x] **7.4 Photo** (§10.9, §10.16) : photos 4 max à 1600 px / 85 %,
    chiffrement `.enc` dans `media/bilans/<id>.enc` (chemin relatif **par `id`
    de média**, sans dossier par bilan), suppression des temporaires du
    sélecteur dans un `finally` (mobile seulement : sur desktop le fichier
    choisi est l'original). **Fichiers partagés** : `copierBilan` ne copie
    rien, la copie garde les mêmes `id` (un fichier n'est jamais modifié) ; un
    fichier n'est supprimé que si plus aucune valeur ne le cite
    (`BilanRepository.mediaEstReference` / `supprimerMediasOrphelins`,
    appelés à la suppression d'un bilan et au retrait d'une photo via
    `ControleurBilan.retirerMedias`, après l'écriture de la valeur). *Fait :
    `PhotoSaisie` (vignettes, ajout caméra / galerie, visionneuse, retrait
    avec confirmation), `MediaService.readRelative` / `deleteRelative` /
    `choisirImages`, `showSourcePicker(avecSuppression:)`. Tests :
    `medias_bilan_test`.*
  - [ ] **7.4b Vidéo** *(reportée, non urgent)* (§10.9) : Android / iOS
    seulement (`video_player` ajouté, `video_compress` conditionné par
    plateforme, capture 15 s max), champ non renseignable sous Windows avec
    message, fichier temporaire supprimé dans un `finally`. Même stockage
    partagé et mêmes règles de suppression que les photos. D'ici là, le champ
    vidéo affiche une zone « bientôt disponible ».  - [x] **7.5 Score** *(fait : `ScoreFormulaire` extrait de `ScoreTester`
    (qui devient une enveloppe à état local), `saisie/champ_score_saisie`
    (`ScoreSaisie`), `data/models/saisie_score` (conversions JSON ↔ mémoire,
    calcul des résultats et de l'interprétation à stocker), `ScoreResume`
    étendu (`valeursStockees`, `afficherInterpretation`) ; correctif de
    `QuestionField` (mesure initialisée depuis la valeur). Tests :
    `saisie_score_test`, `score_saisie_widget_test`.)* (§10.10, R3.31, R3.54) : dialogue **Réaliser** via
    `showAppFormModal` (écriture au fil de l'eau, définition figée par
    lignée), résultats dans la page, interprétation modifiable avec
    « Rétablir la proposition », commentaire libre.
  - [x] **7.6 Body chart et annotation** *(fait ; **gestes à valider sur
    tablette** : le montage hybride `Listener` + `InteractiveViewer` est
    écrit et testé en simulation, mais pas encore essayé au doigt. Repli prévu
    si le passage 1 → 2 doigts est peu fiable : matrice de zoom maison.
    `showAppFormModal` étendu par `pleinEcran`. Fichiers :
    `annotation_body_chart` (modèle), `annotation/calque_painter`,
    `annotation/annotation_dialog`, `saisie/champ_body_chart_saisie`,
    `fondRatioProvider`. Tests : `annotation_body_chart_test`,
    `annotation_dialog_test`, `body_chart_saisie_test`.)* (§10.11, R3.47–R3.53) :
    **prototype des gestes d'abord** (`InteractiveViewer` hybride, repli
    `Listener` + matrice maison si le passage 1 → 2 doigts est peu fiable),
    `AnnotationBodyChart` (vectoriel 0–1), `CalquePainter` partagé,
    `AnnotationDialog` (crayon, 6 tampons, gomme par objet, annuler /
    rétablir, Tout effacer, 6 couleurs, 3 tailles, changement de fond avec
    confirmation). Étendre `showAppFormModal` si la taille quasi plein écran
    l'exige.
  - [x] **7.7 Tags de bilan, suppression et nettoyage** *(fait :
    `BilanTagRepository` (uuid, dates, liens immédiats et idempotents),
    `GestionTagsView` / `TagVue` partagés par « Tags de traitement » et « Tags de
    bilan » (`/settings/tags-bilan`), sélecteur `choisirTagsBilan` à écriture
    immédiate, tags dans l'AppBar du bilan (2 puis « +n » en ligne) et sur les
    cartes de la liste ; la suppression d'un bilan était faite en 7.2 ;
    `idsMediasDuTraitement` / `idsMediasDuPatient` + `supprimerMediasOrphelins`
    appelés par `TraitementRepository.delete` et `PatientRepository.delete` ;
    `nombreReferences` des fonds compte `traitement_champs_bilan.params_rendu`.
    Un bilan copié ne reprend pas les tags. Tests : `tags_nettoyage_bilan_test`,
    `tags_bilan_widget_test`.)* (§10.13, §10.14,
    R7.19, R7.20) : `BilanTagRepository` (uuid, dates), écran Paramètres
    « Tags de bilan » (`GestionTagsView` factorisée avec `TagsSettingsScreen`),
    sélecteur de tags à écriture immédiate, suppression d'un bilan avec
    confirmation, nettoyage des médias orphelins à la suppression d'un traitement ou
    d'un patient (par `id`, via `supprimerMediasOrphelins`),
    `FondBodyChartRepository.nombreReferences` étendu à
    `traitement_champs_bilan.params_rendu`.

- [x] **#9 Export PDF — MVP** *(fait ; design §11)* : `genererBilanPdf`, `aplatirBodyChart`, `BilanPdfService` (fichier temporaire, purge à 24 h, Roboto embarquée), formulaire `demanderExportPdf` (texte libre, avertissement d'en-tête incomplet), entrée « Exporter en PDF » du menu du bilan, enregistrement par le sélecteur de fichier (`EnregistreurPdf`, plus de fichier temporaire ni d'ouverture automatique). Tests : `export_bilan_pdf_test`, `aplatisseur_polices_pdf_test`, `bilan_pdf_service_test`, `export_pdf_form_test`. **Reste (hors MVP)** : colonnes de tableau par `repartirColonnes` (R2.42g), tableaux et graphiques de suivi (2b), aperçu.

- [x] **#6 Librairie + éditeur de modèles de bilan** — toutes les étapes
  6.1 → 6.6 faites (`flutter analyze` propre, suite de tests au vert) :
  - [x] **6.1 Modèle et données** *(écrit sur Kiro Web, vérifié en local :
    `build_runner` régénéré, `flutter analyze` propre, `flutter test` au vert)*.
    - `TemplateDefinition` (Dart pur, `features/bilan/data/models/template_definition.dart`) :
      arbre JSON **v1** (sections → champs / textes / blocs titrés imbricables /
      tableaux à un champ par case), uuids locaux au document, opérations
      **immuables** (insertion en dernier ou à une position, déplacement, y
      compris entre sections, duplication profonde, suppression, remplacement,
      gestion des sections), contrôle des insertions (`RefusInsertion` :
      profondeur max 3, bloc/texte dans une case, case occupée, bloc dans son
      propre contenu), redimensionnement de tableau avec comptage des cases
      perdues, `scoresReferences` / `fondsReferences`, `problemes()`.
    - Colonne `templates.favori` + `schemaVersion` **3** (`addColumn` depuis la v2).
    - `TemplateRepository` : `watchAll` (favoris d'abord, puis nom), `creer`
      (une section), `enregistrer`, `definirFavori`, `dupliquer` (favori et
      pré-livré remis à false), `supprimer`.
    - Fonds : `FondBodyChartRepository.nombreReferences` (modèles + valeurs) ;
      `supprimer` = masquage si référencé, sinon suppression physique (fichier
      supprimé pour un fond importé uniquement). TODO #4 résolu.
    - Tests : `template_definition_test.dart`, `template_repository_test.dart`,
      `fond_body_chart_repository_test.dart`.
  - [x] **6.2 Librairie** (onglet « Modèles », `TemplatesLibraryView`) : liste
    triée favoris d'abord puis par nom, **recherche par titre** (ordre
    conservé), **étoile** outline / pleine (`accent`) sur la carte avec écriture
    immédiate, résumé « N sections · M champs » (+ « Pré-livré »), création
    (FAB + `NomForm`), **duplication** et **suppression** (confirmation) via le
    menu « ⋮ » de la carte — l'éditeur n'existant pas encore, ces actions vivent
    dans la liste. Le clic sur la carte ouvrira l'éditeur en 6.3.
    Tests : `templates_library_view_test.dart`, `base_bilan_screen_test.dart`.
  - [x] **6.3 Squelette de l'éditeur** (`TemplateDetailScreen`, route
    `/base-bilan/modeles/:uuid` hors shell ; ouvert au clic sur la carte et
    après création) : brouillon + **Sauvegarder** (avertissement via
    `problemes()`, confirmation de sortie), menu « ⋮ » Renommer le modèle /
    Dupliquer (grisé si modifié) / Supprimer.
    - `SectionNavigator` (`widgets/sections/`, partagé avec #7) : **onglets**
      (défilement horizontal, onglet actif gardé visible) **et rail** (220 px,
      numéro + titre complet) ; réordonnancement : **appui long** puis glisser
      en onglets ; en rail, bouton bascule **Réorganiser** (poignées à la
      place des numéros, éditeur grisé et inactif tant que le mode est actif,
      Ajouter / Importer désactivés). Pied du rail : trois **boutons icône**
      avec infobulle — Ajouter (`add` ; section ajoutée en dernier et
      activée), Importer (`file_download_outlined` ; assistant d'import livré
      en #6a-import) et bascule Réorganiser (`swap_vert`) ; en
      onglets : le « + » est remplacé par un **menu « ⋮ »** (Ajouter une
      section / Importer des sections / Réorganiser les sections — devient
      « Terminer la réorganisation » en mode actif), même mode réorganiser
      (poignée en tête de chaque onglet, éditeur grisé, Ajouter / Importer
      grisés ; l'appui long ne réordonne plus). Menu de la section active Renommer / Supprimer (confirmation
      si non vide, désactivé s'il ne reste qu'une section). Rail replié en
      onglets sous 1100 px.
    - **Bascule temporaire** onglets / rail dans le menu « ⋮ »
      (`presentationSectionsProvider`, en mémoire : locale, non persistée,
      non synchronisée), **rail par défaut**.
    - `SectionPager` en haut et en bas (titre de la section cible, masqué aux
      extrémités) : deux moitiés égales, « précédente » calé à gauche et
      « suivante » à droite de la zone de contenu (860 px), ligne de hauteur
      fixe ; le pager du bas reste **en bas de l'écran** si la section est
      courte (`SliverFillRemaining`). Changer de section ramène en haut.
    - Contenu de section : aperçu sommaire provisoire, remplacé par les cartes
      en 6.4.
    - **Rappel de sauvegarde** (`widgets/rappel_sauvegarde.dart`) : sous-titre
      « Dernier enregistrement il y a X » (X depuis la première modification non
      enregistrée), bouton Sauvegarder qui **pulse après 10 min** sans
      enregistrement (`BoutonSauvegarde`, horloge injectable pour les tests).
      Éditeur de score : non repris à ce stade.
    - Tests : `template_detail_screen_test.dart`.
  - [x] **6.4 Palette, cartes, champs simples** (`widgets/modele/`).
    - `PaletteModele` : 4 groupes (Mise en forme : « Texte fixe », bloc titré,
      tableau ; Saisie : texte court / long, mesure, échelle, choix ; Médias ;
      Score — R2.15), **clic = insertion en dernier** dans la section active
      (R2.16) avec configuration par défaut (R2.19) ; panneau permanent 260 px
      à droite si largeur ≥ 1100 px, sinon **tiroir** (`endDrawer`) ouvert par
      un **« + » flottant** et refermé après insertion (R2.20). Tableau,
      échelle, body chart et score affichés **grisés** (configuration en 6.6).
    - `ElementCard`, au **principe du focus** (R2.25, après essai) : sans
      focus, rendu réel seul (contour au survol) ; avec focus (clic), contour
      `primary` + en-tête d'actions (type ; **attributs en boutons bascule**
      — R2.27, selon `ElementModele.attributsApplicables` : bloc titré =
      désactivé + invisible PDF seulement (mémo / suivi ignorés à la lecture) —
      ; filet ;
      Modifier / Dupliquer). Rendu `ChampApercu` / `TexteApercu`
      (réutilisables en #7), **libellé au-dessus** du champ (R2.26) ; aperçu
      grisé si désactivé par défaut ; **rappel des attributs activés** en
      petites icônes grises sans bouton à la fin du libellé (champs, blocs,
      tableaux ; `IndicateursAttributs`) ; **bloc titré** : titre + chevron de repli
      toujours visibles, enfants regroupés sur un **fond (quasi) blanc**
      (`cardLight` / `cardDark`, coins arrondis + bordure grise légère) qui les
      délimite ; tableau :
      aperçu de la grille. Poignée de glisser-déposer : 6.5.
    - Formulaires (`showAppFormModal`, avec **Supprimer**) : `ChampForm`
      (libellé, unité de la mesure, options ; **sélecteur commun choix unique
      / multiple / liste déroulante** avec conversion à uuid constant, réglages
      propres à chaque type gardés pendant le formulaire puis réduits au type
      retenu — R2.23 ; **compact** pour choix unique / multiple avec options
      d'un mot — widget `ChoixCompact` partagé avec les scores ; **précision**
      = un seul réglage pour choix unique et multiple (R2.24, R3.6), affiché
      **sur la ligne de chaque option** pour le choix multiple (R2.28) ; texte
      modifiable pour la liste), `TexteForm` (paragraphe : gras, italique —
      pas de style titre, R2.21), `BlocForm` (titre ; confirmation de
      suppression si non vide). Pas d'attributs dans les formulaires.
      Lignes à interrupteur cliquables sur toute la largeur.
    - Modèle : `ChampModele.copyWith(type:)`, champ à choix neuf de libellé
      « Choix » avec deux options par défaut, accesseurs typés (`unite`,
      `options`/`OptionChamp`, `precision`, `compact`, `texteEditable` ;
      params `precision` / `compact` / `texteEditable`),
      `TypeChamp.estChoix` / `typesChoix` / `compactable` / `precisable`,
      problèmes « aucune option » et « compact avec options de plusieurs
      mots » ; `Attribut`, `ElementModele.attributs` /
      `attributsApplicables` / `avecAttribut` ; `TexteModele` réduit
      (contenu, gras, italique, invisible PDF — clés `style` / `desactive`
      ignorées à la lecture).
    - Insertion dans un bloc : par glisser-déposer (6.5).
    - Tests : `template_editor_elements_test.dart`, compléments
      `template_definition_test.dart`.
  - [x] **6.5 Glisser-déposer** (`widgets/modele/glisser_deposer.dart`, une
    seule mécanique `Draggable` / `DragTarget`, design §9.6).
    - **Sources** : entrées de la palette (glisser immédiat à la souris,
      **appui long** sur tactile pour ne pas confisquer le défilement ; depuis
      le tiroir : appui long, qui referme le tiroir — son voile masquerait les
      cibles) ; **poignée** `drag_indicator` dans l'en-tête de l'élément qui a
      le focus (immédiate). Aperçu compact (icône + libellé) ancré au
      pointeur ; l'élément déplacé reste estompé à sa place.
    - **Cibles** : chaque élément (moitié haute = **avant**, basse =
      **après** ; la cible la plus profonde l'emporte → enfants d'un bloc) ;
      **bloc vide**, **section vide**, **case vide de tableau** (champ seul) ;
      **espace sous le contenu** = fin de section ; **section du rail / des
      onglets** = fin de cette section (R2.18, message si autre section).
      Indicateur : trait `accent` si valide, **rouge** si refusé (profondeur
      max, bloc/texte dans une case, bloc dans son propre contenu — via
      `TemplateDefinition.verifierInsertion`) ; une zone qui refuse ne laisse
      pas le dépôt « retomber » sur la cible englobante.
    - Dépôt depuis la palette = **copie à uuid neuf** (pas de doublon) ;
      l'élément déposé prend le focus. **Défilement automatique** près du
      haut / bas de la zone de contenu ; fin de glisser garantie par un
      `Listener` (relâché hors cible, source démontée).
    - `SectionNavigator` : paramètres `peutDeposer` / `onDeposer`
      (indépendants de l'éditeur, réutilisables en réalisation).
    - Tests : `template_editor_glisser_test.dart` (palette → section vide /
      fin de section / bloc vide, poignée avant / dans un bloc, refus du 4e
      niveau, dépôt sur une section du rail).
  - [x] **6.6 Blocs et champs complexes** — faites (ordre livré : 6.6c → 6.6a → 6.6b → 6.6d → 6.6e ; `flutter analyze` propre, 145 tests au vert) :
    - [x] **6.6a Bloc tableau** *(spécifié : R2.34–R2.42, design §9.6.2 ;
      **livraison en un seul lot**)*.
      - Modèle : `TableauModele` sans en-têtes (dimensions dérivées de
        `cases`), `cases` en `ElementModele?` (champ admis ou texte fixe),
        `typesAdmisEnCase` (texte court, mesure, choix, échelle + texte fixe),
        `RefusInsertion.typeNonAdmisEnCase`, `TemplateDefinition.echanger`.
      - Palette : activer l'entrée « Tableau ».
      - Formulaire : titre (facultatif) + 2 champs numériques lignes (1–20) /
        colonnes (1–4 ; 1–6 à la livraison de 6.6a, abaissé à 4 en 6.6f), confirmation si cases non vides perdues (`casesPerdues`).
      - Grille : sélection d'une case vide + insertion par clic palette ;
        rendu réel compact **sans libellé** ; en-tête d'actions de la case
        sans bascules d'attributs ; Supprimer vide la case ; largeur des
        colonnes adaptée au contenu, avec retour à la ligne et défilement
        horizontal local si l'écran est trop étroit (R2.42, livrée en 6.6f) ;
        titre vide toléré, icônes d'attributs en suffixe même sans titre.
      - Glisser-déposer : état d'**échange** symbolisé (icône `swap_horiz`,
        surlignage `accent`) sur case occupée ; refus depuis la palette.
      - **Dépendance (tranchée)** : l'**échelle** est admise en case ; **6.6c
        est donc livrée avant 6.6a**.
      - ✅ **Dette (R2.42) soldée par 6.6f** : à la livraison de 6.6a, la
        largeur des colonnes était égale / fixe ; elle est désormais adaptée au
        contenu (voir **6.6f** ci-dessous).
    - [x] **6.6b Bloc colonnes** *(spécifié : R2.43–R2.51, design §9.6.3)*.
      - Modèle : `ColonnesModele` (2–4 colonnes, sans attribut ; titre
        facultatif ajouté après coup, comme le tableau),
        destinations `DansColonne`, refus (bloc / colonnes en colonne, colonnes
        en case), `avecNbColonnes` (report sans perte), copie à uuid neufs.
      - Palette : entrée « Colonnes » ; formulaire : nombre de colonnes.
      - Éditeur : colonnes égales avec filets, empilement < 600 px, zones de
        dépôt par colonne, sélection de colonne + clic palette, en-tête
        d'actions réduit (sans bascules d'attributs).
      - En-tête d'actions qui **se replie en menu « ⋮ »** (Modifier, Dupliquer,
        attributs cochables) quand la colonne est trop étroite (R2.27b).
      - Dépend de 6.6a pour la généralisation de la sélection d'emplacement
        (case de tableau / colonne) : à livrer **après** 6.6a.
    - [x] **6.6c Échelle** *(spécifiée : R3.12–R3.26, design §9.6.4 ;
      **à livrer en premier**)*.
      - Modèle : params `min / max / pas / plages`, `PlageEchelle`,
        `GrilleEchelle` (indice, arrondi, recalage), validation, `plageDe`.
      - Formulaire : unité, min / max / pas, plages contiguës (≤ 5, palette
        des tags, libellé facultatif), confirmation de recalage.
      - Widget `ChampEchelle` : valeur numérique en grand + unité, croix
        d'effacement, saisie clavier, − / +, curseur à pas discrets, poignée
        absente tant que non renseigné, couleurs de plage (piste, poignée,
        valeur avec contraste ≥ 3:1), libellé de plage, graduations ≤ 20
        intervalles, largeur min 160 px ; aperçu non interactif dans l'éditeur.
      - Palette : activer l'entrée « Échelle ».
      - Hors 6.6c : saisie à la réalisation (#7), courbe de suivi colorée (2b),
        rendu PDF (#9) — critères posés ici (R3.25–R3.26).
    - [x] **6.6d Score** *(spécifié : R3.27–R3.34, design §9.6.5)*.
      - `SelecteurScore` : modal en deux temps (recherche par nom → aperçu
        `ScoreTester` → Choisir ce score / Retour à la recherche) ; annuler à
        l'insertion = pas d'insertion.
      - Champ : `scoreUuid` + libellé = nom du score (modifiable, non lié) ;
        formulaire « Changer de score » (libellé remplacé seulement s'il était
        non personnalisé) ; état « Score introuvable » + avertissement de
        sauvegarde.
      - Aperçu éditeur : libellé, bouton **Réaliser** actif (ouvre le dialogue en
        mode aperçu via `ScoreTester`, sans rien enregistrer), résultats « — »
        et interprétation vide (`ScoreResume`) ; refusé en case de tableau.
      - Palette : activer l'entrée « Score ».
      - Hors 6.6d : le dialogue **Réaliser** en mode saisie réelle et la
        persistance des saisies (#7), historique de suivi (2b), rendu PDF (#9).
    - [x] **6.6e Body chart** *(spécifié : R3.35–R3.46, design §9.6.6 ;
      point ouvert : palette réduite, tampons, épaisseurs — R3.46)*.
      - `SelecteurFond` : grille de miniatures des fonds non masqués +
        recherche par nom ; un toucher choisit ; annuler à l'insertion = pas
        d'insertion.
      - Champ : `fondUuid` (fond par défaut) + libellé = nom du fond (modifiable,
        non lié) ; formulaire « Changer de fond » (même règle de libellé que le
        score) ; état « Fond introuvable » discret.
      - Aperçu éditeur : `BodyChartApercu` (fond entier, ratio conservé, ≤ 320 px
        de haut, ≥ 160 px de large) avec bouton **Annoter inactif** ; résolution
        d'un fond masqué toujours possible ; refusé en case de tableau.
      - Palette : activer l'entrée « Body chart ».
      - Hors 6.6e (→ #7, spécifié : R3.47–R3.53, design §9.6.6) : dialogue
        d'annotation `AnnotationDialog` (crayon, tampon, gomme, annuler,
        rétablir ; 6 couleurs sur barre latérale droite ; 3 tailles communes en
        barre supérieure ; 6 tampons fixes croix / plus / rond / triangle /
        flèche bas / flèche bas miroir ; zoom-pan `InteractiveViewer` ; Tout
        effacer ; Changer de fond depuis le dialogue), modèle `AnnotationBodyChart`
        vectoriel 0–1 chiffré, `CustomPainter` partagé page / dialogue ;
        aplatissement PDF (#9).
    - [x] **6.6f Largeur dynamique des colonnes de tableau** *(spécifiée :
      R2.42–R2.42h, design §9.6.2 ; solde la dette de 6.6a ; aucune migration,
      aucun changement de `TemplateDefinition` ; `flutter analyze` propre, 215
      tests au vert. **Reste : la vérification à l'usage**, voir plus bas)*.
      - `repartirColonnes` (Dart pur, `data/models/repartition_colonnes.dart`) :
        trois régimes, continuité, garde-fous ; tests écrits en premier
        (`repartition_colonnes_test.dart` : exemple chiffré du design,
        frontières, continuité par balayage, une colonne, entrées dégénérées,
        propriétés pseudo-aléatoires).
      - `MesureColonnes` (`widgets/modele/mesure_colonnes_tableau.dart`) :
        mesure `(min, pref)` par colonne depuis le modèle (`TextPainter`, style
        réel, `TextScaler`) ; toutes les constantes (plancher 120, plafond 320,
        remplissage 20, valeurs par type) y sont regroupées.
        `mesure_colonnes_tableau_test.dart`.
      - `_ApercuTableau` (devenu `StatefulWidget`) : mesure mise en cache par
        (définition, `TextScaler`, `TextTheme`), `Table` en `FixedColumnWidth`
        issues de la répartition, `Scrollbar` + défilement horizontal local en
        régime 3 (`ScrollController(keepScrollOffset: false)` : retour à zéro en
        quittant le régime) ; `_largeurColonne`, `FlexColumnWidth` et le TODO
        supprimés.
      - Remplissage de case ramené à **2 × 10 px exacts** (4 de cellule + 1,5 de
        contour + 4,5 de contenu) pour coller à la mesure (il était de 2 × 11,5).
      - En-tête d'actions de case hors calcul : `_EnTeteCase` (poignée + Modifier
        + Dupliquer en 96 px, libellé du type tronqué puis masqué) ; il tient
        dans une colonne au plancher de 120 px (R2.42e).
      - **Maximum de 4 colonnes** (R2.38) : `TableauModele.maxColonnes` 6 → 4.
        `TableauForm` ne plafonne plus les dimensions à l'ouverture : un tableau
        enregistré à 5–6 colonnes reste intact, le compteur peut le réduire mais
        pas l'augmenter.
      - Tests de widget (`tableau_colonnes_widget_test.dart`) : trois régimes
        vérifiés sur le rendu réel contre `repartirColonnes`, le focus d'une
        case (4 colonnes au plancher) ne change aucune largeur et ne déborde
        pas, recalcul au redimensionnement et à l'ajout d'un champ, défilement
        conservé en régime 3 puis remis à zéro, tableau à 6 colonnes intact
        après ouverture/enregistrement du formulaire.
      - ⏳ **Vérification à l'usage (à faire sur appareil)** : tablette portrait
        + paysage, Windows ; plancher (120), plafond (320), remplissage et
        mesures par type, en particulier la **largeur du bouton segmenté** d'un
        choix compact et la **liste déroulante**, estimées par `TextPainter` et
        non mesurées sur le rendu réel (cf. « Alternative écartée » du design
        §9.6.2). Les polices Ahem des tests ne valident pas ces estimations.
      - Hors 6.6f : PDF (R2.42g, livré avec #9 en réutilisant `repartirColonnes`),
        réglage manuel de largeur (R2.42h), auto-défilement horizontal pendant un
        glisser.
  - **Correctif glisser depuis la palette (tablette, paysage)** : le glisser
    depuis la palette **permanente** ne démarrait pas de façon fiable sur
    tablette (`LongPressDraggable` en conflit avec le défilement de la liste).
    Désormais, la palette mesure si elle **défile** (`LayoutBuilder` vs hauteur
    estimée) : si elle **tient sans défiler**, la ligne glisse **directement**
    (pas d'appui long) ; si elle **défile**, la ligne reste en appui long **et**
    son **icône** devient une **poignée de glisser direct** (l'icône reste celle
    de l'élément ; curseur « grab » + infobulle). Le **tiroir** (portrait) est
    **inchangé**. `glisserParAppuiLong` repose sur `defaultTargetPlatform`
    (surchargeable en test). Tests : `template_editor_glisser_test.dart`
    (paysage sans défilement → glisser direct ; paysage avec défilement →
    poignée d'icône).
- [x] **#6a-import Import de sections dans l'éditeur** (R2.14, R2.31,
  R2.52–R2.59) — *(spécifié : design §9.6.7 ; `flutter analyze` propre, 178
  tests au vert. Reste, côté **réalisation**, R8.1–R8.3 : voir #7 / #8)*.
  - Modèle : `SectionModele.copierAvecNouveauxIds` (copie profonde, uuids
    neufs, titre et références `scoreUuid` / `fondUuid` conservés) et
    `TemplateDefinition.ajouterSections` (ajout en fin, ordre donné).
  - `importerSectionsDeModele` (`widgets/sections/assistant_import_sections.dart`) :
    dialogue modal — page 1 modèle source (`AppSearchField`, modèle courant
    exclu, favoris d'abord, requête conservée au retour), page 2 sections
    (cases à cocher + **Aperçu**), aperçu en lecture seule via `ElementCard`
    avec `ActionsElement.apercu` (aucun focus ni en-tête, dépôt refusé, repli
    des blocs conservé) ; **Ajouter cette section** coche, **Retour** non.
    Retourne les sections cochées déjà copiées, dans l'ordre du modèle
    d'origine ; `null` si fermé. Validation impossible sans section cochée.
  - Éditeur : `template_detail_screen._importerSections` ajoute les sections en
    fin, active la première importée, marque le brouillon modifié ; annuler
    n'applique rien. Le message « bientôt » est supprimé.
  - `AppSearchField` : paramètre optionnel `initialValue` (requête réaffichée
    quand le champ est reconstruit).
  - Réalisation (#7) : même assistant, l'appelant instanciera en lignées +
    gel du score (R2.59).
  - Tests : `assistant_import_sections_widget_test.dart` (exclusion du modèle
    courant, recherche, ordre d'origine et uuids neufs après sauvegarde,
    aperçu, fermeture sans effet, requête conservée), compléments
    `template_definition_test.dart`, `template_detail_screen_test.dart`.
  - ℹ️ Aperçu : un bloc / une colonne vide affiche encore son texte d'éditeur
    (« Bloc vide. Glissez-y des éléments. », « Colonne vide »).
- [x] **#6b Export / import par fichier** (R1.6–R1.10) — *(spécifié :
  R1.15–R1.26, design §9.6.8 ; `flutter analyze` propre, 161 tests au vert)*.
  - Format `.ksmodele` : modèle Dart pur `FichierEchangeBilan`
    (`data/models/fichier_echange_bilan.dart`) — JSON à plat versionné
    (`formatVersion` 1, indépendante de `TemplateDefinition` v1 /
    `ScoreDefinition` v2), méta `exporte { date, versionApp }` + `description`,
    `modeles` / `scores` / `bodyCharts` (images **base64**, R1.18), `encode` /
    `decode`, **refus** si version trop récente (`VersionEchangeException`,
    R1.22) et migration à la lecture ; `empreinte` par élément (diff par
    contenu, hors `uuid`). Constante `AppConstants.bilanExchangeExtension`
    (`.ksmodele`).
  - Orchestration : `EchangeBilanRepository`
    (`data/repositories/echange_bilan_repository.dart`,
    `echangeBilanRepositoryProvider`).
    - **Export** : `dependancesDeModeles` (scores + fonds d'un modèle, R1.19)
      et `construireExport` (dédoublonnage par `uuid`, image de fond lue selon
      l'origine — asset `rootBundle` pour `predefini`, fichier non chiffré via
      `MediaService.readUnencrypted` pour `importe` — `LecteurImageFond`
      injectable pour les tests).
    - **Import** : `analyser` → `AnalyseImport` (statut par élément
      `StatutImport` nouveau / identique / conflit, diff `uuid` puis empreinte,
      R1.21 ; `dependancesDeModelesSelectionnes` pour le verrouillage) ;
      `appliquerImport` en **une transaction** (R1.26) — résolution par conflit
      `ResolutionConflit` écraser / ignorer / copier, **upsert par `uuid`**
      (update si l'`uuid` existe, insert sinon — `insertOnConflictUpdate` ne
      couvrant que la PK `id`), copier = nouvel `uuid` + nom « (importé) » +
      **réécriture des `scoreUuid` / `fondUuid`** des modèles du même fichier
      (R1.25), favori / preLivre forcés à `false` (R1.26). Images de fonds
      écrites hors transaction via `MediaService.saveUnencryptedBytes`.
  - UI : `AssistantExportBilan` (dialogue : trois groupes cochables filtrables,
    dépendances d'un modèle **cochées et verrouillées**, description,
    Exporter → `FilePicker.saveFile`) et `AssistantImportBilan`
    *(groupes Modèles / Scores / Body Charts **réductibles** via
    `GroupeEchangeEnTete`, avec **Tout sélectionner / désélectionner** par
    groupe qui n'agit que sur les éléments librement (dé)cochables — jamais un
    identique, jamais une dépendance verrouillée)*
    (`ouvrirImportBilan` : `FilePicker.pickFiles` → décodage avec gestion
    d'erreur / version → récapitulatif description / date / version + liste par
    type avec puce de statut, cases cochables, dépendances verrouillées,
    `SegmentedButton` de résolution par conflit, Importer). Entrées : menu « ⋮ »
    de `BaseBilanScreen` (Exporter / Importer) et **Exporter** dans le menu de
    l'éditeur (`template_detail_screen`, modèle courant pré-coché, grisé si
    modifié).
  - `MediaService` : ajout de `saveUnencryptedBytes` et `readUnencrypted`.
  - Tests : `fichier_echange_bilan_test.dart` (round-trip, refus de version,
    empreinte, fichier illisible), `echange_bilan_repository_test.dart`
    (dépendances, export base64, diff 3 statuts, import nouveau, écraser /
    ignorer / copier avec réécriture des références, identique non réimporté,
    dépendances identiques exclues du verrouillage),
    `assistant_import_bilan_widget_test.dart` (dépendance verrouillée en
    conflit : menu de résolution visible et stable au décochage / recochage ;
    dépendance identique non verrouillée ni cochée).
  - **Correctifs post-livraison de l'assistant d'import** :
    - les **dépendances verrouillées** (scores / fonds requis par un modèle
      retenu) sont ajoutées à la sélection à chaque build, pour être **cochées**
      et afficher leur menu de résolution de conflit (sinon case grisée non
      cochée masquant le menu) ;
    - `AnalyseImport.dependancesDeModelesSelectionnes` **exclut les dépendances
      au statut `identique`** : elles existent déjà à l'identique en base, sont
      réutilisées silencieusement (R1.21) et ne doivent donc être **ni cochées
      ni verrouillées** ;
    - `appliquerImport` fait un **upsert par `uuid`** (update si l'`uuid`
      existe, insert sinon) : `insertOnConflictUpdate` ne couvrant que la PK
      `id`, un écrasement par `uuid` levait une contrainte UNIQUE.
  - **Correctif connexe (éditeur)** : le fond (quasi) blanc d'un **bloc titré**
    (`element_card.dart`) est désormais porté par un **`Material`** (et non un
    `DecoratedBox` sous un `Material` transparent), pour que les
    `ListTile` / `RadioListTile` / `CheckboxListTile` des aperçus de champ à
    choix peignent leur fond / ink dessus sans l'assertion « ListTile
    background may be invisible ». Test de régression dans
    `template_editor_elements_test.dart`.
  - Reste hors #6b : modèles **pré-livrés** (R1.3 — mécanisme `preLivre` en
    place, **contenu à définir**) ; annotation body chart et réalisation (#7).

- [x] **#5 Librairie de scores** (onglet « Scores »).
  - **Modèle** `ScoreDefinition` **v2** (`features/bilan/data/models/score_definition.dart`,
    Dart pur) stocké en JSON dans `scores.definition` : liste **ordonnée**
    d'éléments — questions `q…` (mesure, **choix multiple**, choix unique),
    **textes statiques** (style Texte/Titre, gras, italique) et **résultats de
    score** `r…` (formule, décimales, unité) — + **une** `Interpretation`
    (mode **simple** : plages `[min ; max[` sur un résultat choisi ; mode
    **avancé** : règles ordonnées, première condition vraie). Migration à la
    lecture du format v1 (formule unique → résultat `r1`).
  - **Calcul** : question non renseignée = 0 ; choix multiple = somme des options
    cochées, choix unique = option choisie ; un résultat peut utiliser d'autres
    résultats (ordre indifférent), **références circulaires** détectées ;
    évaluation sans plantage (`EvaluationScore`).
  - **Option compact** (choix multiple/unique) : bouton segmenté sur la ligne du
    libellé, libellés d'option limités à **un mot** (validé à la saisie).
  - `ScoreRepository` : `watchAll`/`watchByUuid`, `creer`, `enregistrer` (nom +
    définition), `dupliquer`, `supprimer` **refusé** (`ScoreUtiliseException`) si
    un modèle de bilan référence le score (recherche de l'uuid dans
    `templates.structure`). Pas de colonne `masque` ni de migration.
  - **UI** : liste (`ScoresLibraryView`, recherche par titre) ; **éditeur
    WYSIWYG plein écran** hors shell (`/base-bilan/scores/:uuid`,
    `ScoreDetailScreen`) — page unique Formulaire (blocs réordonnables par
    glisser-déposer, rendu fidèle via `QuestionField`) → Interprétation →
    bouton **Tester** (modal, interprétation en fin de formulaire) ; **brouillon**
    jusqu'au bouton **Sauvegarder** de l'AppBar, avertissement si incomplet,
    confirmation de sortie.
  - **Décision de modèle (design §4.1, §8.1, R4.10–R4.14, R6.6)** : un score n'a
    **pas de `valeurNum`** (tout en `valeurData`) ; suivi par **tableau
    d'historique** (tous les résultats + interprétation), sans courbe ;
    interprétation **modifiable par le kiné** à la réalisation.
  - Vérifié : `flutter analyze` propre ; `test/score_definition_test.dart`,
    `test/score_repository_test.dart`, `test/score_widgets_test.dart`.

- [x] **#4 Librairie de fonds de body chart** (onglet « Body Charts »).
  - `FondBodyChartRepository` (`features/bilan/data/repositories/`) : `watchActifs`,
    `importer` (copie **non chiffrée** via `MediaService.saveUnencrypted` dans
    `body_charts/` sous Application Support), `masquer`/`restaurer`, `supprimer`
    (= masquage ; TODO comptage de références à brancher en #6/#7).
  - `BodyChartsLibraryView` : grille des fonds (recherche par titre), import via
    `file_picker`, saisie du nom via `showAppFormModal`, état vide. Clic sur une
    carte → détail grand format (`showAppFormModal` 900 px) : image entière,
    **renommage** (`renommer` : seul le nom est modifiable, l'image reste
    immuable) et **suppression** (= masquage).
  - Fonds prédéfinis : infrastructure seule (`assets/body_charts/README.md`),
    aucune image livrée, dossier non déclaré dans `pubspec` tant qu'il est vide.
  - `@DataClassName('FondBodyChart')` sur la table (Drift singularisait mal « Fonds »).

- [x] **#3 Navigation « Base Bilan » + onglet Bilans** (coquilles).
  - Item de nav « Base Bilan » dans le shell (entre Patients et Paramètres),
    route `/base-bilan` dans le `ShellRoute`.
  - Écran `BaseBilanScreen` (`features/bilan/presentation/screens/`) : 3 onglets
    via `SectionTabBar` (**Modèles**, **Scores**, **Body Charts**), coquilles
    vides (remplies en #6 / #5 / #4).
  - Onglet Bilans du traitement : déjà présent (coquille), libellés des
    placeholders alignés sur les phases réelles (Bilans → 2a, Mémo/Suivi → 2c,
    Exercices → 4).
  - Vérifié : `flutter analyze` propre + `test/base_bilan_screen_test.dart`.

- [x] **#2 Moteur de formules de score** (common) — `lib/core/common/formula/`.
  - Pipeline lexer → parser (descente récursive) → AST → évaluateur, façade
    `FormulaEngine` (`compile` / `check` / `evaluate` / `evaluateCompiled`).
  - Grammaire : `+ - * / MOD`, comparaisons `= != <> < <= > >=`, logique
    `AND OR NOT`, `IF(cond, a, b)` ternaire (court-circuit), `MIN`/`MAX` (≥2).
    Littéraux numériques (booléen = 0/1) ; identifiants de sous-champs locaux au
    score. Comparateurs + logique inclus pour rendre `IF` exploitable (validé).
  - Erreurs sans plantage (R4.9) : `FormulaErrorKind.syntax` / `unknownReference`
    / `evaluation` (division & MOD par zéro, NaN/infini), transportées dans
    `FormulaResult` / `FormulaCheck`.
  - Vérifié : `flutter analyze` propre + `test/formula_engine_test.dart` (20 cas).

- [x] **#1 Tables Drift** — toutes les tables du Bilan + la vue `v_valeurs_indicateur`.
  - Modèles sous `lib/features/bilan/data/models/` : `template.dart`, `score.dart`,
    `fond_body_chart.dart`, `bilan.dart` (`TraitementChampsBilan`, `Bilans`,
    `BilanValeurs`), `session_suivi.dart` (`SessionsSuivi`, `SuiviValeurs`),
    `bilan_tag.dart` (`BilanTags`, `BilanTagLiens`).
  - Câblage `core/database/app_database.dart` : `schemaVersion` 1 → **2**,
    migration `onUpgrade` (createTable par table) + vue en SQL brut (`UNION ALL`,
    non exprimable via l'API de vues Dart), `PRAGMA foreign_keys = ON` en
    `beforeOpen`.
  - **FK par `uuid`** sur toutes les tables (y compris `bilan_tag_liens`) ;
    `id` auto-incrémenté conservé comme PK locale (cohérence avec l'existant).
  - Vérifié : `flutter analyze` propre + `test/bilan_schema_test.dart`
    (tables créées, vue interrogeable, FK uuid appliquées).

*(Note historique, #6 terminée ; tâche suivante : **#7**, voir son découpage
plus haut.)* Tâche alors en cours : **#6 Librairie + éditeur de modèles de
bilan** (onglet « Modèles »), étape **6.6** (tableau, score, body chart, échelle).
À réutiliser : `AppSearchField` (liste), l'éditeur WYSIWYG du score (blocs
réordonnables, brouillon + Sauvegarder), le rendu `QuestionField` et le bloc
score (référence `scoreUuid`, dont dépend le refus de suppression d'un score).
À ajouter : colonne `templates.favori` (migration v3) et bascule du favori sur la
carte du modèle — icône étoile **outline** (non favori) / **pleine** (favori),
conformément à la convention d'icônes ; favoris triés en tête (R1.11–R1.14).
