# Body charts

Un body chart est un schéma du corps sur lequel vous indiquez une zone de douleur ou un point de mesure. Il se compose de deux éléments distincts :

- le **fond** : l'image du schéma, que vous gardez dans la bibliothèque de l'onglet <span class="onglet"><span class="mi">accessibility_new</span> Body Charts</span> de la Base Bilan ;
- le **calque d'annotation** : vos tracés et vos tampons, posés sur le fond pendant la réalisation d'un bilan.

![Base Bilan, onglet Body Charts](../../assets/captures/base-bilan-body-charts.png){ .capture-img }

## La bibliothèque de fonds

L'onglet <span class="onglet"><span class="mi">accessibility_new</span> Body Charts</span> affiche vos fonds sous forme de miniatures, avec le nom sous chaque image. Les fonds sont classés par nom.

- Une **barre de recherche** filtre les fonds par nom. Elle ignore la casse et les accents. Elle apparaît dès que la bibliothèque contient au moins un fond.
- Quand la bibliothèque est vide, l'écran affiche « Aucun fond de body chart » et le bouton <span class="bouton bouton-contour"><span class="mi">add_photo_alternate</span> Importer un fond</span>.

!!! note "Aucun fond livré"
    KapSuivi ne fournit aucun fond. Importez vos propres schémas avant de créer un champ Body chart.

### Importer un fond

1. Appuyez sur <span class="bouton bouton-fab"><span class="mi">add_photo_alternate</span> Importer un fond</span>.
2. Choisissez une image dans le sélecteur de fichiers. Le sélecteur propose les images que votre système reconnaît. KapSuivi ne fixe pas de taille maximale.
3. Saisissez un nom (« Corps face », par exemple). Le nom du fichier, sans son extension, est proposé par défaut.
4. Appuyez sur <span class="bouton bouton-plein"><span class="mi">check</span> Importer</span>.

KapSuivi copie l'image dans son dossier privé. Le fichier d'origine reste à sa place.

