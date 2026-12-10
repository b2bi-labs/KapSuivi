---
layout: default
title: Base Bilan
order: 6
---

# Base Bilan

La **Base Bilan** est votre bibliothèque personnelle. Elle regroupe vos modèles de bilans, vos scores et vos fonds de schéma du corps. Elle est indépendante des patients : vous la préparez une fois, puis vous l'utilisez pour chaque patient.

Elle comporte trois onglets : **Modèles**, **Scores** et **Body Charts**. Chacun dispose d'une recherche par titre.

<div class="capture">Capture à venir : Base Bilan, onglet Modèles</div>

## Modèles

Un modèle est la trame d'un bilan : les sections, les blocs et les champs que vous remplirez ensuite pour chaque patient.

### Gérer la bibliothèque

Appuyez sur <span class="bouton"><span class="mi">add</span> Nouveau modèle</span> pour créer un modèle. Chaque modèle dispose de son propre menu :

- <span class="mi">star_outline</span> : ajoute ou retire le favori. Les favoris apparaissent en tête de liste.
- **Dupliquer** : copie le modèle.
- **Supprimer** : efface le modèle après confirmation. Les bilans déjà réalisés ne sont pas affectés.

### Construire un modèle : l'éditeur de modèle

Ouvrez un modèle pour l'éditer. L'éditeur travaille en brouillon : vos modifications restent à l'écran tant que vous n'appuyez pas sur <span class="bouton bouton-action"><span class="mi">save</span> Sauvegarder</span>.

Quand vous quittez avec des modifications non enregistrées, KapSuivi demande « Quitter sans sauvegarder ? ». Après dix minutes sans enregistrement, le bouton Sauvegarder se met à pulser pour vous le rappeler.

Dans la palette, les éléments sont regroupés ainsi :

- **Mise en forme** : blocs titrés, colonnes, tableau, textes fixes ;
- **Saisie** : texte court, texte long, mesure, échelle, choix ;
- **Médias** : photo, vidéo ;
- **Score** : un score de la bibliothèque.

Insérez un élément par un clic ou par glisser-déposer. Chaque élément se modifie depuis son menu d'actions, qui propose **Modifier**, **Dupliquer** et les attributs suivants : désactivé, invisible dans le PDF, mémo, suivi. Les attributs sont des valeurs par défaut, que vous pourrez changer au moment de remplir le bilan.

<div class="capture">Capture à venir : éditeur de modèle, une section ouverte</div>

Le menu <span class="mi">more_vert</span> de l'éditeur propose aussi **Dupliquer** et **Exporter** (voir [Partager des modèles](partage-ksmodele.html)). Ces deux actions demandent d'abord de sauvegarder les modifications en cours.

## Scores

Un score calcule un résultat à partir des réponses du patient, par exemple une échelle de douleur ou une somme de points. Il s'utilise ensuite dans un modèle.

- Créez un score avec <span class="bouton"><span class="mi">add</span> Nouveau score</span>.
- Composez le formulaire de questions : mesures, choix multiple, choix unique, textes.
- Définissez la **formule** du résultat et, si besoin, son **interprétation** (par exemple une plage de valeurs qui donne un niveau).
- <!-- À VÉRIFIER : libellé et emplacement du testeur de formule. --> Testez le calcul avant de sauvegarder.

Un score utilisé par un modèle ne peut pas être supprimé.

<div class="capture">Capture à venir : éditeur de score</div>

## Body Charts

Un body chart est un schéma du corps sur lequel vous indiquez une zone de douleur ou un point de mesure.

- Appuyez sur <span class="bouton"><span class="mi">add_photo_alternate</span> Importer un fond</span> pour ajouter une image de schéma.
- Le fond est gardé sur l'appareil sans chiffrement, comme une image ordinaire.
- Appuyez sur une miniature pour l'ouvrir en grand. Vous pouvez en modifier le nom, ou le **supprimer** de la bibliothèque après confirmation.

<div class="attention">
Aucun fond n'est livré avec l'application. Importez les vôtres avant de les utiliser dans un modèle.
</div>

<div class="capture">Capture à venir : onglet Body Charts</div>
