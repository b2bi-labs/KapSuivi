# Modèles de bilan

Un modèle est la trame d'un bilan : les sections, les blocs et les champs que vous remplirez ensuite pour chaque patient. Vous le préparez une fois dans la Base Bilan, puis vous l'utilisez pour chaque patient. Un bilan réalisé est une copie figée du modèle : modifier le modèle plus tard ne change pas les bilans déjà faits.

Cette page décrit la bibliothèque de modèles, l'éditeur et chaque élément que vous pouvez y insérer. Pour les deux autres onglets de la Base Bilan, voyez [Scores](scores.md) et [Body charts](body-charts.md).

![Base Bilan, onglet Modèles](../../assets/captures/base-bilan-modeles.png){ .capture-img }

## Gérer la bibliothèque

L'onglet <span class="onglet"><span class="mi">assignment</span> Modèles</span> liste vos modèles. Une recherche par titre se trouve en haut de la liste. Elle ignore la casse et les accents.

- Appuyez sur <span class="bouton bouton-fab"><span class="mi">add</span> Nouveau modèle</span>, donnez un nom, puis appuyez sur <span class="bouton bouton-plein"><span class="mi">check</span> Créer</span>. Un modèle neuf contient une section, « Section 1 ».
- Appuyez sur un modèle pour l'ouvrir dans l'éditeur.
- Chaque modèle affiche, à droite :
    - <span class="bouton bouton-icone"><span class="mi">star_border</span></span> : ajoute le modèle aux favoris (l'étoile devient pleine). Appuyez à nouveau pour le retirer. Les favoris apparaissent en tête de liste.
    - <span class="bouton bouton-icone"><span class="mi">more_vert</span></span> : ouvre le menu des actions.
        - <span class="bouton bouton-menu"><span class="mi">copy</span> Dupliquer</span> : copie le modèle.
        - <span class="bouton bouton-menu"><span class="mi">delete</span> Supprimer</span> : efface le modèle après confirmation. Les bilans déjà réalisés ne sont pas affectés.

## Construire un modèle

Ouvrez un modèle pour l'éditer. L'éditeur travaille en brouillon : vos modifications restent à l'écran tant que vous n'appuyez pas sur <span class="bouton bouton-action"><span class="mi">save</span> Sauvegarder</span>, en haut à droite. Ce bouton est grisé tant que rien n'a changé.

![Éditeur de modèle, une section ouverte](../../assets/captures/editeur-modele.png){ .capture-img }

### Sauvegarde et avertissements

- Sous le titre de la barre du haut, KapSuivi indique « Dernier enregistrement il y a … » dès qu'il y a des modifications non enregistrées. Après 10 minutes sans enregistrement, le bouton Sauvegarder se met à pulser pour vous le rappeler.
- Si le modèle est incomplet, KapSuivi affiche « Modèle incomplet » avec la liste des points à compléter. Vous pouvez choisir <span class="bouton bouton-texte">Continuer l'édition</span> ou <span class="bouton bouton-plein">Sauvegarder quand même</span>. La sauvegarde reste donc toujours possible.
- Quand vous quittez avec des modifications non enregistrées, KapSuivi demande « Quitter sans sauvegarder ? ». Choisissez <span class="bouton bouton-texte">Rester</span> ou <span class="bouton bouton-plein">Quitter</span>.

KapSuivi signale comme incomplet :

- un modèle sans section, ou une section sans titre ;
- un champ sans libellé (sauf dans une case de tableau) ;
- un champ Score sans score, ou un champ Body chart sans fond ;
- un champ à choix sans aucune option, ou un choix compact dont une option compte plusieurs mots ;
- une échelle dont les réglages sont invalides ;
- un texte fixe vide ;
- plus de 4 niveaux de blocs imbriqués.

### Menu de l'éditeur

Le menu <span class="bouton bouton-icone"><span class="mi">more_vert</span></span> de la barre du haut propose :

- <span class="bouton bouton-menu"><span class="mi">edit</span> Renommer le modèle</span> ;
- **Sections en onglets** et **Sections en rail latéral** : choisit l'affichage de la liste des sections (voir ci-dessous) ;
- <span class="bouton bouton-menu"><span class="mi">copy</span> Dupliquer</span> ;
- <span class="bouton bouton-menu"><span class="mi">file_upload</span> Exporter</span> (voir [Partager des modèles](partage-ksmodele.md)) ;
- <span class="bouton bouton-menu"><span class="mi">delete</span> Supprimer</span>.

Dupliquer et Exporter partent de la version enregistrée. Ils sont donc grisés (« Sauvegardez d'abord ») tant que des modifications ne sont pas enregistrées.

### Sections

Un modèle se découpe en sections. L'éditeur en affiche une à la fois. Un modèle garde toujours au moins une section.

- **Onglets** (par défaut) : la liste des sections s'affiche au-dessus du contenu. Le menu <span class="bouton bouton-icone"><span class="mi">more_vert</span></span> de la liste propose <span class="bouton bouton-menu"><span class="mi">add</span> Ajouter une section</span>, <span class="bouton bouton-menu"><span class="mi">file_download</span> Importer des sections</span> et <span class="bouton bouton-menu"><span class="mi">swap_vert</span> Réorganiser les sections</span>.
- **Rail latéral** : la liste s'affiche à gauche, avec un numéro par section et trois boutons en bas : <span class="bouton bouton-icone"><span class="mi">add</span></span> Ajouter une section, <span class="bouton bouton-icone"><span class="mi">file_download</span></span> Importer des sections et <span class="bouton bouton-icone"><span class="mi">swap_vert</span></span> Réorganiser les sections. Le rail demande un écran d'au moins 1 100 px de large. Sur un écran plus étroit, les sections restent en onglets et KapSuivi vous le signale.
- Le menu <span class="bouton bouton-icone"><span class="mi">more_vert</span></span> de la section active propose <span class="bouton bouton-menu"><span class="mi">edit</span> Renommer la section</span> et <span class="bouton bouton-menu"><span class="mi">delete</span> Supprimer la section</span>. La suppression demande confirmation si la section contient des éléments. Elle est impossible quand il ne reste qu'une section.
- Au bas du contenu, les boutons <span class="bouton bouton-texte"><span class="mi">chevron_left</span> Section précédente</span> et <span class="bouton bouton-texte">Section suivante <span class="mi">chevron_right</span></span> affichent le titre de la section voisine et vous y emmènent.
- **Réorganiser** : appuyez sur <span class="bouton bouton-menu"><span class="mi">swap_vert</span> Réorganiser les sections</span> (ou sur le bouton du rail). Des poignées <span class="bouton bouton-icone"><span class="mi">drag_indicator</span></span> apparaissent sur les sections, et le contenu est grisé. Glissez les sections pour changer leur ordre, puis terminez la réorganisation (« Terminer la réorganisation » dans le menu, ou le même bouton du rail).
- **Importer des sections** : un assistant s'ouvre. Choisissez un autre modèle (une recherche est proposée), cochez les sections voulues, puis appuyez sur <span class="bouton bouton-plein"><span class="mi">file_download</span> Importer</span>. L'icône <span class="bouton bouton-icone"><span class="mi">visibility</span></span> « Aperçu » montre une section en lecture seule, avec un bouton <span class="bouton bouton-plein"><span class="mi">check</span> Ajouter cette section</span>. Les sections sont copiées à la fin du modèle, dans leur ordre d'origine, sans lien avec le modèle source. Les scores et les fonds de body chart cités restent ceux de la bibliothèque.

### Insérer des éléments : la palette

La palette **Insérer** regroupe les éléments en quatre groupes :

- **Mise en forme** : Texte fixe, Bloc titré, Colonnes, Tableau ;
- **Saisie** : Texte court, Texte long, Mesure, Échelle, Choix ;
- **Médias** : Photo, Vidéo, Body chart ;
- **Score** : Score.

Sur un écran d'au moins 1 100 px de large, la palette reste affichée à droite. Sinon, appuyez sur le bouton <span class="bouton bouton-fab"><span class="mi">add</span></span> (« Insérer un élément ») en bas à droite pour ouvrir un tiroir. Le tiroir se referme après une insertion.

- **Un clic** sur un élément de la palette l'insère à la fin de la section active, au premier niveau. Le nouvel élément prend le focus.
- **Un glisser-déposer** l'insère à l'endroit du dépôt. Un trait indique la position : orange si le dépôt est possible, rouge s'il est refusé (la moitié haute d'un élément insère avant lui, la moitié basse après). Quand la palette défile, glissez par un appui long sur la ligne, ou directement par l'icône. Vous pouvez aussi déposer un élément sur une section de la liste : il est ajouté à la fin de cette section.
- **Dans une case de tableau ou une colonne** : cliquez d'abord sur la case vide ou sur la zone de fin de colonne pour la sélectionner, puis cliquez sur l'élément de la palette. Il y est inséré.
- **Score et Body chart** : un sélecteur s'ouvre avant l'insertion. Si vous l'annulez, rien n'est inséré.

Un clic sur un élément du modèle lui donne le **focus** : un contour coloré l'entoure et une barre d'actions apparaît au-dessus. De gauche à droite, elle contient :

- la poignée <span class="bouton bouton-icone"><span class="mi">drag_indicator</span></span> pour déplacer l'élément par glisser-déposer ;
- le type de l'élément ;
- les bascules des [attributs](#attributs) ;
- <span class="bouton bouton-icone"><span class="mi">edit</span></span> Modifier : ouvre le formulaire de l'élément, qui porte aussi le bouton <span class="bouton bouton-contour"><span class="mi">delete</span> Supprimer</span> (avec confirmation) et <span class="bouton bouton-plein"><span class="mi">check</span> Enregistrer</span> ;
- <span class="bouton bouton-icone"><span class="mi">copy</span></span> Dupliquer : insère une copie juste en dessous, avec tout son contenu. La copie prend le focus.

Si la place manque (colonne étroite), ces actions passent dans un menu <span class="bouton bouton-icone"><span class="mi">more_vert</span></span> « Actions », qui propose aussi les attributs sous forme de cases à cocher. Un clic dans le vide, ou un changement de section, retire le focus.

Un élément déplacé garde son contenu. Vous pouvez glisser un élément vers un bloc, une colonne ou une case de tableau, tant que les règles de chaque élément (ci-dessous) le permettent.

!!! note "Imbrication maximale"
    Les blocs (bloc titré, colonnes, tableau) peuvent s'imbriquer sur 4 niveaux au plus sous une section. Un tableau ou un bloc colonnes compte pour un niveau. Au-delà, le dépôt est refusé avec le message « Pas plus de 4 niveaux de blocs imbriqués. ». Un bloc ne peut pas être déplacé dans son propre contenu.

## Mise en forme

### Texte fixe


![Texte fixe : aspect dans le modèle](../../assets/champs/champ-texte-fixe.png){ .champ-img }

![Texte fixe : fenêtre de réglages](../../assets/champs/modal-texte-fixe.png){ .champ-img }
Palette : <span class="bouton bouton-menu"><span class="mi">notes</span> Texte fixe</span>

Un paragraphe de consigne ou d'information. Il ne contient aucune valeur à saisir. Il s'imprime dans le PDF avec sa mise en forme.

Le formulaire « Modifier le texte » propose :

| Réglage | Effet |
|---|---|
| <span class="bouton bouton-segment"><span class="mi">format_bold</span> Gras</span> et <span class="bouton bouton-segment"><span class="mi">format_italic</span> Italique</span> | Se combinent. Le texte du formulaire reflète le choix. |
| **Texte** | Contenu du paragraphe. Obligatoire (« Texte obligatoire »). Plusieurs lignes possibles (de 3 à 10 lignes visibles dans le formulaire). Il bénéficie de la correction orthographique. |
| <span class="bouton bouton-contour"><span class="mi">ads_click</span> Lier au champ</span> | Lie le texte à un élément de la même section (voir ci-dessous). |

Un texte neuf contient « Texte ». Il n'a pas de style « titre » : pour structurer un modèle, utilisez les blocs titrés. Un texte fixe peut se placer dans une section, un bloc titré, une colonne ou une case de tableau.

**Lier un texte à un champ.** Un texte peut suivre l'impression d'un champ, d'un bloc titré ou d'un tableau de la même section. Il n'est alors pas imprimé quand sa cible est désactivée, invisible dans le PDF ou non exportée (vide). C'est utile pour une consigne qui accompagne un champ.

1. Appuyez sur <span class="bouton bouton-contour"><span class="mi">ads_click</span> Lier au champ</span>. Le formulaire se ferme et l'éditeur affiche un bandeau « Cliquez sur le champ, le bloc ou le tableau à lier au texte … ».
2. Cliquez sur l'élément à lier. Pour renoncer, appuyez sur <span class="bouton bouton-texte">Annuler</span> ou sur Échap.
3. Le formulaire du texte indique « Lié au champ Type - libellé ». <span class="bouton bouton-texte"><span class="mi">link_off</span> Supprimer le lien</span> défait la liaison.

Un texte lié affiche le symbole <span class="mi">link</span> à la place de ses attributs : sa visibilité dans le PDF ne se règle plus sur le texte. Si la cible est supprimée ou quitte la section, le texte reprend son propre attribut « Invisible dans le PDF ».

### Bloc titré


![Bloc titré : aspect dans le modèle](../../assets/champs/champ-bloc-titre.png){ .champ-img }

![Bloc titré : fenêtre de réglages](../../assets/champs/modal-bloc-titre.png){ .champ-img }
Palette : <span class="bouton bouton-menu"><span class="mi">view_agenda</span> Bloc titré</span>

Un bloc regroupe des éléments sous un titre. Il s'imbrique (voir l'imbrication maximale plus haut).

| Réglage | Effet |
|---|---|
| **Titre du bloc** | Obligatoire (« Titre obligatoire »). Un bloc neuf s'appelle « Bloc ». |

- Le titre et un chevron de repli restent toujours visibles. Le repli sert au confort de lecture et n'est pas enregistré.
- Un bloc vide affiche « Bloc vide. Glissez-y des éléments. ». Pour y placer un élément, glissez-le dans le bloc : le clic de la palette insère toujours en fin de section.
- La suppression d'un bloc non vide demande confirmation et retire aussi son contenu.
- Attributs : **Désactivé** et **Invisible dans le PDF**. Ils s'appliquent au bloc et à tout son contenu.
- Dans le PDF, le titre s'imprime en couleur, en gras, avec une taille qui diminue avec la profondeur (12, 11, 10,5 puis 10 points). Un bloc sans aucun contenu exporté est omis, titre compris.

### Colonnes


![Colonnes : aspect dans le modèle](../../assets/champs/champ-colonnes.png){ .champ-img }

![Colonnes : fenêtre de réglages](../../assets/champs/modal-colonnes.png){ .champ-img }
Palette : <span class="bouton bouton-menu"><span class="mi">view_column</span> Colonnes</span>

Une mise en page qui place des éléments côte à côte, en colonnes de largeur égale.

| Réglage | Effet |
|---|---|
| **Titre (optionnel)** | Titre du bloc. Sans titre, le bloc est une simple mise en page. |
| **Nombre de colonnes** | <span class="bouton bouton-segment actif">2</span> <span class="bouton bouton-segment">3</span> <span class="bouton bouton-segment">4</span>. Deux colonnes par défaut. |

- Une colonne accepte des champs de tous types, des textes fixes et des blocs titrés. Elle refuse les tableaux et les autres blocs colonnes.
- Les colonnes vides affichent « Colonne vide ». Cliquez sur la zone de fin d'une colonne pour la sélectionner avant d'insérer par clic depuis la palette.
- Si vous réduisez le nombre de colonnes, le contenu des colonnes retirées est reporté, dans l'ordre, à la fin de la dernière colonne conservée. Rien n'est perdu.
- Dupliquer un élément d'une colonne place la copie juste en dessous, dans la même colonne.
- Attributs : **Désactivé** et **Invisible dans le PDF**, seulement si le bloc a un titre. Sans titre, aucun attribut ne s'applique. Les attributs réglés sont conservés si vous retirez le titre, puis retrouvés si le titre revient.
- Dans le PDF, les colonnes s'impriment côte à côte. Une colonne sans rien à exporter est omise et les autres se partagent la largeur.

### Tableau


![Tableau : aspect dans le modèle](../../assets/champs/champ-tableau.png){ .champ-img }

![Tableau : fenêtre de réglages](../../assets/champs/modal-tableau.png){ .champ-img }
Palette : <span class="bouton bouton-menu"><span class="mi">table_chart</span> Tableau</span>

Une grille de lignes et de colonnes, sans en-têtes. Chaque case contient un champ ou un texte fixe, ou reste vide.

| Réglage | Effet |
|---|---|
| **Titre (optionnel)** | Titre affiché au-dessus de la grille. Un tableau neuf s'appelle « Tableau ». |
| **Lignes** | De 1 à 20. Boutons <span class="bouton bouton-icone"><span class="mi">remove</span></span> et <span class="bouton bouton-icone"><span class="mi">add</span></span>. Deux lignes par défaut. |
| **Colonnes** | De 1 à 4. Deux colonnes par défaut. Un tableau déjà enregistré avec plus de 4 colonnes reste intact : vous pouvez le réduire, pas l'agrandir. |

- **Types de champ admis dans une case** : Texte court, Mesure, Choix unique, Choix multiple, Liste déroulante et Échelle, plus le texte fixe. Les blocs, les textes longs, les photos, les vidéos, les body charts et les scores sont refusés.
- Une case vide affiche l'icône <span class="mi">add_box</span>. Cliquez dessus pour la sélectionner, puis cliquez sur un élément de la palette, ou glissez un élément dans la case. Glisser un élément sur une case occupée échange les deux contenus.
- Dans une case, un champ s'affiche sans libellé (le libellé reste obligatoire dans son formulaire). Il n'a pas d'attributs propres : ce sont ceux du tableau qui comptent. Sa barre d'actions est réduite à la poignée, Modifier et Dupliquer.
- Dupliquer un champ d'une case place la copie juste après le tableau.
- Si vous réduisez la grille alors que des cases non vides disparaissent, KapSuivi demande « Réduire le tableau ? » avec <span class="bouton bouton-texte">Annuler</span> et <span class="bouton bouton-plein">Réduire</span>.
- Les largeurs de colonnes s'adaptent au contenu. Si la place manque, le tableau défile horizontalement, sans jamais s'empiler.
- Attributs : **Désactivé**, **Invisible dans le PDF** et **Mémo** (le mémo épingle tous les champs du tableau).
- Dans le PDF, le tableau s'imprime avec un quadrillage fin. Les textes fixes y sont un peu plus petits (9 points).

## Champs de saisie

Chaque champ a un **Libellé**, obligatoire (« Libellé obligatoire »). Il s'affiche au-dessus de la zone de saisie. Seul le choix compact place son libellé sur la même ligne que ses boutons. Un champ neuf prend le nom de son type comme libellé, que vous pouvez changer.

À la réalisation d'un bilan, la saisie est enregistrée automatiquement. Les champs de texte bénéficient de la correction orthographique locale (réglage dans Paramètres, onglet Saisie).

Dans le PDF, un champ sans valeur affiche « — ».

### Texte court


![Texte court : aspect](../../assets/champs/champ-texte-court.png){ .champ-img }

![Texte court : fenêtre de réglages](../../assets/champs/modal-texte-court.png){ .champ-img }
Palette : <span class="bouton bouton-menu"><span class="mi">short_text</span> Texte court</span>

Une saisie sur une ligne : nom d'une zone, côté, remarque brève.

| Réglage | Effet |
|---|---|
| **Libellé** | Titre du champ. |
| **Aide à la saisie rapide** | Interrupteur, désactivé par défaut. Voir ci-dessous. |

**Aide à la saisie rapide** (texte court et texte long). Cette option affiche, sous le champ, des boutons de textes prêts à insérer. Elle sert aux formules que vous écrivez souvent.

- Une fois l'interrupteur activé, la liste **Textes proposés** apparaît, avec un champ « Texte 1 ». Utilisez <span class="bouton bouton-texte"><span class="mi">add</span> Ajouter un texte</span> pour en ajouter. Le bouton <span class="mi">remove_circle_outline</span> retire un texte. La poignée <span class="mi">drag_indicator</span> change l'ordre.
- Les lignes vides sont ignorées. Sans aucun texte, l'option n'est pas enregistrée.
- À la réalisation, un volet « Saisie rapide » apparaît sous le champ tant qu'il a le focus. Un clic sur un bouton insère son texte à la position du curseur (la sélection est remplacée), et le curseur reste dans le champ. Un bouton affiche deux lignes de texte au plus.
- KapSuivi ajoute l'espace nécessaire entre le texte déjà saisi et le texte inséré. Il n'en ajoute pas avant `. , ) ] } …` ni après une parenthèse ouvrante ou une apostrophe.
- Le volet se replie et se déplie d'un clic sur son en-tête.

### Texte long


![Texte long : aspect](../../assets/champs/champ-texte-long.png){ .champ-img }

![Texte long : fenêtre de réglages](../../assets/champs/modal-texte-long.png){ .champ-img }
Palette : <span class="bouton bouton-menu"><span class="mi">subject</span> Texte long</span>

Une saisie sur plusieurs lignes : observations, description, conclusion. Dans le PDF, le texte s'imprime justifié.

| Réglage | Effet |
|---|---|
| **Libellé** | Titre du champ. |
| **Nombre de lignes** | Hauteur du champ, de 2 à 20, avec les boutons <span class="bouton bouton-icone"><span class="mi">remove_circle_outline</span></span> et <span class="bouton bouton-icone"><span class="mi">add_circle_outline</span></span>. La saisie reste possible au-delà : le champ défile. |
| **Auto-grandissement** | Interrupteur. Le champ part du nombre de lignes choisi et s'étend au fil de la saisie, sans défiler. Sans lui, la taille est fixe. |
| **Aide à la saisie rapide** | Comme pour le texte court. |

Tant que vous ne touchez ni au nombre de lignes ni à l'auto-grandissement, le champ garde son comportement d'origine : 2 lignes, qui s'étendent jusqu'à 4 avant de défiler.

### Mesure


![Mesure : aspect](../../assets/champs/champ-mesure.png){ .champ-img }

![Mesure avec champ de précision : aspect](../../assets/champs/champ-mesure-precision.png){ .champ-img }

![Mesure : fenêtre de réglages](../../assets/champs/modal-mesure.png){ .champ-img }
Palette : <span class="bouton bouton-menu"><span class="mi">straighten</span> Mesure</span>

Une valeur numérique, avec une unité fixée dans le modèle (amplitude, force, périmètre).

| Réglage | Effet |
|---|---|
| **Libellé** | Titre du champ. |
| **Unité (optionnelle)** | Texte affiché à droite de la valeur (exemples : mm, °, kg). |
| **Champ de précision** | Interrupteur. Ajoute un texte court sous la valeur (exemple : « au repos »). |

- À la saisie, tapez un nombre. La virgule et le point sont acceptés. Un texte qui n'est pas un nombre affiche « Nombre attendu » et n'est pas enregistré. Le champ n'a pas de valeur minimale ni maximale.
- Si vous effacez la valeur, la précision déjà saisie est conservée.
- Dans le PDF : « valeur unité — précision ».
- Attributs : les quatre, dont **Suivi**.

### Échelle


![Échelle : aspect](../../assets/champs/champ-echelle.png){ .champ-img }

![Échelle : fenêtre de réglages](../../assets/champs/modal-echelle.png){ .champ-img }
Palette : <span class="bouton bouton-menu"><span class="mi">linear_scale</span> Échelle</span>

Un curseur à pas fixes, pour une douleur sur 10 ou un niveau d'effort. La valeur « non renseigné » est distincte de 0.

| Réglage | Valeur par défaut | Effet |
|---|---|---|
| **Libellé** | | Titre du champ. |
| **Unité (optionnelle)** | aucune | Texte affiché avec la valeur (exemples : °, cm, /10). |
| **Minimum** | 0 | Début de l'échelle. |
| **Maximum** | 10 | Fin de l'échelle. |
| **Pas** | 1 | Écart entre deux valeurs. Les décimales sont permises (0,5). |
| **Plages de couleur** | aucune | De 0 à 5 plages (voir ci-dessous). |
| **Champ de précision** | désactivé | Un texte court sous la valeur. |

Le formulaire refuse l'enregistrement tant que les réglages sont invalides, et en donne la raison :

- le minimum doit être inférieur au maximum ;
- le pas doit être strictement positif ;
- l'écart entre le maximum et le minimum doit être un multiple entier du pas ;
- l'échelle ne peut pas dépasser 100 intervalles.

**Plages de couleur.** Elles colorent la piste, la poignée et la valeur selon la zone où se trouve le curseur.

- Les plages sont contiguës : chacune couvre de son **Début** jusqu'au début de la suivante, la dernière jusqu'au maximum. La première commence au minimum et son début est verrouillé.
- <span class="bouton bouton-texte"><span class="mi">add</span> Ajouter</span> crée une première plage sur toute l'échelle, puis coupe la dernière plage en son milieu à chaque ajout. Le bouton est grisé à 5 plages.
- Chaque plage a une pastille de couleur (un clic ouvre « Couleur de la plage »), un **Début** et un **Libellé (optionnel)**, par exemple « Léger ». Le libellé s'affiche à côté de la valeur.
- <span class="bouton bouton-icone"><span class="mi">remove_circle_outline</span></span> « Supprimer la plage » fusionne la plage dans la précédente (dans la suivante pour la première). Sans plage, la piste est grise : « Aucune plage : piste neutre. ».
- Si vous changez le minimum, le maximum ou le pas, les débuts de plage sont recalés sur la nouvelle grille. Si des plages doivent disparaître, KapSuivi demande « Recalage des plages » avec <span class="bouton bouton-texte">Annuler</span> et <span class="bouton bouton-plein">Continuer</span>.

**À la réalisation.** La valeur s'affiche en grand, avec son unité et le libellé de sa plage.

- Touchez ou faites glisser le curseur sur la piste. La valeur se cale sur la grille.
- <span class="bouton bouton-icone"><span class="mi">remove</span></span> « Diminuer » et <span class="bouton bouton-icone"><span class="mi">add</span></span> « Augmenter » déplacent la valeur d'un pas. Depuis « non renseigné », « Augmenter » place la valeur au minimum.
- Un clic sur la valeur ouvre « Valeur » : tapez le nombre au clavier, puis <span class="bouton bouton-plein"><span class="mi">check</span> Valider</span>.
- <span class="bouton bouton-icone"><span class="mi">close</span></span> « Effacer » remet le champ à « — » (non renseigné).

Dans le PDF, l'échelle s'imprime comme à l'écran : valeur colorée, piste aux couleurs des plages avec la poignée, puis minimum et maximum. Attributs : les quatre, dont **Suivi**.

### Choix


![Choix unique (boutons radio) : aspect](../../assets/champs/champ-choix-unique.png){ .champ-img }

![Choix unique avec champ de précision : aspect](../../assets/champs/champ-choix-unique-precision.png){ .champ-img }

![Choix unique compact (bouton segmenté) : aspect](../../assets/champs/champ-choix-unique-compact.png){ .champ-img }

![Choix multiple (cases à cocher) : aspect](../../assets/champs/champ-choix-multiple.png){ .champ-img }

![Choix multiple compact (bouton segmenté) : aspect](../../assets/champs/champ-choix-multiple-compact.png){ .champ-img }

![Liste déroulante : aspect](../../assets/champs/champ-liste-deroulante.png){ .champ-img }

![Choix : fenêtre de réglages](../../assets/champs/modal-choix-unique.png){ .champ-img }
Palette : <span class="bouton bouton-menu"><span class="mi">checklist</span> Choix</span>

Une réponse à choisir parmi des options. La palette n'a qu'une entrée « Choix ». Elle crée un **choix unique** avec le libellé « Choix » et deux options (« Option 1 », « Option 2 »). Le formulaire permet ensuite de changer de type.

En haut du formulaire, un bouton segmenté convertit le champ : <span class="bouton bouton-segment actif"><span class="mi">radio_button_checked</span> Choix unique</span> <span class="bouton bouton-segment"><span class="mi">check_box</span> Choix multiple</span> <span class="bouton bouton-segment"><span class="mi">arrow_drop_down_circle</span> Liste déroulante</span>.

- La conversion garde le libellé, les options et les attributs.
- Les réglages propres à un type (compact, précision, texte modifiable) restent en mémoire pendant que le formulaire est ouvert. Seuls ceux du type retenu sont enregistrés à la fin.

| Réglage | Types concernés | Effet |
|---|---|---|
| **Libellé** | tous | Titre du champ. |
| **Compact** | choix unique, choix multiple | Interrupteur. Affiche les options en boutons segmentés, sur la ligne du libellé. Chaque option doit tenir en **un seul mot** (« Un seul mot en mode compact »). |
| **Options** | tous | Liste d'au moins une option (« Option 1 », « Option 2 »…). Chaque libellé est obligatoire. La poignée <span class="mi">drag_indicator</span> change l'ordre, <span class="bouton bouton-icone"><span class="mi">remove_circle_outline</span></span> retire une option (la dernière ne se retire pas), <span class="bouton bouton-texte"><span class="mi">add</span> Ajouter une option</span> en ajoute une. |
| **Champ de précision** | choix unique, choix multiple | Interrupteur. Choix unique : un texte court sous les options. Choix multiple : un texte court pour chaque option cochée. |
| **Texte modifiable** | liste déroulante | Interrupteur. Le texte de l'option choisie peut être retouché à la saisie. |

**À la réalisation :**

- **Choix unique** : des boutons radio. Un nouveau clic sur l'option choisie la désélectionne. Avec précision, un champ « Précision » s'active sous les options dès qu'une option est choisie.
- **Choix multiple** : des cases à cocher. Avec précision, un champ « Précision » apparaît sur la ligne de chaque option cochée.
- **Compact** : un bouton segmenté. Le choix unique se désélectionne en recliquant. Avec précision, les champs « Précision : option » s'affichent sous le bouton.
- **Liste déroulante** : l'option choisie s'affiche sur une ligne, <span class="bouton bouton-icone"><span class="mi">close</span></span> « Effacer le choix » vide le champ. Avec **Texte modifiable**, un champ pré-rempli du libellé s'affiche dessous.

Dans le PDF : « Option — précision » pour un choix unique et une liste déroulante, une puce par option cochée pour un choix multiple, et « Libellé : réponse » sur une même ligne pour un choix compact. Attributs : **Désactivé**, **Invisible dans le PDF** et **Mémo**.

## Médias

### Photo


![Photo : aspect](../../assets/champs/champ-photo.png){ .champ-img }

![Photo : fenêtre de réglages](../../assets/champs/modal-photo.png){ .champ-img }
Palette : <span class="bouton bouton-menu"><span class="mi">photo_camera</span> Photo</span>

Une ou plusieurs images, stockées chiffrées. Le formulaire ne demande que le **Libellé**.

À la réalisation :

- Une grille de vignettes s'affiche, avec 4 photos au plus par champ. La vignette « Ajouter » indique le nombre de places restantes.
- La vignette « Ajouter » (icône <span class="mi">add_a_photo</span>) ouvre le choix de la source :
    - **Prendre une photo** et **Choisir depuis la galerie** sur tablette et téléphone ;
    - **Choisir une image** sous Windows, qui n'a pas de caméra intégrée ;
    - **Depuis une vidéo** sur Android : une vidéo de l'appareil sert à choisir des images. La vidéo n'est jamais copiée ni enregistrée.
- Un clic sur une vignette ouvre la visionneuse : défilement par balayage ou boutons <span class="mi">chevron_left</span> <span class="mi">chevron_right</span>, pincement pour zoomer, bouton <span class="bouton bouton-contour"><span class="mi">crop</span> Recadrer</span>. Le recadrage crée un nouveau fichier. L'ancien n'est supprimé que s'il n'est plus utilisé nulle part.
- La croix de la vignette retire la photo, après confirmation.

Dans le PDF, chaque photo s'imprime en 150 × 150 points. Attributs : **Désactivé**, **Invisible dans le PDF** et **Mémo**.

### Vidéo


![Vidéo : aspect](../../assets/champs/champ-video.png){ .champ-img }

![Vidéo : fenêtre de réglages](../../assets/champs/modal-video.png){ .champ-img }
Palette : <span class="bouton bouton-menu"><span class="mi">videocam</span> Vidéo</span>

Le formulaire propose le **Libellé**, avec la mention : « Vidéo courte, stockée chiffrée. Les vidéos ne sont jamais exportées dans le PDF. »

!!! note "Saisie pas encore disponible"
    Vous pouvez insérer un champ Vidéo dans un modèle, mais sa saisie n'est pas encore branchée dans le bilan réalisé : le champ affiche « Saisie « Vidéo » bientôt disponible ». Un champ Vidéo n'apparaît jamais dans le PDF.

## Score et body chart

Ces deux champs renvoient à un élément de votre bibliothèque. Un sélecteur s'ouvre à l'insertion, et le libellé du champ prend le nom de l'élément choisi.

### Score


![Score : aspect dans le modèle](../../assets/champs/champ-score.png){ .champ-img }

![Score : fenêtre de réglages](../../assets/champs/modal-score.png){ .champ-img }
Palette : <span class="bouton bouton-menu"><span class="mi">calculate</span> Score</span>

Insère un [score](scores.md) de la bibliothèque : des questions, des résultats calculés et une interprétation.

- À l'insertion, « Choisir un score » s'ouvre avec une recherche. L'icône <span class="bouton bouton-icone"><span class="mi">visibility</span></span> « Aperçu » montre le score, puis <span class="bouton bouton-plein"><span class="mi">check</span> Choisir ce score</span> le retient (ou <span class="bouton bouton-texte"><span class="mi">arrow_back</span> Retour à la recherche</span>).
- Le formulaire du champ affiche « Score : nom » et <span class="bouton bouton-contour"><span class="mi">swap_horiz</span> Changer de score</span>. Le libellé est remplacé par le nouveau nom seulement s'il était resté égal à l'ancien nom.
- Si le score n'existe plus, le champ affiche « Score introuvable ». Un score utilisé par un modèle ne peut pas être supprimé de la bibliothèque.
- Dans le bilan réalisé, la définition du score est figée au moment de la création du bilan.

**À la réalisation :**

1. Appuyez sur <span class="bouton bouton-contour"><span class="mi">play_arrow</span> Réaliser</span>. La fenêtre du score s'ouvre. Chaque réponse est enregistrée au fil de l'eau, et le bouton <span class="bouton bouton-plein">Fermer</span> la referme.
2. Les résultats calculés s'affichent dans la page (« — » tant que le score n'est pas réalisé).
3. L'interprétation proposée s'affiche dans un cadre coloré. Le bouton <span class="bouton bouton-icone"><span class="mi">edit</span></span> « Modifier l'interprétation » permet de la réécrire, et <span class="bouton bouton-texte"><span class="mi">restore</span> Rétablir la proposition</span> revient au texte calculé.
4. Un champ **Commentaire** libre se trouve dessous.

