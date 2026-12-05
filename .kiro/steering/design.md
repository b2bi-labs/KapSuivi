# Design & thème

- **Framework UI** : Material 3
- **Style** : dual-tone (sections colorées par domaine), couleurs unies (pas de dégradés)
- **Thème** : clair / sombre, bascule manuelle + suivi OS
- **Police** : Roboto
- **Android : plein écran immersif** (`SystemUiMode.immersiveSticky`, widget `core/widgets/mode_immersif_android.dart` branché dans `main.dart`) : barre d'état et barre de navigation masquées sur toute l'application ; un glissement depuis le bord les révèle brièvement. Réappliqué au retour au premier plan (caméra, sélecteur de fichiers). Sans effet sur Windows / iOS.
- **Langue** : français par défaut, ARB EN préparé

## Palette

| Rôle | Couleur | Hex |
|---|---|---|
| Primary | teal foncé | `#005F73` |
| Primary dark | — | `#004557` |
| Secondary | teal clair | `#94D2BD` |
| Accent | orange ambre | `#EE9B00` |

Définies dans `core/theme/app_colors.dart`.

## Règles d'usage des couleurs

- **AppBars / bandeaux** : fond primary, texte blanc.
- **Secondary = surbrillance** : avatar, indicateur d'onglet sélectionné, sélection du rail, radio/checkbox/switch.
- **Switch actif** : piste `secondary` et **point (thumb) `primary`** pour le contraste (un point `secondaryDark` sur piste `secondary` se distingue mal). Défini une seule fois dans `AppTheme` (`_switchTheme`, clair + sombre) — ne pas surcharger localement. Dans une ligne de formulaire compacte, réduire le switch (`Transform.scale(0.8)` + `MaterialTapTargetSize.shrinkWrap`).
- **NavigationRail (shell)** : fond primary, sélection secondary, logo de l'app en haut. Rail composé à la main (`_RailLateral`, `app_shell.dart`) : **Patients et Documents en haut, Base Bilan et Paramètres alignés en bas** (le `NavigationRail` Material ne sait pas séparer ses destinations en deux groupes). Smartphone : `NavigationBar` à 4 destinations dans l'ordre Patients, Documents, Base Bilan, Paramètres.

## Navigation interne — `SectionTabBar`

Les onglets internes (fiche patient : Traitements/Infos ; fiche traitement : Mémo/Bilans/Suivi/Exercices ; Base Bilan : Modèles/Scores/Body Charts) utilisent le widget partagé `core/widgets/section_tab_bar.dart` :

- Fond `primaryDark`.
- **Responsive** : label **sous l'icône** lorsque la largeur d'écran < 600 px (breakpoint smartphone du shell), sinon icône + label **côte à côte**. Filet de sécurité : empile aussi si la largeur par onglet descend sous ~120 px.
- Onglet **actif** : pastille arrondie `secondary` dimensionnée au contenu (pas sur toute la largeur), texte + icône en `primaryDark`, label en gras.
- Onglet **inactif** : fond transparent, texte **blanc** (plein, pour le contraste).
- **Toute la largeur de l'onglet est cliquable** (`Expanded` + `InkWell`), ripple pleine largeur ; la pastille de surbrillance reste centrée et dimensionnée au contenu.

> Ce widget remplace l'ancienne approche NavigationBar/NavigationRail pour la navigation interne entre sections d'une même page.

### Onglets de fonctionnalités non encore implémentées

Les 4 onglets de la fiche traitement (**Mémo**, **Bilans**, **Suivi**, **Exercices**)
sont **tous affichés en permanence**, dans cet ordre, quel que soit l'avancement
des phases. Un onglet dont la fonctionnalité n'est pas encore implémentée
**reste simplement vide** (contenu non renseigné), comme actuellement.

- Ne **pas** masquer ni désactiver un onglet au motif que sa phase n'est pas
  encore livrée. L'affichage des 4 onglets est volontairement stable.
- Au fil des phases, seul le **contenu** de l'onglet concerné est rempli :
  **Bilans** en Phase 2a/2b, **Mémo** et **Suivi** en Phase 2c, **Exercices**
  en Phase 4.

## Icônes