!!! warning "Le fond n'est pas chiffré"
    Contrairement aux photos des bilans, les fonds sont conservés **sans chiffrement**, comme des images ordinaires. N'importez que des schémas génériques. N'importez jamais une photo de patient ni une image qui contient des données personnelles. Les annotations que vous dessinez par-dessus, elles, sont chiffrées (voir [Stockage et PDF](#stockage-et-pdf)).

### Ouvrir, renommer et supprimer un fond

Appuyez sur une miniature pour ouvrir le fond en grand format.

- **Renommer** : modifiez le champ « Nom » (obligatoire), puis appuyez sur <span class="bouton bouton-plein"><span class="mi">check</span> Enregistrer</span>.
- **Supprimer** : appuyez sur <span class="bouton bouton-contour"><span class="mi">delete</span> Supprimer</span>, puis confirmez.

Vous ne pouvez pas modifier l'image d'un fond. Pour utiliser une autre image, importez un nouveau fond.

La suppression dépend de l'usage du fond :

| Situation du fond | Effet de la suppression |
|---|---|
| Aucun modèle ni bilan ne l'utilise | Le fond et son fichier sont effacés définitivement. |
| Un modèle ou un bilan l'utilise | Le fond est **masqué** : il disparaît de la bibliothèque et du sélecteur, mais son image reste conservée. Les modèles et les bilans qui l'utilisent continuent de l'afficher. |

La confirmation précise que les bilans qui utilisent déjà le fond ne sont pas affectés. L'application ne propose pas de réafficher un fond masqué : si vous en avez de nouveau besoin, importez l'image une seconde fois.

## Ajouter un body chart à un modèle

Dans l'éditeur d'un modèle, le groupe **Médias** de la palette contient l'élément **Body chart**.

1. Insérez l'élément **Body chart** (clic ou glisser-déposer).
2. Le sélecteur « Choisir un fond » s'ouvre. Il affiche les miniatures de vos fonds, avec une recherche par nom. Appuyez sur une miniature : le choix est immédiat.
3. Le champ est inséré. Son libellé reprend le nom du fond. Vous pouvez le modifier.

Si vous fermez le sélecteur sans choisir de fond, le champ n'est pas inséré.

Pour changer le fond d'un champ existant, ouvrez son formulaire (bouton **Modifier**). La ligne « Fond : … » indique le fond actuel. Appuyez sur <span class="bouton bouton-contour"><span class="mi">swap_horiz</span> Changer de fond</span> et choisissez un autre fond. Le libellé suit le nouveau nom, sauf si vous l'aviez personnalisé.

Dans l'éditeur de modèle, le champ affiche le fond entier. Le bouton <span class="bouton bouton-contour"><span class="mi">edit</span> Annoter</span> y est inactif : on n'annote qu'à la réalisation d'un bilan.

## Annoter un body chart dans un bilan

Dans le bilan, le champ affiche le fond avec vos annotations par-dessus, puis le bouton <span class="bouton bouton-contour"><span class="mi">edit</span> Annoter</span>. Il ouvre le dialogue d'annotation, qui occupe presque tout l'écran. Il reste inactif tant que le champ n'a aucun fond.

### Organisation de l'écran

| Zone | Contenu |
|---|---|
| Barre du haut | Taille des traits et des tampons, <span class="bouton bouton-texte"><span class="mi">wallpaper</span> Changer de fond</span>, <span class="bouton bouton-texte"><span class="mi">delete_sweep</span> Tout effacer</span>, <span class="bouton bouton-contour">Annuler</span> et <span class="bouton bouton-action">Valider</span>. |
| Zone centrale | Le fond, sur lequel vous dessinez. |
| Barre de droite | Outils, formes de tampon, annuler et rétablir, couleurs. |

Dans la barre du haut, <span class="bouton bouton-texte">Changer de fond</span> et <span class="bouton bouton-texte">Tout effacer</span> n'affichent leur libellé que sur un écran large (1 100 px ou plus). Sur un écran moyen, il ne reste que leur icône : appuyez longuement ou survolez l'icône pour lire son nom. Sur un écran étroit (moins de 600 px), les deux actions passent dans un menu « ⋮ ».

### Les outils

Choisissez l'outil dans la barre de droite. L'outil actif est surligné.

| Bouton | Outil | Effet |
|---|---|---|
| <span class="bouton bouton-icone"><span class="mi">edit</span></span> | Crayon | Trace à main levée. Posez le doigt (ou le stylet, ou la souris), faites glisser, puis relevez : le tracé devient un objet. C'est l'outil actif à l'ouverture. |
| <span class="bouton bouton-icone"><span class="mi">approval</span></span> | Tampon | Pose un symbole centré sur le point touché. |
| <span class="bouton bouton-icone"><span class="mi">auto_fix_normal</span></span> | Gomme | Supprime un objet entier, tracé ou tampon. |

**Gomme** : l'objet le plus proche de votre doigt ou du pointeur est entouré d'un halo jaune. Relevez le doigt (ou cliquez) pour le supprimer. À la souris, le halo suit le survol avant même le clic. La gomme ne rogne pas un tracé : elle retire l'objet en entier. Vous pouvez annuler cette suppression.

### Les tampons

Quand l'outil **Tampon** est actif, six formes apparaissent sous les outils. La croix est choisie par défaut.

| Bouton | Forme |
|---|---|
| <span class="bouton bouton-icone"><span class="mi">close</span></span> | Croix |
| <span class="bouton bouton-icone"><span class="mi">add</span></span> | Plus |
| <span class="bouton bouton-icone"><span class="mi">radio_button_unchecked</span></span> | Rond |
| <span class="bouton bouton-icone"><span class="mi">change_history</span></span> | Triangle |
| <span class="bouton bouton-icone"><span class="mi">south_east</span></span> | Flèche vers le bas (pointe vers le bas et la droite) |
| <span class="bouton bouton-icone"><span class="mi">south_west</span></span> | Flèche vers le bas, en miroir (pointe vers le bas et la gauche) |

Un tampon touché en dehors du fond n'est pas posé.

### Les couleurs

Six pastilles de couleur se trouvent en bas de la barre de droite. La pastille choisie porte une coche.

| Couleur | Remarque |
|---|---|
| Rouge | Couleur par défaut. |
| Bleu | |
| Jaune | |
| Vert | |
| Marron | |
| Gris foncé | |

La couleur et la taille s'appliquent aux **nouveaux** objets. Changer de couleur ne modifie pas ce que vous avez déjà dessiné.

### Les tailles

Trois boutons segmentés en haut de l'écran fixent la taille : **Petit**, **Moyen** (par défaut) et **Grand**. La même taille s'applique au crayon et au tampon.

| Taille | Épaisseur du trait | Diamètre du tampon |
|---|---|---|
| Petit | 0,4 % | 3 % |
| Moyen | 0,8 % | 5 % |
| Grand | 1,4 % | 8 % |

Ces pourcentages se mesurent sur le plus petit côté du fond. L'aspect reste donc le même à l'écran, dans la page du bilan et dans le PDF.

### Annuler, rétablir et tout effacer

| Bouton | Effet |
|---|---|
| <span class="bouton bouton-icone"><span class="mi">undo</span></span> Annuler la dernière action | Annule le dernier tracé, tampon, effacement ou « Tout effacer ». |
| <span class="bouton bouton-icone"><span class="mi">redo</span></span> Rétablir | Rétablit l'action annulée. Une nouvelle action vide la liste des actions à rétablir. |
| <span class="bouton bouton-texte"><span class="mi">delete_sweep</span> Tout effacer</span> | Supprime toutes les annotations après confirmation. Le bouton est grisé quand il n'y a rien à effacer. Vous pouvez annuler cet effacement. |

### Zoomer et déplacer le fond

Le zoom est purement visuel : il ne change pas vos annotations. Il va de 1 fois (le fond entier) à 6 fois.

- **Écran tactile** : pincez avec deux doigts pour zoomer. Les deux doigts déplacent aussi le fond. Dès que le second doigt touche l'écran, le tracé en cours est annulé : vous ne dessinez pas par erreur.
- **Souris** : maintenez un clic non principal (clic droit, par exemple) et faites glisser pour déplacer le fond. La molette de la souris zoome.

Avec un seul doigt (ou un clic gauche), l'outil actif dessine, pose ou efface. Il ne déplace pas le fond.

### Changer de fond depuis le dialogue

Appuyez sur <span class="bouton bouton-texte"><span class="mi">wallpaper</span> Changer de fond</span>, puis choisissez un fond dans « Choisir un fond ».

- Si vous avez déjà annoté, KapSuivi demande de confirmer : « Les annotations seront supprimées ».
- Le changement vide les annotations, l'historique annuler/rétablir et le zoom.
- Le nouveau fond vaut **pour ce bilan seulement**. Le fond par défaut du champ, dans le modèle, ne change pas.

### Valider ou quitter

- <span class="bouton bouton-action">Valider</span> ferme le dialogue et reporte le fond et les annotations dans le bilan. Rien n'est écrit avant cette étape. L'enregistrement automatique du bilan prend ensuite le relais.
- <span class="bouton bouton-contour">Annuler</span> ferme le dialogue sans rien changer. Si vous avez modifié le fond ou les annotations, KapSuivi demande d'abord de confirmer (« Quitter sans valider ? »). Le retour du système a le même effet.

Le dialogue n'a pas de croix de fermeture, et un toucher à côté ne le ferme pas.

## Stockage et PDF

- **Calque vectoriel.** Le calque n'est pas une image : c'est une liste d'objets (tracés et tampons) avec leur couleur, leur taille et leurs coordonnées, exprimées en proportion du fond (de 0 à 1). Il reste donc net quel que soit le zoom ou la taille d'affichage.
- **Chiffrement.** Le calque est enregistré avec les valeurs du bilan, dans la base chiffrée. Seul le fond est stocké sans chiffrement.
- **Indépendance du fond.** Le calque ne contient pas l'image. Le bilan retient seulement l'identité du fond utilisé.
- **Champ non annoté.** Un champ sans annotation n'enregistre aucun calque. Le bilan ne garde un fond propre que s'il diffère du fond du champ.
- **PDF.** À l'export, KapSuivi assemble le fond (sur fond blanc) et les annotations en une seule image, avec le même dessin qu'à l'écran. L'image est limitée à 1 200 px de large. Elle est placée dans le PDF avec une largeur fixe. Si le fond est introuvable, le PDF affiche « (schéma indisponible) ».
- **Champs vides.** Si vous décochez « Exporter les champs non remplis » à l'export, un body chart sans annotation n'est pas exporté.

## Fond et bilans réalisés

Un bilan réalisé ne copie pas l'image du fond : il pointe vers elle. Cela reste sans risque, car un fond est **immuable**. Vous pouvez le renommer, mais jamais modifier son image. Et un fond utilisé par un modèle ou un bilan n'est jamais effacé : sa suppression le masque seulement (voir plus haut).

Modifier un modèle plus tard ne change donc ni le fond ni les annotations des bilans déjà réalisés.