Dans le PDF, le score s'imprime dans un cadre gris clair : résultats, interprétation et commentaire. Quand l'export demande les annexes de scores, un renvoi « Score complet en annexe N » s'ajoute. Attributs : les quatre, dont **Suivi**.

### Body chart


![Body chart : aspect dans le modèle](../../assets/champs/champ-body-chart.png){ .champ-img }

![Body chart : fenêtre de réglages](../../assets/champs/modal-body-chart.png){ .champ-img }
Palette : <span class="bouton bouton-menu"><span class="mi">accessibility_new</span> Body chart</span>

Un schéma du corps que vous annotez pendant le bilan. Le fond vient de la bibliothèque des [Body charts](body-charts.md).

- À l'insertion, « Choisir un fond » s'ouvre avec une recherche.
- Le formulaire affiche « Fond : nom » et <span class="bouton bouton-contour"><span class="mi">swap_horiz</span> Changer de fond</span>.
- Dans l'éditeur, le fond s'affiche et le bouton **Annoter** est inactif. Sans fond, le champ affiche « Aucun fond sélectionné » ou « Fond introuvable ».

**À la réalisation**, le fond s'affiche dans la page. Le bouton <span class="bouton bouton-contour"><span class="mi">edit</span> Annoter</span> ouvre le dialogue « Annoter » avec le crayon, les tampons, la gomme, trois tailles (Petit, Moyen, Grand), l'annulation et le rétablissement, <span class="bouton bouton-texte"><span class="mi">wallpaper</span> Changer de fond</span> et <span class="bouton bouton-texte"><span class="mi">delete_sweep</span> Tout effacer</span>. Les annotations ne sont enregistrées qu'avec <span class="bouton bouton-action">Valider</span> (ou abandonnées avec <span class="bouton bouton-contour">Annuler</span>). Si vous changez de fond pendant le bilan, ce fond ne s'applique qu'à ce bilan.

