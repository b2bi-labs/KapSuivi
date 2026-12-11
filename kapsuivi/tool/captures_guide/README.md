# Captures d'écran du guide

Génère les images de `docs/assets/captures/` à partir de la vraie application, sur des
données fictives. Rien ne touche aux données réelles : la base est une base SQLite en
mémoire, sans chiffrement ni coffre.

## Lancer

Depuis `kapsuivi/` :

```
flutter test tool/captures_guide/captures_test.dart
```

Compter environ 90 secondes. Les images sont écrites dans `../docs/assets/captures/`
(tablette en paysage, 1280 × 800, thème clair).

## Diaporama de la page d'accueil

`creer_diaporama.py` assemble cinq captures en GIF (`docs/assets/img/apercu-kapsuivi.gif`).
À relancer après une régénération des captures (Pillow requis) :

```
python kapsuivi/tool/captures_guide/creer_diaporama.py
```

## Images des boutons

Dans le guide, un bouton s'écrit en HTML (voir `docs/hooks/boutons.py`) :

```html
<span class="bouton bouton-plein"><span class="mi">check</span> Créer</span>
```

À la construction du site, le hook MkDocs remplace chaque bouton par une image dessinée par le vrai widget de l'application (même thème, même police, mêmes icônes). Sans image, le texte d'origine reste, imité par le CSS.

Après une modification des boutons du guide :

```
python kapsuivi/tool/captures_guide/extraire_boutons.py
cd kapsuivi && flutter test tool/captures_guide/boutons_test.dart```

Le premier script liste les boutons dans `boutons.json` ; le test écrit les PNG dans `docs/assets/boutons/`. Les icônes sont retrouvées par leur nom dans le SDK Flutter (variante `_outlined` si elle existe). Variantes : plein, action, contour, texte, tonal (sans variante), fab, icone, segment, segment-actif, menu, onglet.

## Captures des champs

`champs_test.dart` monte un modèle et un score « catalogue » (`donnees_champs.dart` : un exemplaire de chaque élément et de chaque forme) dans l'éditeur, puis écrit dans `docs/assets/champs/` :

- `champ-*.png` et `score-*.png` : l'aspect de l'élément (une image par forme : radio, compact, case, liste…) ;
- `modal-*.png` : sa fenêtre de réglages.

```
cd kapsuivi && flutter test tool/captures_guide/champs_test.dart```

Les images sont à 2 pixels par pixel logique. Le hook MkDocs (`docs/hooks/boutons.py`) fixe leur largeur à la taille réelle : il suffit d'écrire `![alt](../../assets/champs/x.png){ .champ-img }`.

## Contenu

| Fichier | Rôle |
|---|---|
| `harnais.dart` | Monte l'application (routes, thème, polices Roboto, ombres, icônes) et enregistre l'écran en PNG |
| `donnees_fictives.dart` | Patients, traitements, bilans, suivi, praticien, tags ; importe la Base Bilan de démonstration |
| `base-bilan-demo.ksmodele` | Modèles, score et fonds de body chart de démonstration (fichier d'échange `.ksmodele`) |
| `captures_test.dart` | Un scénario par capture |

## Écarts connus avec une tablette Android

- Les fenêtres de saisie s'affichent comme sous Windows (fenêtre centrée). Sur Android, elles
  s'ouvrent en bas de l'écran. Le choix vient de `dart:io` (`Platform`), que le test ne peut pas
  remplacer.
- Le menu de la photo du patient montre l'entrée « Choisir une image » (Windows), sans
  « Prendre une photo ».
- Les ombres sont rétablies (`debugDisableShadows = false`) : les tests les dessinent en
  traits noirs par défaut.
- Les polices viennent de `assets/fonts/` (Roboto) et de Windows (Segoe UI pour les flèches,
  Consolas pour la chasse fixe).

## Ajouter une capture

1. Ajouter un `testWidgets` dans `captures_test.dart` : `monter(...)`, les gestes, puis
   `app.capturer('nom')`.
2. Référencer `docs/assets/captures/nom.png` dans la page du guide.