- Material standard : **outline** si non sélectionné, **plein** si sélectionné.
- Pas d'icônes custom / dual-tone (phosphor_flutter écarté : incompatible avec les versions récentes de Flutter qui ont marqué `IconData` comme `final`).
- Icônes d'app générées via `flutter_launcher_icons` : Android (+ adaptive, fond `#005F73`), iOS, Windows.
  - Régénérer après modification du logo : `flutter pub run flutter_launcher_icons`.
- **Logo** : `assets/icons/icon-kapsuivi.png` — « k » avec courbe et point orange.

## Conventions UI

- **Recherche dans les listes** : toute liste de librairie ou d'entités (patients, scores, modèles de bilan, body charts…) porte une **barre de recherche par titre** en tête, via le widget partagé `AppSearchField` (`core/widgets/app_search_field.dart` : loupe, champ dense, bouton d'effacement). Filtrage **en direct**, **insensible à la casse et aux accents** (`TextUtils.correspond`). La barre est masquée tant que la liste est vide (état vide habituel) ; une recherche sans résultat affiche `AucunResultat` (« Aucun résultat pour « … » »).
- **Messages de retour (SnackBar)** : point d'entrée **unique** `showAppSnackBar(messenger, message, type:)` (`core/widgets/app_snackbar.dart`). Ne **jamais** construire un `SnackBar` à la main. Design unifié : **flottant**, icône blanche + texte blanc, couleur selon le **résultat** :
  - `TypeMessage.succes` → **vert** `AppColors.success` (icône coche) — enregistrement, création, mise à jour ;
  - `TypeMessage.erreur` → **rouge** `AppColors.error` (icône erreur) — échec, saisie invalide ;
  - `TypeMessage.info` → **neutre** foncé (icône info) — information sans enjeu (ex. « NIR copié »).
  Le helper prend un `ScaffoldMessengerState` : le capturer (`ScaffoldMessenger.of(context)`) **avant** de fermer un modal ou une opération asynchrone. Un nouveau message remplace le précédent.
