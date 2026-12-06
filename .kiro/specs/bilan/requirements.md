# Bilan — Requirements

## Introduction

La fonction **Bilan** permet au kinésithérapeute de définir des **modèles de bilans** (templates) réutilisables et de **réaliser des bilans** structurés au sein d'un traitement, puis de les **exporter en PDF**. Elle s'appuie sur trois librairies regroupées sous un même item du navigation rail (**« Base Bilan »**) :

1. **Templates de bilans** — modèles de formulaires réutilisables.
2. **Scores** — méta-champs de calcul (sous-champs valués + formule + plages d'interprétation), référencés par les templates.
3. **Fonds de body chart** — images d'arrière-plan annotables.

Un **bilan réalisé** est un **snapshot figé** (structure + valeurs) issu d'un template, rattaché à un traitement. L'évolution ultérieure d'un template n'affecte pas les bilans déjà réalisés.

### Modèle mental

- **Template** = modèle de document (librairie, réutilisable, versionnable implicitement par snapshot).
- **Bilan réalisé** = document rempli (instance figée, rattachée à un traitement + date).
- **Score** = composant de calcul réutilisable, référencé par les templates (modification propagée aux templates ; figé dans un bilan réalisé).

### Hiérarchie de structure (template et bilan réalisé)

```
Template / Bilan
└── Section                     (affichée en onglet, réordonnable)
    ├── Champ (direct)
    ├── Bloc titré (classique)   ← conteneur titré, IMBRICABLE
    │   ├── Champ
    │   ├── Bloc titré           ← un bloc peut contenir un autre bloc
    │   │   └── …
    │   ├── Bloc tableau
    │   └── Bloc colonnes        ← mise en page pure (2 à 4 colonnes), attributs seulement avec un titre
    ├── Bloc colonnes            ← chaque colonne = liste de champs / textes fixes (pas de bloc)
    │   └── Colonne → Champ…
    └── Bloc tableau             ← grille sans en-têtes ; chaque case contient UN champ de saisie ou un texte fixe (pas de bloc)
        └── Case → Champ
```

### Scope

- **Dans le scope** : les 3 librairies (templates, scores, fonds body chart) ; l'éditeur de template ; l'éditeur de score avec moteur de formules ; la réalisation d'un bilan (tous types de champs, attributs par champ, enrichissement live, copie, statut, tags) ; l'historique des champs « suivi » (reprise + affichage/export tableau/courbe au sein du bilan) ; l'export PDF local.
- **Hors scope (autres phases)** : l'onglet **Suivi** dédié et les prises de valeur hors bilan et la visualisation agrégée transverse (Phase 2c) ; l'onglet **Mémo** (Phase 2c — mais l'attribut « mémo » par champ est défini ici) ; le format d'échange générique `.ksdata` (Phase 4 — l'import/export de templates/scores/fonds propre au Bilan est néanmoins dans le scope).

### Glossaire

- **Section** : regroupement de premier niveau dans un template/bilan, présenté sous forme d'**onglet**.
- **Bloc** : conteneur avec mise en forme. **Bloc titré** (classique) : titre + liste ordonnée d'éléments (champs **et/ou autres blocs**, imbrication possible). **Bloc tableau** : grille lignes × colonnes **sans en-têtes** (les intitulés se posent avec des textes fixes dans les cases), chaque case contenant un champ de saisie ou un texte fixe.
- **Bloc colonnes** : bloc de **mise en forme pure** (un titre facultatif ; avec un titre, attributs désactivé et invisible PDF) disposant des champs en **2 à 4 colonnes** côte à côte ; chaque colonne est une liste ordonnée de champs, de textes fixes et de blocs titrés (ni tableau ni autre bloc colonnes).
- **Élément** : champ ou bloc (ce qu'on insère, déplace, duplique, supprime dans l'éditeur).
- **Palette** : menu latéral de l'éditeur listant les éléments insérables.
- **Champ** : unité de saisie typée.
- **Score** : méta-champ calculé défini dans la librairie de scores.
- **Attribut de champ** : l'un des 4 marqueurs (désactivé, invisible PDF, mémo, suivi).
- **Snapshot** : copie figée de la structure + valeurs d'un bilan réalisé, indépendante du template source.
- **Indicateur suivi** : champ chiffré (mesure ou score) marqué « suivi », dont les valeurs sont historisées.

---

## Requirements

### Requirement 1 — Librairie de templates de bilans

**User story:** En tant que kiné, je veux gérer une librairie de modèles de bilans, afin de réutiliser et personnaliser mes trames de bilan.

#### Acceptance Criteria

1. WHEN le kiné ouvre « Base Bilan » THEN le système SHALL présenter les trois librairies (templates, scores, fonds de body chart) sous un même item de navigation.
2. WHEN le kiné crée un template THEN le système SHALL permettre de le construire de zéro (titre + structure vide à enrichir).
3. The système SHALL fournir des **templates pré-livrés** utilisables tels quels.
4. WHEN le kiné duplique un template (pré-livré ou personnel) THEN le système SHALL créer une copie indépendante, modifiable.
5. WHEN le kiné modifie ou supprime un template THEN les **bilans déjà réalisés** à partir de ce template SHALL rester inchangés.
6. WHEN le kiné exporte des éléments de la Base Bilan THEN le système SHALL produire un **fichier d'échange dédié, non chiffré**, destiné au **partage communautaire** entre kinés. L'export SHALL pouvoir porter **plusieurs éléments à la fois** et de **tout type** — modèles, scores et fonds de body chart (détail : R1.15–R1.26).
7. WHEN un **modèle** est inclus dans l'export THEN le fichier SHALL inclure **toutes ses dépendances** : les **scores** référencés (sous-champs, formule, plages d'interprétation) ET les **fonds de body chart** utilisés (images incluses). Un score ou un fond SHALL pouvoir aussi être exporté **seul** (sans modèle).
8. The fichier d'échange SHALL ne contenir **aucune donnée patient ni aucun bilan réalisé** (modèles, scores et fonds sont des trames vierges), ce qui justifie l'absence de chiffrement.
9. WHEN le fichier est importé THEN le système SHALL ajouter ses éléments à la Base Bilan **sans écraser silencieusement** les éléments existants : tout conflit (même `uuid`, contenu différent) SHALL être présenté à l'utilisateur pour **choix explicite** par élément (détail : R1.23).
10. The format d'échange SHALL être **distinct** du format `.ksdata` (Phase 4, chiffré, pour les données patient) et du `.ksbak` (sauvegarde) : ce sont des usages séparés.
11. The chaque template SHALL porter un attribut **favori** (booléen, `false` par défaut à la création, à la duplication et à l'import), **visible** sur la carte du modèle dans la liste de la librairie.
12. WHEN le kiné active ou désactive le favori **directement depuis la carte** du modèle (sans ouvrir l'éditeur) THEN le système SHALL enregistrer immédiatement le nouvel état (hors brouillon de l'éditeur) ET mettre à jour la liste.
13. WHEN la librairie de templates est affichée THEN les **favoris** SHALL apparaître **en haut de la liste**, suivis des autres modèles ; au sein de chaque groupe, l'ordre SHALL rester l'ordre habituel des librairies (**alphabétique par titre**). La **recherche par titre** SHALL conserver cet ordre sur les résultats filtrés.
14. The attribut favori SHALL être une **préférence de la librairie** : il n'est **pas** inclus dans le fichier d'échange de template (R1.6) ET n'a aucun effet sur les bilans réalisés.

> **Export / import par fichier (#6b — R1.6–R1.10) — multi-éléments**
>
> 15. The **extension** du fichier d'échange SHALL être **`.ksmodele`** (un seul fichier, **JSON** UTF-8, non chiffré), distincte de `.ksdata` et `.ksbak`.
> 16. The fichier SHALL être **structuré à plat**, par type, les modèles **référençant** scores et fonds par `uuid` (références décrites **une seule fois** dans leur section) :
>     ```
>     { formatVersion, exporte: { date, versionApp }, description,
>       modeles:    [ TemplateDefinition … ],   ← scoreUuid / fondUuid
>       scores:     [ ScoreDefinition … ],
>       bodyCharts: [ { uuid, nom, origine, image (base64) } ] }
>     ```
>     Chaque score et chaque fond n'apparaît **qu'une fois**, même référencé par plusieurs modèles.
> 17. The fichier SHALL porter des **métadonnées** : **date d'export**, **version de l'application**, **version du format d'échange** (R1.22) et une **description libre** (texte long, saisie à l'export, contenu au choix du kiné). Aucun **auteur** ni autre donnée personnelle.
> 18. The **image** de chaque fond de body chart SHALL être embarquée **en base64** dans le fichier, **y compris pour les fonds prédéfinis** (fichier autonome entre installations). Aucune image n'est chiffrée (schémas génériques, R5.2).
> 19. The **assistant d'export** SHALL permettre de **cocher librement** des modèles, des scores et des fonds dans les trois librairies (sélection multiple, tous types). WHEN un modèle coché référence un score ou un fond THEN ce score / fond SHALL être **coché automatiquement et verrouillé** (affiché coché, désactivé, non décochable) tant que le modèle reste coché — le fichier reste **autonome**. Un score ou un fond non requis par un modèle coché reste librement cochable / décochable.
> 20. The export SHALL **exclure** : les **données patient**, les **bilans réalisés**, l'attribut **favori** (R1.14) et l'indicateur **preLivre** (état de librairie, non partagé).
> 21. The **assistant d'import** SHALL, après sélection du fichier, afficher un **récapitulatif** : la description, la date et la version, puis la liste des éléments par type avec, pour chacun, son **statut** — **nouveau** (uuid absent), **identique** (même uuid, même contenu → réutilisé silencieusement) ou **en conflit** (même uuid, contenu différent). L'utilisateur SHALL pouvoir **cocher / décocher** les éléments à importer, avec la **même règle de dépendance verrouillée** qu'à l'export (R1.19 : les dépendances d'un modèle coché sont cochées et verrouillées). **Exception à l'import** : une dépendance au statut **identique** n'est **ni cochée ni verrouillée** (rien à importer, R1.21 : réutilisée silencieusement) — seul le modèle qui la référence est importé, pointant vers l'exemplaire déjà présent en base. Seules les dépendances **nouvelles** ou **en conflit** sont cochées et verrouillées.
> 22. The fichier SHALL porter une **version de format d'échange** propre, **indépendante** des versions internes de `TemplateDefinition` et `ScoreDefinition`. WHEN la version du fichier est **plus récente** que celle supportée THEN l'import SHALL être **refusé** avec un message clair ; WHEN elle est **plus ancienne** THEN le contenu SHALL être **migré** à la lecture.
> 23. WHEN un élément importé est **en conflit** (même `uuid`, contenu différent) THEN le système SHALL proposer, **par élément** (modèle, score ou fond), **trois choix explicites** : (a) **Écraser** la version locale (remplace la définition de l'`uuid` existant) ; (b) **Ne pas importer** (conserve la version locale, ignore celle du fichier) ; (c) **Importer sous un autre nom** (copie à **nouvel `uuid`**, nom suffixé « (importé) »). Un élément **identique** (R1.21) n'ouvre aucun choix (réutilisé).
> 24. WHEN **« Écraser »** est choisi pour un score ou un fond THEN la **définition de l'`uuid`** est remplacée : les **modèles locaux** qui le référencent utiliseront la **nouvelle** définition (effet assumé d'un écrasement par `uuid`).
> 25. WHEN **« Importer sous un autre nom »** est choisi pour un score ou un fond THEN les **modèles du même fichier** qui le référencent SHALL être **réécrits** pour pointer vers la **copie** (nouvel `uuid`) ; les **modèles locaux** ne sont **pas** modifiés. Un **modèle** importé prend, le cas échéant, un **nouvel `uuid`** et un titre suffixé « (importé) ».
> 26. The éléments importés SHALL recevoir **favori = `false`** et **preLivre = `false`** (R1.11, R1.3). L'export et l'import SHALL être disponibles sur toutes les plateformes cibles via `file_picker` (sélection du fichier / de l'emplacement d'enregistrement).

### Requirement 2 — Éditeur de structure de template

**User story:** En tant que kiné, je veux composer la structure d'un template (sections, blocs, champs typés), afin d'adapter chaque bilan à ma pratique.

#### Acceptance Criteria

1. WHEN le kiné édite un template THEN le système SHALL permettre d'ajouter, renommer, réordonner et supprimer des **sections**.
2. WHEN le kiné édite une section THEN le système SHALL permettre d'y ajouter des **champs** directs et des **blocs**, dans un ordre libre.
3. WHEN le kiné ajoute un bloc THEN le système SHALL permettre de choisir sa mise en forme : **bloc titré** (classique : titre + éléments en liste) **bloc tableau** (nombre de lignes, nombre de colonnes ; pas d'en-têtes, cf. R2.34) ou **bloc colonnes** (mise en page en 2 à 4 colonnes, cf. R2.43).
4. WHEN le kiné ajoute un champ THEN le système SHALL proposer les types suivants : texte court, texte long, mesure, photo, vidéo, cases à cocher, bouton radio, liste déroulante, échelle personnalisée, body chart, score.
5. WHEN le kiné configure un champ ou un bloc THEN le système SHALL permettre de définir la **valeur par défaut des 4 attributs** (désactivé, invisible PDF, mémo, suivi).
6. WHEN le kiné réordonne ou déplace des éléments THEN le système SHALL préserver la cohérence de la hiérarchie (Section → éléments ; bloc titré → éléments ; bloc tableau → cases → champ de saisie ou texte fixe).

> **Amendement (tâche #6 — conception de l'éditeur de modèle).** Précise R2 :
>
> **Imbrication des blocs**
>
> 7. The **bloc titré** SHALL pouvoir contenir des champs **et d'autres blocs** (titrés, tableaux ou colonnes), récursivement. La profondeur d'imbrication SHALL être **limitée** à **4 niveaux** de blocs sous la section ; au-delà, l'insertion SHALL être refusée avec un message explicite.
> 8. The **bloc tableau** SHALL contenir **un élément par case** — champ de saisie ou texte fixe, cf. R2.36 (case vide autorisée) — et SHALL **ne pas** contenir de bloc. Le changement du nombre de lignes/colonnes SHALL demander confirmation s'il supprime des cases non vides.
> 9. WHEN un attribut **désactivé** ou **invisible PDF** est posé sur un bloc THEN il SHALL s'appliquer à **tous ses descendants** (à la réalisation et au PDF, R6.3/R6.4).
>
> **Principe WYSIWYG (repris de l'éditeur de score, steering `design.md`)**
>
> 10. The éditeur de modèle SHALL être une page plein écran hors shell, en **brouillon** jusqu'au bouton **Sauvegarder** (avertissement si incomplet, confirmation en sortie ; une **section vide** n'est pas un défaut de complétude), chaque élément étant une **carte** avec en-tête (poignée de glisser-déposer, type/libellé, boutons **Modifier** / **Dupliquer**) et le **rendu réel** du champ en aperçu. Modifier ouvre un `showAppFormModal` portant aussi **Supprimer** (avec confirmation si le bloc n'est pas vide). Dupliquer un bloc duplique **tout son contenu**.
> 11. The bloc titré SHALL afficher ses éléments enfants **dans sa carte** (contenu imbriqué, indentation visuelle par niveau) ET SHALL pouvoir être **replié/déplié** dans l'éditeur.
>
> **Navigation entre sections**
>
> 12. The éditeur SHALL afficher **une section à la fois**, sélectionnée via un **navigateur de sections**. Deux présentations SHALL être réalisées puis **comparées à l'usage** avant d'en retenir une (décision ouverte, design §9.6.1) :
>     - **Onglets** en tête de page, avec **défilement horizontal** quand ils dépassent la largeur ;
>     - **Rail latéral large** (type navigation rail « étendu ») : liste verticale des sections, **titre en toutes lettres** à côté d'une pastille/numéro.
> 13. The sections SHALL être **réordonnables** par glisser-déposer via un **mode « Réorganiser »** (bouton bascule), quelle que soit la présentation : tant qu'il est actif, des **poignées** de glisser remplacent les numéros du rail (ou précèdent chaque onglet), seules ces poignées démarrent le glisser (immédiat, souris et tactile), et le reste de l'éditeur est **grisé et inactif** (Ajouter, Importer, menu de la section désactivés). Hors de ce mode, aucun glisser ne déplace une section (pas de déplacement accidentel).
> 14. The navigateur SHALL permettre d'**ajouter** une section (insérée en dernier et activée), d'en **importer** (R2.31) et de **réorganiser** (R2.13) : **rail** = trois boutons icône avec infobulle en pied de rail (Ajouter, Importer, Réorganiser) ; **onglets** = un **menu « ⋮ »** en fin de barre (Ajouter une section / Importer des sections / Réorganiser les sections, devenant « Terminer la réorganisation » en mode actif). La section active SHALL pouvoir être **renommée** et **supprimée** (confirmation si elle n'est pas vide). Un modèle neuf SHALL démarrer avec **une section** par défaut.
> 22. The page SHALL présenter, **en haut et en bas** du contenu de la section, des boutons **« Section précédente »** / **« Section suivante »** affichant le **titre** de la section cible ; le bouton est **masqué** (ou désactivé) sur la première / dernière section. Changer de section par ces boutons SHALL ramener la vue **en haut** de la nouvelle section.
>
> **Palette latérale d'insertion**
>
> 15. The éditeur SHALL présenter une **palette latérale** listant les éléments insérables, groupés :
>     - **Mise en forme** : **texte fixe** (paragraphe statique : consigne, information — sans valeur), **bloc titré**, **bloc tableau**, **bloc colonnes** ;
>     - **Saisie** : texte court, texte long, mesure, échelle, et **une seule entrée « Choix »** couvrant choix multiple (cases à cocher), choix unique (radio) et liste déroulante — le type se choisit dans le formulaire du champ (R2.23) ;
>     - **Médias** : photo, vidéo, body chart ;
>     - **Score**.
>
>     Pas de texte d'aide en tête de palette.
> 16. WHEN le kiné fait un **simple clic** sur un élément de la palette THEN le système SHALL l'insérer **en dernier** dans la section de l'onglet actif (au premier niveau).
> 17. WHEN le kiné fait **glisser** un élément de la palette dans le formulaire THEN le système SHALL l'insérer à la **position de dépôt**, y compris **à l'intérieur d'un bloc titré** ou dans une **case vide** d'un bloc tableau (champ de saisie autorisé ou texte fixe, R2.36), un **indicateur d'insertion** matérialisant la position pendant le glissement. Un dépôt invalide (bloc dans une case, type non autorisé en case, case occupée depuis la palette, profondeur max dépassée) SHALL être refusé visuellement.
> 18. WHEN un élément déjà placé est glissé THEN le système SHALL permettre de le **déplacer** au sein de la section, **entrer/sortir d'un bloc**, et le déposer sur un **onglet** de section pour le déplacer à la fin de cette section.
> 19. WHEN l'élément inséré est un **score** ou un **body chart** THEN le système SHALL ouvrir immédiatement le sélecteur de score / de fond (référence obligatoire — pour le score, sélecteur en deux temps : R3.27–R3.28 ; pour le body chart, sélecteur de miniatures : R3.35) ; annuler la sélection annule l'insertion. Les autres éléments SHALL être insérés avec une configuration par défaut, modifiable ensuite via **Modifier**.
> 20. The palette SHALL être **escamotable** : affichée en **panneau latéral permanent** sur écran large ; sur écran **peu large** (largeur **< 1100 px** : tablette portrait, smartphone ; panneau permanent à partir de 1100 px), **masquée** par défaut et ouverte via un **bouton « + » flottant** en bas à droite (FAB `accent`, comme « Nouveau modèle » dans la librairie), en **surimpression** (tiroir), et refermée automatiquement après une insertion par clic.
>
> 21. The élément **texte fixe** (libellé de l'interface ; type `texte` dans le JSON) SHALL être un **paragraphe** statique : contenu, **gras**, **italique** — **pas de style titre** (les **blocs titrés** structurent le modèle). Il n'a **aucune valeur** ni lignée : seul l'attribut **invisible PDF** s'y applique (ni désactivé, ni mémo, ni suivi). Il SHALL être rendu dans l'app et au PDF (sauf s'il est invisible PDF). Il peut être placé partout où un champ est admis, **y compris dans une case de tableau** (R2.36) où il sert d'intitulé de ligne ou de colonne (R2.34).
>
> **Champs à choix — un seul formulaire (comme les questions du score)**
>
> 23. The **choix multiple**, **choix unique** et **liste déroulante** SHALL partager **un même formulaire** d'édition, avec un **sélecteur de type** (bouton segmenté, une icône par segment) en tête, sur le modèle du formulaire de question de l'éditeur de score. Changer de type SHALL **convertir** le champ en conservant son **libellé**, ses **options** (libellés), ses **attributs** et son identité (`uuid` local). Les paramètres **propres à un type** (précision par case R3.6, précision globale R3.7, texte éditable R3.8) SHALL rester disponibles le temps du formulaire (aller-retour entre types sans perte) ; seuls ceux du **type retenu** sont enregistrés. Une insertion depuis la palette SHALL créer un **choix unique** par défaut, de libellé **« Choix »**.
> 24. The **choix unique** et **choix multiple** SHALL proposer, comme les questions à options des scores, un mode **compact** : bouton segmenté sur la ligne du libellé, chaque option limitée à **un seul mot** (validé à la saisie). La **liste déroulante** n'a pas de mode compact. La **précision** (R3.6, R3.7) est un réglage **unique** du champ, partagé par le choix unique et le choix multiple.
>
> **Allègement visuel — principe du focus (retour d'essai 6.4)**
>
> 25. The éléments de l'éditeur SHALL s'afficher **sans cadre ni en-tête** par défaut (seul le rendu réel, contour léger au survol). Un clic / tap donne le **focus** à un élément : il est alors entouré (`primary`) et son **en-tête d'actions** apparaît (type, attributs actifs, Modifier / Dupliquer, puis poignée de glisser-déposer en 6.5). Un seul élément a le focus ; un clic hors des éléments ou un changement de section le retire ; un élément inséré ou dupliqué prend le focus. Le **bloc titré** garde toujours visibles son titre et son chevron de repli. Ceci précise R2.10 et R2.11 (la « carte » n'est matérialisée qu'au focus).
> 27. The **attributs par défaut** (R2.5) SHALL se basculer depuis l'**en-tête d'actions** de l'élément qui a le focus — **boutons bascule** (icône outline / pleine, pastille `secondary` si actif, infobulle explicative) à droite, séparés des boutons Modifier / Dupliquer par un filet — et **non** dans le formulaire modal. Seuls les attributs applicables sont proposés : champ = désactivé, invisible PDF, mémo, et suivi pour une valeur chiffrée ; bloc titré = désactivé, invisible PDF (pas de mémo : il épingle une valeur, sans objet pour un conteneur) ; tableau = désactivé, invisible PDF, mémo ; texte = invisible PDF.
> 27b. WHEN la largeur de l'**en-tête d'actions** d'un élément (hors case de tableau) est **insuffisante** pour afficher tous ses boutons (cas d'un champ dans une colonne étroite) THEN l'en-tête SHALL se **replier** : il ne garde que la poignée, le type (tronqué, puis masqué s'il ne reste presque rien) et un bouton **« ⋮ »** ouvrant un menu **Modifier**, **Dupliquer**, puis un **élément à cocher par attribut applicable** (R2.27). Le menu ne propose **pas** Supprimer (il reste dans le formulaire de Modifier). Le seuil est calculé d'après le nombre d'attributs applicables ; en largeur suffisante, l'en-tête complet est inchangé. Les cases de tableau (R2.40) ne sont pas concernées.
> 28. WHEN le **choix multiple** a un champ de précision THEN chaque option SHALL porter son champ de précision **sur la même ligne** que sa case, en texte de même taille que l'option (saisi pour chaque option cochée). En compact, la ligne étant occupée par le bouton segmenté, la précision est placée sous le bouton.
> 26. The **libellé** d'un champ SHALL être affiché **au-dessus** de sa zone de saisie (jamais en placeholder), pour tous les types — texte court / long, mesure et liste déroulante compris ; en compact, il est sur la même ligne que le bouton segmenté.
>
> **Retours d'essai 6.x — lisibilité, sections, sauvegarde**
>
> 29. The **bloc titré** SHALL regrouper ses enfants sur un **fond (quasi) blanc** (fond de carte du thème, clair / sombre, coins arrondis, bordure grise légère) qui délimite son contenu sur la surface de l'éditeur ; il n'y a plus de filet coloré à gauche (précise R2.11).
> 30. The éditeur SHALL rappeler discrètement les **attributs activés** d'un élément par de **petites icônes grises** (versions pleines des icônes des boutons bascule), **sans bouton ni infobulle** (la bascule reste dans l'en-tête d'actions, R2.27), placées **à la fin du libellé** d'un champ (y compris en compact, avant le bouton segmenté) ou du titre d'un bloc titré / tableau, et **en préfixe** d'un texte fixe. Seuls les attributs applicables et activés sont rappelés.
> 31. The navigateur de sections SHALL proposer **« Importer »** des sections (R2.14) : charger des sections d'un **autre modèle** dans le modèle en cours. Le détail de la mécanique est aux critères 52 à 59 ci-dessous, partagés avec l'import à la réalisation (R8.1–R8.3).
> 32. The **sous-titre** de la barre de l'éditeur SHALL, en présence de modifications non enregistrées, indiquer **« Dernier enregistrement il y a X »**, X étant le temps écoulé depuis la **première modification non enregistrée** (« moins d'une minute », « 1 minute », « N minutes », « 1 h », « 1 h 05 »), rafraîchi régulièrement (15 s). Sans modification, le sous-titre n'indique que « Modèle de bilan ».
> 33. WHEN des modifications restent non enregistrées depuis **10 minutes ou plus** THEN le bouton **Sauvegarder** SHALL **pulser** (léger agrandissement + halo `accent`) jusqu'à l'enregistrement ; sans animation si le système a désactivé les animations.
>
> **Bloc tableau (étape 6.6) — structure, cases, échange**
>
> 34. The **bloc tableau** SHALL être une grille **sans en-têtes** de ligne ni de colonne : il ne porte que son **titre** (facultatif), son **nombre de lignes**, son **nombre de colonnes** et ses **cases**. Les intitulés éventuels sont réalisés par l'utilisateur au moyen de **textes fixes** placés dans les cases (R2.36). *(Remplace la notion d'en-têtes de R2.3 et du glossaire.)*
> 35. The **titre** du tableau SHALL pouvoir rester **vide** (un titre vide n'est pas un défaut de complétude à la sauvegarde, R2.10). Les **icônes de rappel d'attributs** (R2.30) SHALL s'afficher en **suffixe de la ligne de titre même lorsque le titre est vide**. Sans titre ni attribut actif, aucune ligne de titre n'est affichée.
> 36. The **case** d'un tableau SHALL accepter un **texte fixe** ou un champ de saisie limité à : **texte court, mesure, choix** (unique, multiple, liste déroulante) et **échelle**. Les autres types (texte long, photo, vidéo, body chart, score) et les blocs SHALL être **refusés** en case (refus visuel au glisser, message à l'insertion par clic).
> 37. The **champ en case** SHALL n'avoir **aucun libellé** (ni affiché, ni saisissable : son formulaire ne propose pas ce réglage) ET SHALL ne porter **aucun attribut individuel** : pas de bascule dans son en-tête d'actions, pas d'icône de rappel. Seuls les attributs **du tableau** s'appliquent — **désactivé, invisible PDF, mémo** — et SHALL valoir pour **toutes ses cases** (même principe que R2.9). Le champ en case n'est donc jamais **suivi** (R6.6) ; un indicateur à suivre se place hors tableau.
> 38. The **dimensions** du tableau SHALL se régler dans son **formulaire modal** par deux **champs numériques** (lignes, colonnes ; minimum 1 chacun, maximum **20 lignes** et **4 colonnes**). Un tableau déjà enregistré avec **plus de 4 colonnes** (limite antérieure : 6) SHALL rester intact, affiché et enregistrable : son formulaire propose sa valeur actuelle, peut la réduire mais ne peut pas l'augmenter, et ouvrir le formulaire ne retire aucune colonne tant que l'utilisateur ne la modifie pas. WHEN la réduction supprime des cases **non vides** THEN le système SHALL demander une **confirmation** indiquant le nombre de cases perdues (R2.8) ; refusée, aucune modification n'est appliquée. L'agrandissement ajoute des cases vides.
> 39. WHEN une **case vide** est sélectionnée (clic / tap) THEN elle SHALL être mise en évidence ET un **clic sur une entrée de la palette** SHALL y insérer l'élément correspondant (si son type est admis en case, R2.36 ; sinon message explicite et aucune insertion). Sans case sélectionnée, le clic palette garde son comportement (insertion en fin de section, R2.16). Un changement de section, un clic hors du tableau ou l'insertion lèvent la sélection.
> 40. The **rendu en case** SHALL être le **rendu réel compact** du champ, sans libellé (R2.10 / R2.25). Un clic donne le focus à l'élément de la case, dont l'en-tête d'actions propose **Modifier, Dupliquer** (vers une case vide, sinon refus), **Supprimer** (vide la case) et la poignée de glisser-déposer — **sans** bascules d'attributs (R2.37).
> 41. WHEN un élément de case (ou tout élément admis en case) est glissé sur une **case occupée** THEN le système SHALL proposer un **échange** : les deux éléments permutent leurs emplacements. L'échange SHALL être **symbolisé** pendant le survol (icône d'échange sur la case cible et sur l'élément déplacé, case cible surlignée `accent`, distincte du trait d'insertion et du rouge de refus) et n'être appliqué qu'au dépôt. L'échange SHALL être refusé (rouge) si l'un des deux éléments n'est pas admis à l'emplacement de l'autre (type, profondeur, bloc dans son contenu). Depuis la **palette**, un dépôt sur une case occupée SHALL être **refusé** (pas de remplacement silencieux).
> 42. The **disposition** d'un tableau SHALL s'adapter **en continu** à la largeur disponible : la largeur de chaque colonne se déduit du contenu de ses cases (R2.42b, R2.42c), et les contenus **passent à la ligne** (textes fixes, options de choix) lorsque la place manque, **jusqu'à une largeur minimale par colonne**. Le tableau n'est jamais plus étroit que la somme de ces minimales. WHEN cette somme dépasse la largeur disponible (écran trop étroit) THEN le tableau SHALL prendre pour largeur **la somme des largeurs minimales** et s'afficher dans une zone à **défilement horizontal** propre au tableau — ni la page ni les autres éléments ne défilent, et les colonnes ne s'écrasent pas. À l'inverse du bloc colonnes (R2.50), un tableau **ne s'empile jamais** (la grille doit rester lisible). Cette disposition s'applique à l'éditeur et à la réalisation ; le **PDF** n'a pas de défilement (R2.42g). *(Précise et remplace la formulation antérieure « largeur prévue conservée » : en défilement, le tableau est désormais le plus compact qui reste lisible.)*
>
> 42b. Pour chaque colonne, le système SHALL déterminer deux largeurs, **remplissage de case inclus** :
>   - la **largeur minimale** *m* : le maximum, sur ses cases, de la plus petite largeur où le contenu reste lisible (plus long mot d'un texte fixe ou d'une option de choix, bouton segmenté d'un choix compact qui ne passe pas à la ligne, **160 px** pour un champ texte court, une liste déroulante ou une échelle — R3.24, **130 px** pour une mesure, unité comprise), jamais moins d'un **plancher de 120 px** ;
>   - la **largeur préférée** *p* : le maximum, sur ses cases, de la largeur du contenu **sans retour à la ligne**, **plafonnée à 320 px** (un texte long ne monopolise pas la ligne) et jamais inférieure à *m*.
>
>   Une **case vide** ne compte que par le plancher. Les valeurs par type de contenu sont au design §9.6.2.
> 42c. Soit *L* la largeur offerte au tableau par son conteneur. Les largeurs de colonnes SHALL être :
>   - **Σp ≤ L** : chaque colonne reçoit *p* plus une part du surplus **proportionnelle à *p*** ; le tableau occupe toute la largeur *L* ;
>   - **Σm ≤ L < Σp** : chaque colonne reçoit *m* plus une part de (*L* − Σm) **proportionnelle à (*p* − *m*)** ; le tableau occupe *L* et les contenus passent à la ligne ; aucune colonne n'est sous son minimum ;
>   - **Σm > L** : chaque colonne vaut *m* ; le tableau mesure Σm et défile horizontalement (R2.42).
>
>   La répartition SHALL être **continue** en *L* (aucun saut de largeur aux frontières entre les trois régimes) et **identique** en éditeur et en réalisation. Un tableau d'une seule colonne suit les mêmes règles.
> 42d. Le calcul SHALL ne dépendre que de la **définition** du tableau (types de cases, textes fixes, libellés d'options, unités, bornes d'échelle) et de la taille de police du système, **jamais** des valeurs saisies à la réalisation ni de l'état d'interaction : saisir du texte, cocher une option, survoler, glisser ou donner le focus à une case **ne change aucune largeur de colonne**.
> 42e. L'**en-tête d'actions** d'une case qui a le focus (R2.40) SHALL **ne pas compter** dans le calcul des largeurs. Il SHALL tenir dans la largeur de la case (le plancher de 120 px est dimensionné pour la poignée, Modifier et Dupliquer) ; en cas de place insuffisante, le libellé du type est tronqué en premier.
> 42f. Les largeurs SHALL être **recalculées immédiatement** quand la largeur disponible change (redimensionnement de la fenêtre, rotation de la tablette, palette qui passe de permanente à tiroir, R2.20) ou quand la définition change (insertion, suppression, déplacement, échange ou modification d'une case, changement de dimensions). Le défilement horizontal SHALL être conservé tant que le tableau reste en régime de défilement, et revenir à zéro sinon. Un bloc titré parent réduit *L* de son retrait : la règle ne change pas.
> 42g. Dans le **PDF**, la même répartition SHALL s'appliquer avec *L* = largeur utile de la page. WHEN Σm > *L* THEN, faute de défilement, toutes les colonnes SHALL être **réduites au prorata de *m*** jusqu'à tenir dans *L*, quitte à passer sous leur minimum (les contenus passent alors à la ligne ou sont tronqués).
> 42h. **Hors périmètre de cette version** : réglage manuel d'une largeur de colonne (poignée de redimensionnement) et mémorisation de largeurs dans le modèle. Aucune donnée de largeur n'est donc ajoutée au JSON du tableau : pas de changement de version de `TemplateDefinition`, pas de migration.
>
> **Bloc colonnes (étape 6.6b) — mise en page**
>
> 43. The **bloc colonnes** SHALL être un bloc de **mise en forme uniquement** : il n'a **aucun attribut** tant qu'il n'a pas de titre. **Avec un titre**, il porte les attributs **désactivé** et **invisible PDF** (comme un bloc titré : ils s'appliquent à tout son contenu ; bascule dans l'en-tête d'actions, icône de rappel, bascule à la réalisation), jamais mémo ni suivi. Sans titre, ni bascule ni icône ; les attributs enregistrés sont conservés si le titre est retiré, puis retrouvés s'il revient. Il porte un **titre facultatif** (comme le tableau, R2.34), saisi dans son formulaire et affiché au-dessus des colonnes s'il est renseigné (aucune ligne de titre sinon). Il dispose son contenu en **2 à 4 colonnes** (défaut : 2) de **largeurs égales**.
> 44. The **colonne** SHALL contenir une **liste ordonnée** de **champs de saisie (tous types)**, de **textes fixes** et de **blocs titrés** (qui comptent dans la profondeur d'imbrication, R2.7) ; elle SHALL **ne pas** contenir de tableau ni de bloc colonnes. Chaque champ garde son **libellé et ses attributs propres** (contrairement à une case de tableau, R2.37). Une colonne peut rester vide.
> 45. The **bloc colonnes** SHALL pouvoir être placé en **section** ou dans un **bloc titré**, mais **pas** dans une case de tableau ni dans un autre bloc colonnes. Il compte pour **un niveau** de blocs dans la limite de profondeur (R2.7).
> 46. The **nombre de colonnes** SHALL se régler dans le formulaire modal du bloc (2, 3 ou 4). WHEN la réduction retire des colonnes non vides THEN leurs éléments SHALL être **reportés, dans l'ordre, à la fin de la dernière colonne conservée** (aucune perte, aucune confirmation) ; l'augmentation ajoute des colonnes vides.
> 47. The glisser-déposer (R2.17–R2.18) SHALL admettre comme destination **chaque colonne** — entre deux éléments, en fin de colonne et dans une colonne vide —, avec le même indicateur d'insertion. Un dépôt invalide (bloc dans une colonne, bloc colonnes dans une colonne, profondeur max dépassée) SHALL être refusé visuellement.
> 48. WHEN une **colonne** est sélectionnée (clic sur sa zone vide ou son en-tête de colonne) THEN un clic sur une entrée de la palette SHALL insérer l'élément **en fin de cette colonne** (si admis, sinon message explicite) ; même règle de sélection que R2.39 (exclusive du focus, levée par changement de section / clic ailleurs / insertion). Sans colonne sélectionnée, R2.16 s'applique.
> 49. The **focus** d'un bloc colonnes SHALL afficher un en-tête d'actions réduit : type, **Modifier** (nombre de colonnes), **Dupliquer** (copie de tout le contenu, uuid neufs), **Supprimer** (confirmation s'il n'est pas vide) et la poignée de glisser-déposer. Le contour de focus entoure l'ensemble des colonnes ; des filets verticaux discrets séparent les colonnes dans l'éditeur.
> 50. WHEN la largeur disponible est **insuffisante** (< 600 px pour la zone du bloc) THEN les colonnes SHALL s'**empiler** verticalement (de la première à la dernière) ; l'**ordre de lecture** est toujours colonne 1, colonne 2, etc. Cette règle vaut pour l'éditeur et la réalisation ; le **PDF** conserve les colonnes côte à côte.
> 51. WHEN un ancêtre (bloc titré) est **désactivé** ou **invisible PDF** THEN ces attributs SHALL s'appliquer aux éléments du bloc colonnes comme à tout descendant (R2.9) ; le bloc colonnes lui-même est transparent (il ne porte rien).
>
> **Import de sections (R2.14, R2.31, R8.1–R8.3) — un même assistant, deux contextes**
>
> 52. The import de sections SHALL se faire **de librairie à librairie** (d'un **autre modèle** existant vers le modèle ou le bilan en cours), **jamais** depuis un fichier d'échange (l'import de fichier relève de #6b). L'assistant SHALL être **le même** dans l'éditeur de modèle (R2.14/R2.31) et à la réalisation d'un bilan (R8.1).
> 53. The assistant SHALL se dérouler en **deux étapes** dans un dialogue modal : (a) **choix du modèle source** — liste de tous les modèles **sauf le modèle courant** (dans l'éditeur), avec **recherche par titre** (`AppSearchField`) ; (b) **choix des sections** — liste des sections du modèle choisi (par **titre**), chacune avec une **case à cocher** (sélection multiple) et un bouton **« Aperçu »**. Un bouton **Retour** revient au choix du modèle (recherche conservée).
> 54. WHEN le kiné active **« Aperçu »** sur une section THEN le système SHALL afficher son **contenu en lecture seule** — même rendu que l'éditeur **sans focus ni possibilité de modifier** les champs (aperçu réel des blocs, tableaux, colonnes et champs) — avec deux actions : **Ajouter cette section** (qui **coche la case** de cette section dans l'étape précédente et revient à la liste) et **Retour** (revient à la liste sans cocher). L'aperçu ne modifie jamais le brouillon.
> 55. WHEN le kiné valide l'assistant avec au moins une section cochée THEN les sections retenues SHALL être **ajoutées à la fin** du modèle (ou du bilan) **en conservant leur ordre dans le modèle d'origine** ; la **première section importée** devient la section active. Valider sans aucune section cochée, fermer ou annuler n'applique **rien** (aucune modification du brouillon / du bilan).
> 56. The chaque section importée SHALL être une **copie indépendante à `uuid` neufs** (section, blocs, tableaux, colonnes et champs) : aucune liaison avec le modèle source ; une modification ultérieure de celui-ci n'affecte pas le modèle / bilan courant (même règle que la duplication, R2.10).
> 57. The **références** d'un champ importé — `scoreUuid` (score) et `fondUuid` (body chart) — SHALL être **conservées telles quelles** : l'import étant interne à une même base, le score et le fond existent déjà et ne sont **ni copiés ni dupliqués** ; le champ importé pointe vers le **même** score / fond que l'original. *(À la réalisation, le gel au snapshot s'applique ensuite normalement — score figé par lignée, fond surchargeable — §9.4.)*
> 58. The **profondeur d'imbrication** d'une section importée est **déjà valide** (≤ 4 niveaux, R2.7, garanti par le modèle source) : aucune transformation ni troncature n'est nécessaire. Un **titre en double** avec une section déjà présente SHALL être **conservé tel quel** (les sections sont identifiées par `uuid`, pas par titre ; aucun renommage automatique).
> 59. In the **réalisation** (R8.1–R8.3), the même assistant SHALL produire des sections **intégrées au snapshot figé** du bilan : chaque champ importé **naît en lignée** (`ligneeUuid` neuf, §2.1) exactement comme à l'instanciation d'un template, et un **score** y est **figé par lignée** (copie de la définition courante, §9.4). Les sections importées à la réalisation SHALL être **réordonnables** avec les autres (R8.3). *(Dans l'éditeur de modèle, il n'y a pas de lignée : on copie la structure, R2.56.)*

### Requirement 3 — Types de champs et leur configuration

**User story:** En tant que kiné, je veux disposer de champs variés et précisément configurables, afin de saisir fidèlement les données cliniques.

#### Acceptance Criteria

1. The **texte court** SHALL être une saisie mono-ligne.
2. The **texte long** SHALL être une saisie multiligne. Le modèle règle sa taille : **nombre de lignes** (2 à 20) ; sans réglage, 2 lignes extensibles jusqu'à 4 (comportement d'origine). À taille fixe, le défilement reste actif au-delà ; avec l'option **auto-grandissement**, le champ part de ce nombre de lignes et s'étend sans défiler au fil de la saisie.
3. The **mesure** SHALL accepter un nombre réel ET porter une **unité fixée dans le template**.
4. The **photo** SHALL permettre d'attacher **un maximum de 4 images** par champ (capturées ou importées), stockées chiffrées.
5. The **vidéo** SHALL permettre d'attacher une vidéo courte, stockée chiffrée, ET SHALL être **non exportable en PDF**. *(Précision de réalisation : sous Windows, le champ vidéo SHALL être **non renseignable** à la réalisation — aucune compression disponible sur cette plateforme. Le champ reste visible et indique qu'il n'est pas disponible sur ce système ; le modèle reste éditable.)*
6. The **cases à cocher** (choix multiple) SHALL permettre, en option, un **champ texte court de précision par case** — option activée **globalement** pour le champ dans le modèle (un seul réglage), la précision étant ensuite saisie **pour chaque option cochée** à la réalisation.
7. The **bouton radio** (choix unique) SHALL permettre, en option, un **champ texte court de précision global**.
7b. The **mesure** SHALL permettre, en option, un **champ de précision** (texte court sous la valeur, ex. « au repos »), activé globalement dans le modèle. La valeur et la précision sont indépendantes (effacer l'une conserve l'autre) ; la précision figure dans le PDF à la suite de la valeur.
7c. The **texte court** et le **texte long** SHALL proposer, en option, une **aide à la saisie rapide** : une liste de textes saisie dans le formulaire du champ (ajout, suppression, réordonnancement par poignée, comme les options d'un choix ; lignes vides ignorées ; sans aucun texte, l'option n'est pas enregistrée). À la réalisation, tant que le champ a le focus, un **volet repliable** s'affiche **sous le champ** avec un bouton par texte. Un clic SHALL insérer le texte **à l'endroit du curseur** (la sélection est remplacée), placer le curseur **à la fin du texte inséré** et laisser le focus dans le champ. Une **espace** est ajoutée automatiquement entre le texte précédent et le texte inséré, sauf si l'un des deux côtés est déjà un blanc, après une ouvrante ou une apostrophe, ou avant une ponctuation sans espace avant (. , ) …) ; si la saisie reprend **au clavier** juste après un bouton, la même règle s'applique à la première frappe. Les : ; ! ? sont précédés d'une espace (usage français).
8. The **liste déroulante** (choix unique) SHALL permettre, en option, l'**édition du texte** choisi (texte court pré-rempli par le modèle).
9. The **échelle** (seekbar) SHALL être personnalisable : unité, minimum, maximum, pas, et **plages de couleur** — détail aux critères 12 à 24 ci-dessous.
10. The **body chart** SHALL afficher une image de fond (choisie dans la librairie de fonds) ET permettre de l'**annoter** à la réalisation, l'annotation étant conservée comme **calque séparé** — détail aux critères 35 à 46 ci-dessous (outils : crayon, tampons, gomme, annuler, rétablir).
11. The **score** SHALL être un champ référençant une définition de la librairie de scores (Requirement 4).

> **Échelle (étape 6.6c) — paramètres, plages de couleur, saisie**
>
> 12. The **échelle** SHALL porter : **unité** (optionnelle), **minimum**, **maximum** et **pas** (nombres réels), par défaut **0 à 10, pas 1**, sans unité. Règles de validité : `minimum < maximum`, `pas > 0`, `(maximum − minimum)` **multiple entier du pas**, au plus **100 intervalles** (`(max − min) / pas ≤ 100`). Un réglage invalide bloque l'enregistrement du champ avec un message explicite.
> 13. The **échelle** SHALL pouvoir être définie **sans aucune plage de couleur** (piste neutre) : c'est le cas par défaut d'un champ nouvellement inséré.
> 14. The **plages de couleur** SHALL être **contiguës** et couvrir **tout l'intervalle minimum–maximum** dès qu'il en existe au moins une : la première commence au minimum, la dernière finit au maximum, chaque plage commence là où la précédente s'arrête. La plage `i` couvre `[début_i ; début_{i+1}[`, la dernière incluant le maximum. L'éditeur ne manipule donc que les **points de coupure** (valeurs de la grille `minimum + k × pas`, strictement comprises entre minimum et maximum, strictement croissantes), pas des bornes libres.
> 15. The **nombre de plages** SHALL être limité à **5**. Chaque plage porte une **couleur** de la palette partagée des tags (`AppColors.palette`, 12 couleurs Material teinte 500 — même palette et même sélecteur que les tags et les plages de score) et un **libellé court facultatif** (ex. « Léger », « Sévère »).
> 16. WHEN le kiné ajoute une plage THEN le système SHALL découper la dernière plage en créant un point de coupure par défaut (milieu de la plage, aligné sur la grille), modifiable ensuite. WHEN il supprime une plage THEN elle SHALL fusionner dans la plage précédente (la suivante si c'est la première), sans trou. Supprimer la dernière plage restante revient à l'échelle sans couleur (R3.13).
> 17. WHEN la modification du minimum, du maximum ou du pas rend un point de coupure invalide (hors intervalle ou hors grille) THEN il SHALL être **recalé sur la valeur de grille la plus proche** ; s'il devient confondu avec un autre ou avec une borne, la plage correspondante SHALL être supprimée. Une **confirmation** SHALL être demandée, indiquant le nombre de plages supprimées, lorsque cela en retire.
> 18. The **saisie à la réalisation** SHALL proposer : un **curseur** à pas discrets (glisser ou toucher la piste), des boutons **− / +** qui ajustent la valeur d'un pas (bornée au minimum et au maximum), et une **saisie numérique au clavier** (touchez la valeur affichée). Une valeur saisie au clavier est **arrondie au pas le plus proche** et bornée à `[min ; max]`.
> 19. The **valeur** SHALL toujours être **affichée en numérique, en grand, avec son unité**, au-dessus du curseur (ou dans la case en l'absence de libellé, R2.37). WHEN aucune valeur n'est renseignée THEN elle SHALL s'afficher « — » et la **poignée** du curseur SHALL être **absente** (« non renseigné » ≠ 0). Le premier toucher de la piste, ou le premier appui sur **−** ou **+**, renseigne la valeur (touche piste : position touchée ; − ou + : **minimum**).
> 20. WHEN une valeur est renseignée THEN un petit bouton **croix** à côté de la valeur SHALL permettre de l'**effacer** (retour à « non renseigné »). Le bouton n'existe pas tant que rien n'est renseigné.
> 21. WHEN des plages sont définies THEN la **piste** SHALL être colorée par plage, ET la **poignée** et la **valeur numérique** SHALL prendre la couleur de la **plage contenant la valeur**, ET le **libellé de plage** (s'il existe) SHALL s'afficher sous la valeur. La couleur ne SHALL jamais être la seule porteuse de l'information (valeur et libellé restent lisibles en texte).
> 22. The **contraste** SHALL être garanti : pour le **texte de la valeur**, si la couleur de la plage offre un rapport de contraste inférieur à **3:1** avec le fond (thème clair ou sombre), elle SHALL être **assombrie (thème clair) ou éclaircie (thème sombre)** jusqu'à atteindre 3:1 ; la **poignée** SHALL porter un contour contrastant avec la piste et le fond. Les couleurs de la piste restent celles de la palette.
> 23. The **graduations** SHALL s'afficher sous la piste quand l'échelle compte **20 intervalles ou moins**, avec les **repères minimum et maximum** (et unité) aux extrémités. L'échelle se lit toujours de gauche à droite (pas d'inversion).
> 24. The **largeur minimale** du curseur SHALL être de **160 px** ; dans une case de tableau ou une colonne étroite (R2.42, R2.50), la disposition suit les règles de ces critères (défilement du tableau, empilement des colonnes). *(R2.36 : l'échelle est admise en case de tableau.)*
> 24b. The **échelle** SHALL pouvoir porter, en option, un **champ de précision** (texte court) affiché **sous** le curseur, activé globalement dans le modèle (même principe que la précision du choix unique, R3.7). En l'**absence de plage**, la piste SHALL rester visible en **gris moyen** (R3.13).
> 25. The **éditeur de modèle** SHALL afficher l'échelle en **aperçu réel non interactif** : piste colorée par plage, graduations, repères min / max, valeur « — » et poignée absente. L'attribut **suivi** reste applicable à l'échelle (valeur chiffrée unique, R6.6, `valeurNum`) : la **courbe** de suivi colore chaque point selon la plage de sa valeur (lisibilité à vérifier à l'usage).
> 26. The **PDF** (R10.4) SHALL rendre l'échelle : valeur et unité, **barre colorée** par plage avec un **repère** à la position de la valeur, et le libellé de plage s'il existe ; texte de la valeur avec la même règle de contraste sur fond blanc (R3.22). Une échelle non renseignée s'imprime « — ».

> **Score (étape 6.6d) — sélection, libellé, affichage**
>
> 27. The **sélecteur de score** SHALL être un dialogue modal listant les scores de la librairie avec une **recherche par nom** (`AppSearchField`, comme les autres librairies). La liste vide (aucun score) ou sans résultat SHALL être signalée clairement ; le sélecteur ne permet pas de créer un score.
> 28. WHEN le kiné **touche une ligne** de la liste THEN le sélecteur SHALL **sélectionner directement** ce score (confirme, ferme le sélecteur), sans étape d'aperçu. Chaque ligne SHALL porter un **bouton « Aperçu »** qui ouvre le score tel qu'à la réalisation (questions, textes, résultats calculés en direct, interprétation — rien n'est enregistré) ; depuis l'aperçu, deux actions : **Choisir ce score** (confirme, ferme) ou **Retour à la recherche** (revient à la liste, recherche conservée). Fermer ou annuler le dialogue sans confirmer n'applique rien (annule l'insertion à l'ajout, R2.19 ; conserve le score actuel à la modification).
> 29. The **champ score** SHALL référencer un score par son `uuid` (`scoreUuid`) et porter un **libellé** : par défaut le **nom du score** au moment du choix. Le libellé est **modifiable** (formulaire Modifier, comme les autres champs) et **ne suit pas** les renommages ultérieurs du score dans la librairie. Il est affiché au-dessus de la zone du score (R2.26).
> 30. WHEN le kiné modifie un champ score THEN le formulaire SHALL permettre de **changer de score** (même sélecteur en deux temps, R3.27–R3.28) en plus du libellé et des attributs. Le changement conserve l'`uuid` local du champ et ses attributs ; le **libellé est remplacé par le nom du nouveau score uniquement s'il était resté égal au nom de l'ancien** (libellé non personnalisé), sinon il est conservé.
> 31. The **score** SHALL se réaliser dans un **dialogue modal** ouvert par un bouton **Réaliser** (les questions et textes du score ne s'affichent jamais dans la page du bilan ni dans l'éditeur). Dans la page, le champ ne montre que le **résultat** : la liste des **résultats** du score (nom et valeur calculée, « — » tant que non réalisé) puis l'**interprétation** (texte et couleur) et, à la réalisation, le commentaire libre (R4.6).
> 32. Dans l'**éditeur de modèle**, le champ score SHALL s'afficher en **aperçu non interactif, à l'exception du bouton Réaliser** (R2.10) : libellé, bouton **Réaliser**, résultats du score avec la valeur « — » et zone d'interprétation vide. Le bouton **Réaliser** y reste **actif** : il ouvre le **même dialogue modal que la réalisation**, en mode **aperçu** (le score est utilisable pour essayer ses questions, résultats et interprétation en direct, **rien n'est enregistré** — ni dans le modèle, ni ailleurs ; la fermeture abandonne la saisie), et la zone de résultats de la page **ne change pas**. Le champ reflète la **définition actuelle** du score de la librairie (R4.7 : toute modification du score est propagée aux modèles qui le référencent).
> 33. IF le score référencé est **introuvable** (supprimé après import, synchronisation ou altération) THEN le champ SHALL afficher un état explicite « Score introuvable » (sans planter), l'enregistrement du modèle SHALL avertir du champ incomplet (R2.10) et le formulaire SHALL proposer de **choisir un autre score**. *(La suppression d'un score référencé reste refusée dans l'application, R4 / design §3.1.)*
> 34. The **champ score** SHALL être admis **en section, dans un bloc titré et dans une colonne** (R2.44) ; il est **refusé en case de tableau** (R2.36). Ses attributs sont ceux d'un champ : désactivé, invisible PDF, mémo, **suivi** (tableau d'historique sans courbe, R6.6).

> **Body chart (étape 6.6e) — sélection, libellé, affichage, annotation**
>
> 35. The **sélecteur de fond** SHALL être un dialogue modal affichant une **grille de miniatures** des fonds **non masqués** de la librairie (R5.3), avec une **recherche par nom**. **Toucher une miniature choisit le fond immédiatement** (pas d'étape d'aperçu ni de confirmation). La librairie vide ou sans résultat est signalée clairement ; le sélecteur ne permet ni d'importer ni de créer un fond. Fermer sans choisir annule l'insertion (R2.19) ou conserve le fond actuel (modification).
> 36. The **champ body chart** SHALL référencer un fond par son `uuid` (`fondUuid`, **fond par défaut proposé par le modèle**, R5.3) et porter un **libellé** : par défaut le **nom du fond** au moment du choix, **modifiable** et **sans suivi** des renommages ultérieurs du fond (même règle que le score, R3.29).
> 37. WHEN le kiné modifie un champ body chart dans le modèle THEN le formulaire SHALL permettre de **changer de fond** (même sélecteur, R3.35), en plus du libellé et des attributs. Le libellé est remplacé par le nom du nouveau fond **uniquement s'il était resté égal au nom de l'ancien** (R3.30). Le champ conserve son `uuid` local et ses attributs.
> 38. WHEN le bilan est **réalisé** THEN le fond SHALL pouvoir être **changé par bilan** (R3.10, design §9.4 : le fond du modèle n'est qu'un défaut). Le changement de fond en réalisation se fait **depuis le dialogue d'annotation** (R3.47), via le même sélecteur de fond (R3.35) — **pas** depuis la page. WHEN le champ porte déjà des **annotations** THEN le changement SHALL demander une **confirmation** (« les annotations seront supprimées ») ; accepté, le fond change et le calque est vidé ; refusé, rien ne change.
> 39. The **affichage dans la page** (éditeur et réalisation) SHALL montrer le **libellé**, le **fond** (image entière, ratio conservé, à la largeur disponible, hauteur plafonnée à **320 px**), le **calque d'annotation superposé** s'il existe, et un bouton **Annoter**. Dans une **colonne étroite**, la largeur minimale du fond est de **160 px** (R2.50 : empilement sous le seuil). L'image n'est jamais déformée ni recadrée.
> 40. Dans l'**éditeur de modèle**, le champ body chart SHALL s'afficher **comme à la réalisation** (R3.39) mais **sans calque** (un modèle ne porte aucune annotation) et avec le bouton **Annoter inactif** (grisé, sans action).
> 41. The **annotation** SHALL se faire dans un **dialogue modal plein écran** ouvert par **Annoter** (réalisation uniquement), affichant le fond entier et le calque en cours. La page n'est mise à jour qu'à la **validation** ; **Annuler** ferme sans modifier le calque (confirmation s'il y a des modifications non validées).
> 42. The **outils d'annotation** SHALL être : **crayon** (trait libre), **tampons** (symbole placé d'un toucher), **gomme**, **annuler** et **rétablir**. Le crayon et les tampons utilisent une **palette de couleurs réduite** dont le contenu — ainsi que la **liste des tampons** et les **épaisseurs** du crayon — est **à définir ultérieurement** (point ouvert, R3.46). La **gomme** supprime l'**objet entier** (trait ou tampon) touché ; **annuler** retire la dernière action (tracé, tampon ou effacement) et **rétablir** la réapplique (**rétablir** est invalidé par toute nouvelle action).
> 43. The **calque d'annotation** SHALL être **vectoriel** (liste d'objets : traits avec points, couleur et épaisseur ; tampons avec type, position et taille), exprimé en **coordonnées relatives au fond** (0–1) pour rester aligné quelle que soit la taille d'affichage, **séparé de l'image** et **stocké chiffré** (données de santé, design §9.4 / §9.5). Le fond lui-même n'est jamais modifié.
> 44. IF le fond référencé est **introuvable** (cas qui ne doit pas se produire : un fond référencé est seulement masqué, jamais supprimé, R5.4) THEN le champ SHALL afficher un **état d'erreur discret** « Fond introuvable » sans planter, et le formulaire SHALL permettre de choisir un autre fond. Aucun traitement dédié au-delà (pas d'avertissement de sauvegarde spécifique).
> 45. The **champ body chart** SHALL être admis **en section, dans un bloc titré et dans une colonne** (R2.44) ; il est **refusé en case de tableau** (R2.36). Attributs : **désactivé, invisible PDF, mémo** ; pas de **suivi** (valeur non chiffrée, R6.6).
> 46. The **PDF** (R10.4) SHALL aplatir le fond et le calque d'annotation en **une image**. *(Ancien point ouvert sur la palette / les tampons / les épaisseurs : tranché aux critères R3.47–R3.53.)*
>
> **Réalisation du body chart — dialogue d'annotation (#7 — R3.41–R3.43)**
>
> 47. The **dialogue d'annotation** SHALL être un modal **très grand** (quasi plein écran) présentant : le **fond au centre** (ratio conservé, zone de dessin maximisée), une **barre supérieure** (titre, sélecteur de **taille**, bouton **Changer de fond**, **Tout effacer**, **Valider**, **Annuler**) et une **barre latérale droite** (sélection d'outil et de couleur). Il s'ouvre par **Annoter** (réalisation uniquement, R3.40 : inactif dans l'éditeur).
> 48. The **outils** SHALL être : **crayon**, **tampon**, **gomme**, **annuler**, **rétablir**. Un seul outil de tracé est actif à la fois (crayon ou tampon ou gomme) ; **annuler** / **rétablir** sont des actions (R3.52).
> 49. The **palette de couleurs** SHALL être **réduite à 6 couleurs** présentées en **un bouton par couleur sur la barre latérale droite** : **rouge, bleu, jaune, vert, marron, gris foncé**. La couleur par défaut est le **rouge**. La couleur choisie s'applique au **crayon** et aux **tampons** (pas à la gomme). *(En v1, jaune et gris foncé sont approchés par la palette existante — design §9.6.6 ; affinables ensuite.)*
> 50. The **taille** SHALL se régler par un **bouton segmenté à 3 crans** (**petit / moyen / grand**) dans la **barre supérieure**, **commun** au crayon (épaisseur du trait) et au tampon (taille du symbole). Défaut : **moyen**.
> 51. The **tampons** SHALL être **6 symboles fixes** (sans rotation libre) : **croix**, **plus**, **rond**, **triangle**, **flèche diagonale (pointe vers le bas)** et son **miroir** (flèche diagonale inverse, pointe vers le bas). WHEN le kiné touche la zone de dessin avec l'outil tampon THEN le symbole SHALL être posé **centré sur le point touché**, à la **taille** (R3.50) et la **couleur** (R3.49) courantes.
> 52. The **gomme** SHALL supprimer l'**objet entier** (trait ou tampon) le plus proche du toucher, dans un **rayon de tolérance** ; l'objet visé SHALL être **surligné** au survol avant suppression. **Annuler** retire la dernière action (tracé, tampon ou effacement) et **rétablir** la réapplique ; **rétablir** est **invalidé par toute nouvelle action** (deux piles). **Tout effacer** vide le calque après **confirmation** (et reste annulable).
> 53. The dialogue SHALL permettre un **zoom simple par geste** (pincer pour zoomer, deux doigts pour déplacer) ; le **tracé** se fait à **un doigt**. Le zoom est **purement visuel** : les objets restent en **coordonnées relatives au fond** (0–1, R3.43), inchangées par le zoom. **Valider** applique le calque à la valeur du bilan (R3.43, chiffré) ; **Annuler** ferme sans l'appliquer, avec **confirmation** s'il y a des modifications non validées (R3.41).
>
> 54. **Réalisation du score : interprétation et commentaire** (précise R3.31, R4.6, R4.13). Dans la **page** du bilan, l'**interprétation** proposée SHALL être **modifiable** par le kiné (texte ; la couleur de la proposition est conservée), avec une action **Rétablir la proposition** une fois modifiée, et le **commentaire libre** SHALL se saisir sous elle. Ni l'un ni l'autre ne se trouve dans le dialogue **Réaliser**, dont chaque réponse est enregistrée au fil de l'eau (R7.12).

### Requirement 4 — Librairie de scores et moteur de formules

**User story:** En tant que kiné, je veux définir des scores calculés réutilisables, afin d'automatiser des cotations cliniques et leur interprétation.

#### Acceptance Criteria

1. WHEN le kiné crée un score THEN le système SHALL permettre d'y définir des **sous-champs valués** : mesures, cases à cocher (chaque case porte une **valeur**), boutons radio (chaque option porte une **valeur**).
2. WHEN le kiné définit la formule THEN le système SHALL permettre une **expression** référençant les sous-champs et combinant les opérateurs/fonctions : `+`, `-`, `*`, `/`, `MOD`, `IF`, `MIN`, `MAX`.
3. WHEN les sous-champs sont saisis à la réalisation THEN le système SHALL **évaluer la formule** et produire la **valeur numérique** du score.
4. WHEN le kiné définit l'interprétation THEN le système SHALL permettre une liste de **plages contiguës sans trou** couvrant l'étendue des valeurs possibles, chaque plage portant un **texte d'interprétation** et une **couleur optionnelle**.
5. WHEN la valeur d'un score est calculée THEN le système SHALL afficher automatiquement le **texte d'interprétation** de la plage correspondante (avec sa couleur le cas échéant).
6. WHEN un score est réalisé THEN le système SHALL permettre au kiné d'ajouter un **commentaire libre à la suite** du score (surcharge/complément de l'interprétation).
7. WHEN un score est référencé par plusieurs templates AND le kiné modifie la définition du score THEN la modification SHALL être **propagée à tous les templates** qui l'intègrent.
8. WHEN un score est utilisé dans un **bilan réalisé** THEN la définition du score (sous-champs, formule, plages) SHALL être **figée dans le snapshot** du bilan (une modification ultérieure du score ne modifie pas les bilans réalisés).
9. IF une formule est invalide (syntaxe, référence inconnue, division par zéro à l'évaluation) THEN le système SHALL le signaler sans planter (erreur à l'édition ; valeur non calculée signalée à la réalisation).

> **Amendement (tâche #5 — conception de l'éditeur de score).** Précise R4.2–R4.5 :
>
> 10. The score SHALL être un **formulaire ordonné** d'éléments : questions valuées (`q…` : mesure, cases à cocher, choix unique), **textes statiques** (consignes, sans valeur) et **résultats de score** (`r…`).
> 11. The score SHALL pouvoir comporter **plusieurs résultats**, chacun avec sa **formule** ; une formule SHALL pouvoir référencer des questions et **d'autres résultats** (quel que soit leur ordre), les **références circulaires** étant signalées comme une erreur.
> 12. The score SHALL porter **une seule interprétation**, en mode **simple** (plages contiguës sur **un** résultat choisi — R4.4) ou **avancé** (règles ordonnées dont la condition est une formule booléenne : la **première vraie** l'emporte). Les deux jeux de règles SHALL être conservés lors d'un changement de mode.
> 13. WHEN un score est réalisé THEN l'interprétation proposée SHALL rester **modifiable par le kiné** (complète R4.6).
> 14. WHEN une question n'est pas renseignée THEN elle SHALL valoir **0** (elle peut être sans objet).

### Requirement 5 — Librairie de fonds de body chart

**User story:** En tant que kiné, je veux gérer une bibliothèque d'images de fond pour les body charts, afin d'annoter sur des schémas adaptés.

#### Acceptance Criteria

1. The système SHALL fournir une **bibliothèque de fonds prédéfinis**.
2. WHEN le kiné le souhaite THEN le système SHALL permettre d'**ajouter ses propres images de fond**, stockées **non chiffrées** (un fond est un schéma générique, jamais une photo patient — cf. design §9.3 et §9.5).
3. WHEN un champ body chart est configuré dans un template THEN le système SHALL permettre de choisir le fond parmi la bibliothèque.
4. WHEN un fond est supprimé de la bibliothèque THEN les bilans déjà réalisés l'ayant utilisé SHALL rester inchangés (fond figé dans le snapshot).

### Requirement 6 — Attributs de champ (désactivé / invisible PDF / mémo / suivi)

**User story:** En tant que kiné, je veux contrôler le comportement de chaque champ à la réalisation, afin d'adapter l'affichage, l'export et le suivi.

#### Acceptance Criteria

1. The chaque champ et chaque bloc SHALL porter quatre attributs : **désactivé**, **invisible à l'export PDF**, **mémo**, **suivi**. *Précision (retour d'essai 6.x, à reprendre en respécification)* : seuls les attributs **applicables** sont portés — **bloc titré** : désactivé et invisible PDF uniquement (mémo et suivi concernent une valeur, pas un conteneur ; un ancien `memo` / `suivi` posé sur un bloc est ignoré à la lecture) ; **tableau** : désactivé, invisible PDF, mémo ; **texte fixe** : invisible PDF ; **champ** : les quatre, `suivi` réservé aux valeurs chiffrées (R6.6). *Mémo d'un tableau* : un tableau n'ayant pas de valeur propre, son attribut **mémo** s'applique à **chacun des champs de ses cases** (sans effet s'il ne contient aucun champ).
2. WHEN un template définit la valeur par défaut d'un attribut THEN cette valeur SHALL être **héritée** par le bilan réalisé, ET SHALL rester **modifiable** à la réalisation.
3. WHEN un champ/bloc est **désactivé** à la réalisation THEN il SHALL se replier et se griser, ET SHALL ne pas apparaître à l'export PDF.
4. WHEN un champ est **invisible à l'export PDF** THEN il SHALL rester renseignable et visible dans l'app, mais SHALL être exclu du PDF.
5. WHEN un champ/bloc est marqué **mémo** THEN il SHALL être signalé comme épinglé pour l'onglet Mémo du traitement (la construction de l'onglet Mémo relève de la Phase 2c ; ici seule la métadonnée est posée).
6. The attribut **suivi** SHALL n'être applicable qu'aux champs à **valeur chiffrée** (mesure, score). Un **score** (plusieurs résultats, R4.11) est suivi par un **tableau d'historique** (tous ses résultats + l'interprétation retenue), **sans courbe** ; seules les valeurs chiffrées uniques (mesure, échelle) donnent une courbe.
7. WHEN un champ chiffré est marqué **suivi** THEN sa valeur SHALL être **historisée** (Requirement 9).

### Requirement 7 — Réalisation d'un bilan

**User story:** En tant que kiné, je veux réaliser un bilan dans un traitement à partir d'un template, afin de documenter l'état du patient.

#### Acceptance Criteria

1. WHEN le kiné crée un bilan dans un traitement THEN le système SHALL exiger le choix d'un **template** de départ ET créer un **snapshot** de sa structure.
2. WHEN un bilan est créé THEN le système SHALL lui attribuer un **titre par défaut**, **éditable** par le kiné : « **[NOM DU MODÈLE] - Initial** » pour un bilan créé depuis un modèle, « **[NOM DU MODÈLE] - Suivi** » pour un bilan dérivé d'un bilan précédent (R8.4). Le titre ne reprend ni le mot « Bilan » (déjà dans le nom du modèle) ni la date (affichée à part).
3. WHEN un bilan est créé THEN le système SHALL fixer sa **date** automatiquement à la date du jour, **modifiable** par le kiné (antidatage possible).
4. WHEN un bilan est créé THEN son **statut** initial SHALL être **« À compléter »**.
5. The statut d'un bilan SHALL être l'une des valeurs : **À compléter**, **À finaliser**, **À envoyer**, **À jour**, ET SHALL être modifiable **manuellement** par le kiné (aucune transition automatique en v1).
6. WHEN le kiné réalise un bilan THEN le système SHALL permettre la saisie de tous les types de champs (Requirement 3) selon leur configuration.
7. The bilan réalisé SHALL rester **modifiable** à tout moment (pas de verrouillage).
8. WHEN le kiné applique des **tags** à un bilan THEN le système SHALL les gérer sur le même principe que les tags de traitement, mais via une **librairie de tags de bilan distincte**.
9. WHEN plusieurs bilans existent dans un traitement THEN le système SHALL tous les lister (titre, date, statut, tags) dans l'onglet Bilans du traitement.
10. WHEN le kiné réalise un bilan THEN les **sections** SHALL s'afficher **une à la fois** via le **même navigateur de sections** que l'éditeur de modèle (onglets ou rail latéral, selon la présentation retenue — R2.12), avec les boutons **Section précédente / suivante** en haut et en bas de page (R2.22). Les sections ajoutées en enrichissement (R8.1) apparaissent comme de nouveaux onglets, **réordonnables** (R8.3). Le PDF, lui, enchaîne les sections (R10.3).

> **Précisions de réalisation (décisions du 7 novembre)**
>
> 12. The **enregistrement** d'un bilan réalisé SHALL être **automatique, au fil de l'eau** : chaque modification est enregistrée sans bouton Sauvegarder.
> 13. The **valeur d'un champ marqué suivi** SHALL être datée de la **date du bilan** dans lequel elle est saisie, même si elle est modifiée ensuite. WHEN la date du bilan est modifiée THEN les dates de ses valeurs suivi SHALL suivre cette nouvelle date.
> 14. The **quatre attributs** (désactivé, invisible PDF, mémo, suivi) SHALL pouvoir être modifiés **à la réalisation**, pour chaque élément, dans les limites des attributs applicables (R6.1, R2.27).
> 15. **Affichage au repos** : le principe de rappel de R2.30 SHALL être conservé, à savoir des icônes grisées des attributs actifs, placées à la fin du libellé de l'élément (champ, bloc, tableau).
> 16. **Affichage au survol ou au focus** : à la place du rappel, l'ensemble des boutons d'attributs applicables SHALL s'afficher, identiques à ceux de l'éditeur (bascules outline / pleine, R2.27).
> 17. **Désactivé prioritaire** : l'état désactivé SHALL primer sur les autres attributs. Un élément désactivé SHALL n'afficher que son libellé (ou son type, à défaut) suivi du bouton **désactivé**, sélectionné selon la même règle que ci-dessus. Les autres attributs SHALL être masqués mais conservés, et réapparaître à la réactivation.
> 18. **Invisible PDF** n'a aucun effet à l'écran pendant la réalisation ; il ne joue que sur l'export PDF (R6.4).
>
> **Précisions complémentaires (design §10)**
>
> 19. **Suppression d'un bilan** : le kiné SHALL pouvoir supprimer un bilan, après une **confirmation** qui rappelle que ses valeurs, photos, vidéos et annotations seront supprimées (et, si des champs suivis ont des valeurs, que les courbes de suivi perdent celles de ce bilan). La suppression est **irréversible** et retire aussi les champs du traitement qu'aucun autre bilan ne cite plus.
> 20. **Tags de bilan** (précise R7.8) : la librairie de tags de bilan SHALL se gérer (création, édition, suppression) dans un **écran dédié des Paramètres**, distinct de celui des tags de traitement ; supprimer un tag le retire de tous les bilans. L'application d'un tag à un bilan SHALL être **immédiate**, sans validation.
> 21. **Date du bilan** (précise R7.3) : la date SHALL pouvoir être antidatée mais SHALL **ne pas dépasser le jour courant**.
> 22. **Réactivation** (précise R7.17) : le bouton **désactivé** d'un élément désactivé SHALL s'afficher, comme les autres boutons d'attributs, **au survol ou au focus** (R7.16) ; au repos, l'élément montre l'icône grisée de rappel (R7.15).

### Requirement 8 — Enrichissement en direct et copie de bilan

**User story:** En tant que kiné, je veux enrichir un bilan en cours ou repartir d'un bilan précédent, afin de m'adapter aux découvertes cliniques et au suivi.

#### Acceptance Criteria

1. WHEN le kiné réalise un bilan THEN le système SHALL permettre de **charger une section issue d'un autre template** et de l'ajouter au bilan en cours.
2. WHEN une section est chargée en direct THEN elle SHALL être intégrée au **snapshot figé** du bilan (indépendante du template source).
3. WHEN plusieurs sections sont chargées THEN le système SHALL permettre de les **réordonner**.
4. WHEN le kiné crée un bilan **suivant** dans un traitement THEN le système SHALL le proposer, dans le formulaire « Nouveau bilan », via l'onglet « **Depuis un bilan existant** » (copie d'un bilan précédemment réalisé dans ce traitement), l'onglet « **Depuis un nouveau modèle** » créant un bilan initial (R7.1). Le formulaire s'ouvre sur « Depuis un bilan existant » dès qu'un bilan peut être dérivé. Le bilan copié est titré « [NOM DU MODÈLE] - Suivi » (R7.2).
5. WHEN un bilan est copié THEN le système SHALL reprendre la **structure ET les valeurs** du bilan source, ET SHALL réinitialiser le **statut à « À compléter »**.
6. WHEN un bilan est copié THEN les champs marqués **suivi** SHALL reprendre l'**historique des valeurs** de l'indicateur (Requirement 9).

### Requirement 9 — Historique des indicateurs suivis

**User story:** En tant que kiné, je veux voir et exporter l'évolution des valeurs suivies au sein d'un bilan, afin d'objectiver la progression du patient.

#### Acceptance Criteria

1. WHEN un champ chiffré marqué **suivi** est renseigné et le bilan enregistré THEN sa valeur SHALL être **historisée** avec sa **date** et son **origine** (bilan), de façon **requêtable** (persistance dédiée, pas uniquement dans le snapshot figé).
2. The libellé et l'unité de l'indicateur SHALL être ceux du **champ** d'origine.
3. WHEN un bilan est copié ou créé dans un traitement comportant un historique pour un indicateur THEN le bilan SHALL **reprendre cet historique** pour l'indicateur correspondant.
4. WHEN un bilan affiche un indicateur suivi THEN le système SHALL pouvoir présenter son historique sous forme de **tableau et/ou de graphique** au sein du bilan.
5. WHEN un bilan est exporté en PDF THEN l'historique d'un indicateur suivi (tableau et/ou graphique) SHALL pouvoir être **inclus dans le PDF**.
6. The visualisation agrégée transverse au traitement et les prises de valeur **hors bilan** SHALL relever de la Phase 2c (hors scope de cette spec).

### Requirement 10 — Export PDF du bilan

**User story:** En tant que kiné, je veux exporter un bilan en PDF soigné, afin de le transmettre via mes outils sécurisés.

#### Acceptance Criteria

1. WHEN le kiné exporte un bilan THEN le PDF SHALL contenir, dans l'ordre : **en-tête praticien** (informations + signature issues des Paramètres), **texte libre optionnel**, **informations patient**, puis le **contenu du bilan**.
2. WHEN le kiné prépare l'export THEN le système SHALL permettre de saisir un **texte libre** inséré après l'en-tête praticien et avant la signature.
3. The mise en page du PDF SHALL être **standard** (non personnalisable en v1), dictée par la structure sections/blocs/tableaux du bilan : sections **à la suite** (titres de section, pas d'onglets), blocs titrés imbriqués rendus par **niveaux de titre** et indentation.
4. WHEN le PDF est généré THEN chaque type de champ SHALL avoir un **rendu défini et fidèle** (ex. échelle → valeur + repère coloré ; score → valeur + interprétation colorée + commentaire ; body chart → image de fond + calque d'annotation **aplatis** ; cases/radios → éléments cochés ; indicateur suivi → tableau et/ou graphique).
5. WHEN le PDF est généré THEN il SHALL **exclure** les champs **désactivés**, les champs **invisibles à l'export PDF**, et les champs **vidéo**.
6. WHEN le PDF est généré THEN le système SHALL le faire **enregistrer localement** à l'emplacement choisi par le praticien (**sélecteur de fichier**, sans fichier temporaire), **sans** proposer de partage via `share_plus` (les canaux de partage génériques ne sont pas adaptés aux données de santé ; l'envoi se fait via l'outil MSSanté du praticien).
7. IF les informations praticien obligatoires sont absentes THEN le système SHALL le signaler avant/pendant l'export (en-tête incomplet).

### Requirement 11 — Sécurité et cohérence des données (esprit HDS)

**User story:** En tant que responsable des données de santé, je veux que les bilans et leurs médias restent protégés, afin de respecter la confidentialité.

#### Acceptance Criteria

1. The médias d'un bilan (photos, vidéos) SHALL être stockés **chiffrés** (`.enc`) comme les autres médias de l'application. Les **calques d'annotation** de body chart (vectoriels, dans la valeur) SHALL être chiffrés avec la base (SQLCipher). Les **fonds de body chart** font exception : schémas génériques sans donnée patient, ils SHALL être stockés **non chiffrés** (design §9.5).
2. The données structurées des bilans, templates et scores SHALL résider dans la **base chiffrée** (SQLCipher).
3. WHEN un PDF est exporté THEN le système SHALL traiter le fichier de sortie comme **sortant du périmètre chiffré** : l'emplacement d'écriture et le nettoyage éventuel des fichiers temporaires SHALL être définis en conception, en minimisant la persistance de données de santé en clair.
4. WHEN un bilan réalisé est un snapshot THEN il SHALL rester **cohérent et autonome** (structure + valeurs + définitions de scores + fonds figés), indépendamment des modifications ultérieures des librairies.

---

## Prérequis techniques identifiés (à traiter en design)

- **Modèle de données** : distinguer clairement les tables de **librairie** (templates, scores, fonds — structure vive) des tables de **bilan réalisé** (snapshot figé). Choisir la représentation du snapshot (structure sérialisée vs tables dédiées) en tenant compte de la synchronisation (Phase 3) et de la requêtabilité de l'historique (Requirement 9).
  - **Décisions de modèle figées** (identité, structure, valeurs, suivi) : voir **`.kiro/specs/bilan/design.md`**. En résumé : séparation **structure figée / valeurs requêtables** ; **deux uuid** par champ (`bilanUuid` instance + `ligneeUuid` champ/lignée, `champUuid` abandonné) ; lignée **générée à l'instanciation-template** (initiale ou enrichissement) et **conservée à la copie** (continuité **généalogique** du suivi) ; granularité **1 champ = 1 lignée = 1 valeur** (**case de tableau = champ**, composites sérialisés) ; **structure hybride** = définition des champs en table **`traitement_champs_bilan`** (immuable, par lignée) + **agencement figé en JSON** (références `ligneeUuid` + 2 invariants d'intégrité) ; **valeurs en modèle relationnel** (tables `bilan_valeurs` / `suivi_valeurs` à vraies FK, `traitementUuid` non stocké car dérivable) exposées via la **vue `UNION ALL` `v_valeurs_indicateur`** ; attributs **`suivi`/`mémo` au niveau traitement** (Lecture B, cf. R6, R8.6, R9) et **`désactivé`/`invisible PDF` au niveau bilan** (R6.3/6.4) ; toutes les valeurs stockées, le flag `suivi` ne fait que **déclencher l'affichage** rétroactif. **Librairie** : templates en **JSON** (table `template`), **scores** et **fonds de body chart** en tables dédiées (entités partagées) référencés par `uuid` dans le JSON ; **fonds non chiffrés** (schémas génériques, jamais de photo patient) ; gel au snapshot **asymétrique** — score figé au **niveau lignée** (copié à l'instanciation, conservé à la copie) vs body chart (fond surchargeable **à la réalisation** + **annotation vectorielle** chiffrée) figé au **niveau bilan**. **Stockage des valeurs hétérogènes** (option hybride) : colonnes `typeValeur` + `valeurNum` (REAL, projection requêtable des valeurs chiffrées, seul besoin du suivi) + `valeurData` (JSON pour texte/listes/score/body chart) ; résultat de score dupliqué dans `valeurNum`.
- **Moteur de formules** de score : parseur + évaluateur sûr pour `+ - * / MOD IF MIN MAX` et références de sous-champs, avec gestion d'erreurs (syntaxe, référence inconnue, division par zéro). Sous-composant non trivial, à concevoir isolément (« common »).
- **Identité & tables « sync-ready »** : toutes les nouvelles tables du Bilan
  DOIVENT respecter la convention **sync-ready** (steering `.kiro/steering/sync-ready.md`,
  dérivée de `.kiro/specs/synchronisation/requirements.md`). Concrètement, chaque
  entité (templates, scores, fonds, bilans réalisés, sections, blocs, champs,
  points d'historique d'indicateur, tags de bilan et leurs liaisons) SHALL porter
  un **`uuid` stable** (UUID v4, UNIQUE) servant d'identité métier et de clé de
  référence — **jamais** l'`id` auto-incrémenté — ET un couple
  **`dateCreation` / `dateMiseAJour`**. Les métadonnées CRDT fines (HLC par champ,
  device_id, tombstones) ne sont **pas** implémentées dans cette phase mais la
  conception du schéma NE DOIT PAS en empêcher l'ajout additif ultérieur (Phase 3).
  Objectif : éviter toute migration + backfill douloureux sur des tables de bilan
  déjà remplies lorsque la synchronisation sera ajoutée.
- **Rendu PDF par type** : bibliothèque `pdf`/`printing` déjà présente ; définir un moteur de rendu par type de champ. Graphiques d'historique à générer (image/vectoriel) pour inclusion PDF.
- **Body chart** : capture d'annotation multicouche (fond + calque), réutilisation possible du package `signature` ou d'un canvas dédié, calque conservé séparément et aplati pour le PDF.
- **Export/import de templates** : **fichier dédié non chiffré** (partage communautaire), incluant le template et ses dépendances (scores + fonds images). Aucune donnée patient. Format **distinct** et indépendant du `.ksdata` (Phase 4, chiffré). Prévoir le versionnement du format et la résolution de dépendances/conflits à l'import.
- **Navigation** : nouvel item « Base Bilan » (3 librairies) ; onglet **Bilans** du traitement à implémenter (liste + création + réalisation).