Dans le PDF, le fond et les annotations sont fusionnés en une seule image. Attributs : **Désactivé**, **Invisible dans le PDF** et **Mémo**.

## Attributs

Quatre attributs règlent le comportement d'un élément. Dans le modèle, ils fixent une valeur par défaut. Vous pourrez la changer pour un bilan précis au moment de le remplir.

| Attribut | Icône | S'applique à | Effet |
|---|---|---|---|
| **Désactivé** | <span class="mi">do_not_disturb_on</span> | champs, blocs titrés, tableaux, colonnes avec titre | L'élément est replié et grisé dans le bilan, sans saisie possible. Ses valeurs sont conservées. Il n'apparaît pas dans le PDF, avec tout son contenu. |
| **Invisible dans le PDF** | <span class="mi">print_disabled</span> | champs, textes fixes, blocs titrés, tableaux, colonnes avec titre | L'élément reste renseignable dans l'application, mais il est exclu du PDF, avec tout son contenu. |
| **Mémo** | <span class="mi">push_pin</span> | champs, tableaux | La valeur est épinglée dans l'onglet Mémo du traitement (carte « Bilan mémo », dernière valeur connue). Pour un tableau, tous ses champs sont épinglés. |
| **Suivi** | <span class="mi">insights</span> | champs Mesure, Échelle et Score seulement | La valeur est historisée d'un bilan à l'autre. Chaque saisie apparaît comme un événement dans le fil de l'onglet Suivi du traitement. |

