# Base Bilan

La **Base Bilan** est votre bibliothèque personnelle. Elle regroupe vos modèles de bilans, vos scores et vos fonds de schéma du corps. Elle est indépendante des patients : vous la préparez une fois, puis vous l'utilisez pour chaque patient.

Elle comporte trois onglets : <span class="onglet"><span class="mi">assignment</span> Modèles</span>, <span class="onglet"><span class="mi">calculate</span> Scores</span> et <span class="onglet"><span class="mi">accessibility_new</span> Body Charts</span>. Chacun dispose d'une recherche par titre.

![Base Bilan, onglet Modèles](../assets/captures/base-bilan-modeles.png){ .capture-img }

## Modèles

Un modèle est la trame d'un bilan : les sections, les blocs et les champs que vous remplirez ensuite pour chaque patient.

### Gérer la bibliothèque

Appuyez sur <span class="bouton bouton-fab"><span class="mi">add</span> Nouveau modèle</span>, donnez un nom, puis appuyez sur **Créer**. Appuyez sur un modèle pour l'ouvrir. Chaque modèle affiche, à droite :

- <span class="bouton bouton-icone"><span class="mi">star_border</span></span> : ajoute le modèle aux favoris (l'étoile devient pleine). Appuyez à nouveau pour le retirer. Les favoris apparaissent en tête de liste.
- <span class="bouton bouton-icone"><span class="mi">more_vert</span></span> : ouvre le menu des actions.
    - <span class="bouton bouton-menu"><span class="mi">copy</span> Dupliquer</span> : copie le modèle.
    - <span class="bouton bouton-menu"><span class="mi">delete</span> Supprimer</span> : efface le modèle après confirmation. Les bilans déjà réalisés ne sont pas affectés.

### Construire un modèle : l'éditeur de modèle

Ouvrez un modèle pour l'éditer. L'éditeur travaille en brouillon : vos modifications restent à l'écran tant que vous n'appuyez pas sur <span class="bouton bouton-action"><span class="mi">save</span> Sauvegarder</span>, en haut à droite.

Si le modèle est incomplet, KapSuivi vous avertit (« Modèle incomplet ») et vous pouvez tout de même sauvegarder. Quand vous quittez avec des modifications non enregistrées, KapSuivi demande « Quitter sans sauvegarder ? ». Après dix minutes sans enregistrement, le bouton Sauvegarder se met à pulser pour vous le rappeler.

La palette **Insérer** regroupe les éléments ainsi :

- **Mise en forme** : texte fixe, bloc titré, colonnes, tableau ;
- **Saisie** : texte court, texte long, mesure, échelle, choix ;
- **Médias** : photo, vidéo, body chart ;
- **Score** : un score de la bibliothèque.

Sur un grand écran, la palette reste affichée. Sinon, appuyez sur le bouton <span class="bouton bouton-fab"><span class="mi">add</span></span> en bas à droite pour l'ouvrir.

Insérez un élément par un clic ou par glisser-déposer. Un clic sur un élément le sélectionne et affiche une barre d'actions : les attributs (désactivé, invisible dans le PDF, mémo, suivi), puis <span class="bouton bouton-icone"><span class="mi">edit</span></span> Modifier et <span class="bouton bouton-icone"><span class="mi">content_copy</span></span> Dupliquer. Les attributs sont des valeurs par défaut, que vous pourrez changer au moment de remplir le bilan.

![Éditeur de modèle, une section ouverte](../assets/captures/editeur-modele.png){ .capture-img }

Le menu <span class="bouton bouton-icone"><span class="mi">more_vert</span></span> de l'éditeur propose : <span class="bouton bouton-menu"><span class="mi">edit</span> Renommer le modèle</span>, l'affichage des sections en onglets ou en rail latéral, <span class="bouton bouton-menu"><span class="mi">copy</span> Dupliquer</span>, <span class="bouton bouton-menu"><span class="mi">file_upload</span> Exporter</span> (voir [Partager des modèles](partage-ksmodele.md)) et <span class="bouton bouton-menu"><span class="mi">delete</span> Supprimer</span>. Dupliquer et Exporter sont grisés (« Sauvegardez d'abord ») tant que des modifications ne sont pas enregistrées.

## Scores

Un score calcule un résultat à partir des réponses du patient, par exemple une échelle de douleur ou une somme de points. Il s'utilise ensuite dans un modèle.

- Créez un score avec <span class="bouton bouton-fab"><span class="mi">add</span> Nouveau score</span>.
- Dans la section **Formulaire**, ajoutez des éléments avec les boutons <span class="bouton bouton-contour">Question</span>, <span class="bouton bouton-contour">Texte</span> et <span class="bouton bouton-contour"><span class="mi">functions</span> Résultat de score</span>. Les questions sont des mesures, des choix multiples ou des choix uniques.
- Définissez la **formule** de chaque résultat et, dans la section **Interprétation**, la façon de lire le résultat (par exemple une plage de valeurs qui donne un niveau).
- Testez le calcul avec <span class="bouton bouton-plein"><span class="mi">play_arrow</span> Tester le score</span>, en bas de la page. Ce bouton est grisé tant que le score n'a aucun résultat.
- Appuyez sur <span class="bouton bouton-action"><span class="mi">save</span> Sauvegarder</span> pour enregistrer.

Le menu <span class="bouton bouton-icone"><span class="mi">more_vert</span></span> de l'éditeur propose <span class="bouton bouton-menu"><span class="mi">edit</span> Renommer</span>, <span class="bouton bouton-menu"><span class="mi">copy</span> Dupliquer</span> et <span class="bouton bouton-menu"><span class="mi">delete</span> Supprimer</span>.

Un score utilisé par un modèle ne peut pas être supprimé.

![Éditeur de score](../assets/captures/editeur-score.png){ .capture-img }

## Body Charts

Un body chart est un schéma du corps sur lequel vous indiquez une zone de douleur ou un point de mesure.

- Appuyez sur <span class="bouton bouton-fab"><span class="mi">add_photo_alternate</span> Importer un fond</span>, choisissez une image, puis donnez-lui un nom et appuyez sur **Importer**.
- Le fond est gardé sur l'appareil sans chiffrement, comme une image ordinaire.
- Appuyez sur une miniature pour l'ouvrir en grand. Vous pouvez changer son nom (puis appuyer sur <span class="bouton bouton-plein"><span class="mi">check</span> Enregistrer</span>) ou la retirer de la bibliothèque avec <span class="bouton bouton-contour"><span class="mi">delete</span> Supprimer</span>, après confirmation.

!!! note "Aucun fond livré"
    Aucun fond n'est livré avec l'application. Importez les vôtres avant de les utiliser dans un modèle.

![Base Bilan, onglet Body Charts](../assets/captures/base-bilan-body-charts.png){ .capture-img }