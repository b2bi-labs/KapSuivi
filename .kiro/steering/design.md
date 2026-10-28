# Design & thème

- **Framework UI** : Material 3
- **Style** : dual-tone (sections colorées par domaine), couleurs unies (pas de dégradés)
- **Thème** : clair / sombre, bascule manuelle + suivi OS
- **Police** : Roboto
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
- **NavigationRail (shell)** : fond primary, sélection secondary, logo de l'app en haut.

## Navigation interne — `SectionTabBar`

Les onglets internes (fiche patient : Traitements/Infos ; fiche traitement : Mémo/Bilans/Suivi/Exercices) utilisent le widget partagé `core/widgets/section_tab_bar.dart` :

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

- **Formulaires modaux** (`core/widgets/app_form_modal.dart`, `showAppFormModal`) : point d'entrée unique pour tous les formulaires de création/édition (patient, traitement). Présentation adaptée à la plateforme :
  - **Desktop** (Windows/macOS/Linux) : **popup modal centré** (`Dialog`), largeur ≤ 520 px, hauteur ≤ 90 % de l'écran.
  - **Mobile** (Android/iOS) : **bottom sheet** modal avec poignée.
  - Le helper gère le **header** (titre + bouton fermer), le **défilement** et le **padding clavier**. Chaque formulaire ne fournit que son `title` et son `body` (champs + bouton d'action), sans conteneur ni header propres. Ne pas réintroduire de `showModalBottomSheet` direct pour un formulaire.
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