Précisions :

- **Texte fixe** : seul « Invisible dans le PDF » s'applique, et seulement s'il n'est pas lié à un champ (voir plus haut).
- **Bloc titré** : pas de mémo ni de suivi, qui concernent une valeur et non un conteneur.
- **Case de tableau** : un champ n'a pas d'attribut propre, ceux du tableau s'appliquent.
- **Suivi** : si vous changez un champ vers un type où le suivi n'a pas de sens, l'attribut est retiré à l'enregistrement.

### Où les régler dans le modèle

Cliquez sur l'élément pour lui donner le focus. Dans la barre d'actions, une bascule par attribut applicable apparaît, entre le type et les boutons Modifier et Dupliquer. Une bascule vide (icône en contour) est inactive. Une bascule pleine, sur fond de couleur, est active. Survolez-la pour lire son explication. Les attributs ne figurent pas dans le formulaire « Modifier ». Dans une colonne étroite, ils passent dans le menu <span class="bouton bouton-icone"><span class="mi">more_vert</span></span> « Actions », en cases à cocher.

### Rappel dans le modèle

Un attribut activé laisse un rappel discret : une petite icône pleine et grise, à la fin du libellé du champ ou du titre du bloc ou du tableau. Ces icônes ne sont pas des boutons. Un élément désactivé s'affiche grisé dans l'éditeur.

### À la réalisation

- Au repos, les petites icônes grises rappellent les attributs actifs. Au survol à la souris, ou quand l'élément est sélectionné, elles deviennent des boutons à basculer.
- **Désactivé** et **Invisible dans le PDF** se règlent par bilan. Le modèle n'est pas modifié.
- **Mémo** et **Suivi** se règlent pour le champ dans tout le traitement : le changement vaut pour tous les bilans de ce traitement.
- Un élément désactivé ne propose plus que le bouton « Désactivé », pour pouvoir le réactiver.

## Partager des modèles

Un modèle, avec ses scores et ses fonds de body chart, s'échange par un fichier `.ksmodele`. Voir [Partager des modèles](partage-ksmodele.md).