- **Options à cocher des champs de bilan et de score** (cases et boutons radio, **avec ou sans champ de précision**) : une **seule** mise en page, `LigneOption` / `LigneCase` / `LigneRadio` (`features/bilan/presentation/widgets/densite_options.dart`). Ligne de **34 px** minimum (`hauteurLigneOption`), contrôle centré dans un emplacement de 32 px, libellé à **36 px** du bord gauche, police `bodyMedium` 14 px (`LibelleOption`), clic sur toute la ligne. Ne **jamais** utiliser `CheckboxListTile` / `RadioListTile` pour ces champs : le mode dense du `ListTile` force la police à 13 px et dépend de l'échelle du texte, ce qui désaligne les variantes. Pour ajuster la densité, modifier les constantes du fichier (toutes les variantes suivent). Espace sous le libellé d'un champ : 4 px.
- **Pas d'AppBar sur les écrans racine en écran large** (≥ 600 px, tablette et PC — `estEcranLarge`, `core/utils/breakpoints.dart`) : Patients, Documents, Base Bilan et Paramètres n'affichent plus d'AppBar, le `NavigationRail` indiquant déjà l'écran courant ; à la place, le contenu est précédé d'une **fine bande `primary` de 15 px** (`CorpsSansAppBar`, `core/widgets/corps_sans_app_bar.dart`, prolongée sous la barre d'état éventuelle) qui garde un repère visuel avec le rail. Leurs actions rejoignent le contenu : tri à droite de la recherche (Patients), menu « ⋮ » de partage à droite de la bande des onglets (Base Bilan, même fond `primaryDark`). Sur smartphone (< 600 px), l'AppBar reste. Les écrans de détail et d'édition (patient, traitement, éditeurs de score et de modèle, sous-pages des paramètres) gardent leur AppBar.
- **Texte de style « titre » d'un score** : même style que l'en-tête d'un bloc titré du bilan (`titleMedium`, couleur `primary`, semi-gras), sans séparateur. **À la réalisation** (testeur, dialogue Réaliser — `ScoreTester` / `GroupeRepliableScore`), ce titre est l'en-tête d'un **groupe repliable** : chevron Replier / Déplier, et les éléments qui le suivent jusqu'au titre suivant sont dans un **cadre à fond clair** (`cardLight` / `cardDark`, coins arrondis, bordure grise légère) comme un bloc titré du bilan ; replié, « N éléments » s'affiche et le contenu reste monté (saisies conservées). Éléments avant le premier titre et titre sans contenu : à plat. Repli = état local, non enregistré. L'**éditeur** de score garde ses cartes (pas de repli ni de cadre).
- **Champ « texte long » du bilan** : **2 lignes** par défaut, qui s'étendent jusqu'à **4 lignes** avant de défiler (`minLines: 2`, `maxLines: 4`, clavier multiligne). Le texte court reste sur 1 ligne.
- **Listes déroulantes de bilan et de score** : toujours via le widget partagé `ListeDeroulante` (`features/bilan/presentation/widgets/liste_deroulante.dart`), jamais un `DropdownButtonFormField` brut. Replié : choix courant sur **une ligne** avec points de suspension (`isExpanded`, pas de débordement) ; déroulé : chaque option **en entier**, sur plusieurs lignes si elle est longue.
- **Boutons segmentés (`SegmentedButton`) — largeur stable** : la sélection est marquée par une **coche** en plus de la couleur, et la largeur d'un segment **ne doit pas varier** à la sélection. Soit chaque segment porte sa **propre icône** (remplacée par la coche une fois sélectionné, `showSelectedIcon` par défaut), soit — segments sans icône (ex. options d'une question compacte) — l'emplacement de la coche est **réservé** dans le `label` avec `showSelectedIcon: false` : non sélectionné, le libellé est **centré** (espace de la coche réparti de part et d'autre) ; sélectionné, coche + libellé centrés ensemble (comportement Material 3 : le libellé se décale d'une demi-coche).
- **Éditeurs WYSIWYG en brouillon** (éditeur de score ; à reprendre pour l'éditeur de modèle de bilan) : page **unique** sans onglets, plein écran hors shell, contenu centré limité à ~860 px sur grand écran, sections titrées (icône + titre `primary`). Toutes les modifications restent dans un **brouillon** local jusqu'au bouton **« Sauvegarder »** de l'AppBar (bouton plein `accent`, grisé tant que rien n'a changé ; sous-titre « modifications non sauvegardées » dans l'éditeur de score). **Rappel de sauvegarde** (éditeur de modèle, widget `BoutonSauvegarde`) : le sous-titre devient « Dernier enregistrement il y a X » (X = temps écoulé depuis la **première modification non enregistrée**, rafraîchi toutes les 15 s) et, à partir de **10 min** sans sauvegarde, le bouton **pulse** (échelle + halo `accent`) jusqu'à l'enregistrement ; sans animation si le système les a désactivées. Sauvegarde **autorisée même si incomplet**, après un avertissement listant les problèmes. Quitter avec des modifications demande confirmation (« Quitter sans sauvegarder ? »). Les actions de menu agissant sur la version enregistrée (ex. Dupliquer) sont désactivées tant qu'il reste des modifications.
- **Formulaires non modaux (pages plein écran) — bouton Sauvegarder** : tout écran de formulaire qui n'est **pas** un modal (éditeurs de score et de modèle, **Informations praticien**, et tout futur écran de réglages éditable) enregistre via le widget partagé **`BoutonSauvegarde`** (`features/bilan/presentation/widgets/rappel_sauvegarde.dart`) placé dans les `actions` de l'**AppBar** (fond `primary`, texte blanc) : bouton plein `accent`, **grisé tant que rien n'a changé** (ou pendant l'enregistrement). Ne **jamais** recréer ce bouton localement (`FilledButton` en dur) ni mettre un bouton « Enregistrer » en bas de page. Le sous-titre de l'AppBar indique « … · modifications non sauvegardées » dès qu'il y a un changement, et quitter avec des modifications demande confirmation (`PopScope` + `AlertDialog.adaptive` « Quitter sans sauvegarder ? », boutons Rester / Quitter). Pour un `Form`, le suivi des modifications passe par `Form.onChanged` (remis à faux après hydratation et après sauvegarde) plus les changements hors champs (ex. signature). Les formulaires **modaux** (`showAppFormModal`) gardent leur bouton d'action dans le `body`.
- **Palette d'insertion latérale** (éditeur de modèle de bilan) : éléments insérables groupés ; **clic** = insertion en dernier, **glisser** = insertion à la position de dépôt (indicateur `accent`) ; panneau permanent si largeur ≥ 1100 px, sinon tiroir ouvert par un **« + » flottant** (FAB `accent`) en bas à droite et refermé après insertion. Groupes : Mise en forme (**Texte fixe**, bloc titré, tableau), Saisie (dont « Choix »), Médias, Score. Détail : `.kiro/specs/bilan/design.md` §9.6.
- **Blocs d'éditeur réordonnables** : chaque élément est une carte avec un **en-tête** teinté `secondaryLight` — à gauche une **poignée de glisser-déposer** (`drag_indicator`, curseur « grab ») puis l'identifiant (ou le type) ; à droite de petits boutons **Modifier** / **Dupliquer** — et, en contenu, le **rendu réel** du champ (aperçu en lecture seule, même widget que la saisie). Modifier ouvre un `showAppFormModal` qui porte aussi le bouton **Supprimer**. Dupliquer insère la copie juste en dessous. Si l'en-tête est trop étroit (champ dans une colonne), il se **replie en menu « ⋮ »** (Modifier, Dupliquer, attributs cochables ; pas de Supprimer). (Éditeur de **score** : cartes permanentes.)
- **Éditeur de modèle de bilan — principe du focus** (plus léger que les cartes permanentes) : les éléments s'affichent **sans cadre ni en-tête** (rendu réel seul, contour gris léger au survol) ; un clic donne le **focus** — contour `primary` + **en-tête d'actions** teinté `secondaryLight` (type à gauche ; à droite les **attributs en boutons bascule** — outline / plein sur pastille `secondary` — puis un filet et Modifier / Dupliquer ; les attributs ne sont pas dans le formulaire modal). Un seul focus ; clic dans le vide ou changement de section = aucun focus ; élément inséré / dupliqué = focus. **Rappel des attributs activés** : petites icônes pleines grises (`IndicateursAttributs`), sans bouton, à la fin du libellé du champ / du titre du bloc ou tableau. Bloc titré : titre + chevron de repli toujours visibles, enfants regroupés sur un **fond (quasi) blanc** (`cardLight` en clair / `cardDark` en sombre, coins arrondis + bordure grise légère) qui les délimite sur la surface de l'éditeur. Détail : `requirements.md` R2.25.
- **Libellé des champs** : toujours **au-dessus** de la zone de saisie (titre `titleSmall`), jamais en placeholder / `labelText` — sauf en compact (libellé et bouton segmenté sur la même ligne, widget partagé `ChoixCompact`). **Si libellé et bouton ne tiennent pas ensemble sur une ligne**, le libellé prend toute la ligne du dessus et le bouton passe en dessous, **aligné à droite** (jamais condensé contre le libellé) ; le bouton n'est réduit que s'il dépasse à lui seul la largeur disponible.
- **Formulaires modaux** (`core/widgets/app_form_modal.dart`, `showAppFormModal`) : point d'entrée unique pour tous les formulaires de création/édition, **assistants, sélecteurs et saisies ponctuelles** (patient, traitement, tag, signature, import / export de la Base Bilan, import de sections, choix de score / de fond, valeur d'une échelle, couleur d'une plage). Seules exceptions : les **confirmations** (`AlertDialog.adaptive`, voir « UI adaptive ») et le menu d'actions de `MediaService.showSourcePicker`. Présentation adaptée à la plateforme :
  - **Desktop** (Windows/macOS/Linux) : **popup modal centré** (`Dialog`), largeur ≤ 520 px par défaut (paramètre `maxWidth`, élargi pour les contenus riches : 640 px éléments de score, 720 px testeur, 900 px détail d'un body chart), hauteur ≤ 90 % de l'écran.
  - **Mobile** (Android/iOS) : **bottom sheet** modal avec poignée.
  - **Un clic / toucher en dehors du modal ne le ferme pas** (desktop : `barrierDismissible: false` ; mobile : `isDismissible: false` + `enableDrag: false`), pour ne jamais perdre une saisie par mégarde. On ferme par la **croix** du header, un bouton d'action du `body` ou Échap. Ne pas contourner cette règle localement.
  - **Règle d'usage : utiliser ce helper au maximum.** Tout nouveau contenu modal (formulaire, assistant, sélecteur, saisie ponctuelle, aperçu) passe par `showAppFormModal` ; ne **jamais** appeler `showDialog` + `Dialog`, `showModalBottomSheet` ou `AlertDialog` directement pour autre chose qu'une **confirmation** (oui / non, `AlertDialog.adaptive`). Un besoin que le helper ne couvre pas (nouvelle taille, comportement de défilement, etc.) se règle en **étendant le helper** (paramètre), pas en recréant un dialogue à côté. Les futures fonctionnalités (réalisation de bilan, prescriptions, PDF…) suivent la même règle.
  - Le helper gère le **header** (titre + bouton fermer), le **défilement** et le **padding clavier**. Chaque formulaire ne fournit que son `title` et son `body` (champs + bouton d'action), sans conteneur ni header propres. Ne pas réintroduire de `showModalBottomSheet` / `showDialog` + `Dialog` direct pour un formulaire.
  - `scrollable: false` pour un contenu qui gère son propre défilement (assistants : liste `Flexible` + pied de page fixe, grille de choix) : le `body` reçoit une hauteur bornée, sans padding ; le helper ne réserve que la place du clavier. Un assistant à plusieurs étapes garde le **titre du modal fixe** et affiche l'intitulé de l'étape (modèle source, section, score) en sous-titre `titleMedium` `primary` dans le `body`.
- **Validation de formulaire** : `autovalidateMode: AutovalidateMode.onUserInteraction` **sur chaque champ**, jamais sur le `Form` entier (sinon interagir avec un champ affiche les erreurs de tous les autres). Le validateur du NIR tourne en live via `InsValidator.validate`.
- **Formatage de saisie en direct** (`core/utils/text_utils.dart`, `core/utils/ins_validator.dart`) : nom en MAJUSCULES (`UpperCaseTextFormatter`), prénom en Title Case (`NameCaseTextFormatter`), NIR en groupes `X XX XX XX XXX XXX XX` (`NirInputFormatter`), date en JJ/MM/AAAA (`DateInputFormatter`).
- **Ordre des champs patient** : identique en création et en édition — Nom, Prénom, Date de naissance, NIR, Email, Genre.
- **Genre** : libellés **Homme / Femme / Non défini** (valeurs `M` / `F` / `ND`), cohérents entre la chip du bandeau et le bloc Administratif.
- **Champs multilignes** : forcer `TextInputType.multiline` + `TextInputAction.newline` dès `maxLines > 1`, sinon la touche Entrée n'insère pas de saut de ligne.
- **Signature praticien** : capturée via le package `signature` (dessin) ou importée (image), affichée dans un cadre d'aperçu, stockée chiffrée via `MediaService` (`signatures/praticien.enc`).
- **Liste patients** : affichage « NOM Prénom » (`PatientX.nomAffichage`), triée alphabétiquement par nom puis prénom.
- **Bandeau patient condensé** : flèche retour + avatar + nom + chips sur une ligne (`Wrap`, retombe en 2e ligne si besoin). Pas de crayon global : l'édition se fait par bloc.
- **AppBar fiche traitement** : titre + chips de tags sur la même ligne (titre tronqué par ellipsis si trop long).
- **Tags** : palette Material Design (teinte 500). Dans les sheets de création/édition, l'état non sélectionné est nettement grisé (label gris, pastille grise, fond neutre) ; l'état sélectionné reprend la couleur du tag.
- **UI adaptive** : dialogues via `showAdaptiveDialog` / `AlertDialog.adaptive` ; indicateurs via `CircularProgressIndicator.adaptive`. Les bottom sheets restent Material (pas d'équivalent adaptive direct).
- **Chargement PIN** : pendant la vérification du PIN, afficher un indicateur (spinner + « Vérification… ») et désactiver le pad pour éviter la double saisie.
- **Saisie PIN au clavier physique** : les écrans de verrouillage et de création du PIN acceptent le clavier physique (chiffres 0-9 des pavés principal et numérique, Backspace/Delete) sur toutes les plateformes, via le widget partagé `core/widgets/pin_keyboard_listener.dart` branché sur les mêmes callbacks que le pavé tactile.
- **Détail traitement** : hors ShellRoute (plein écran, rail principal masqué), rappelle le nom du patient.
- **Médias** : sélecteur avec actions annuler/supprimer distinctes ; suppression d'avatar contrôlée ; fichiers vidéo temporaires nettoyés dans un `finally`.
- **Sélecteur d'image selon la plateforme** (`MediaService.showSourcePicker`, `MediaService.isDesktop`) :
  - **Mobile** (Android/iOS) : « Prendre une photo » (caméra) + « Choisir depuis la galerie » + « Supprimer ».
  - **Desktop** (Windows/macOS/Linux) : une seule entrée « Choisir une image » (image_picker n'a pas de caméra native) + « Supprimer ». `pickAndSaveAvatar` force `ImageSource.gallery` sur desktop.
