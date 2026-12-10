---
layout: default
title: Partager des modèles
order: 7
nav_title: Partager (.ksmodele)
---

# Partager des modèles (.ksmodele)

Vous pouvez transmettre vos modèles de bilans, vos scores et vos fonds de schéma à un confrère. L'échange passe par un fichier au format **.ksmodele**.

<div class="attention">
Le fichier `.ksmodele` n'est pas chiffré. Il ne contient aucune donnée de patient, mais ne l'envoyez qu'à des personnes de confiance.
</div>

## Exporter

Deux points d'entrée :

- depuis l'écran **Base Bilan**, menu <span class="mi">more_vert</span>, choix **Exporter des éléments** ;
- depuis l'**éditeur de modèle**, menu <span class="mi">more_vert</span>, choix **Exporter**. Le modèle ouvert est alors déjà coché.

Dans l'assistant d'export :

1. Cochez les modèles, scores et fonds à partager. Les scores et fonds utilisés par un modèle coché sont cochés automatiquement et ne peuvent pas être décochés.
2. Ajoutez une description si vous le souhaitez.
3. Indiquez l'emplacement où enregistrer le fichier.

<div class="capture">Capture à venir : assistant d'export .ksmodele</div>

## Importer

1. Dans l'écran Base Bilan, menu <span class="mi">more_vert</span>, choisissez **Importer un fichier**, puis sélectionnez le fichier reçu.
2. KapSuivi affiche le contenu par type, avec pour chaque élément un statut :
   - **nouveau** : absent de votre Base Bilan, il sera ajouté ;
   - **identique** : déjà présent à l'identique, il est réutilisé sans action de votre part ;
   - **conflit** : un élément de même identité existe déjà, mais son contenu diffère.
3. Pour chaque conflit, choisissez :
   - **écraser** : remplace votre élément par celui du fichier ;
   - **ignorer** : garde le vôtre ;
   - **copier** : importe l'élément du fichier comme un nouvel élément.
4. Validez. L'import se fait en une seule opération : en cas d'erreur, rien n'est modifié.

<!-- À VÉRIFIER : libellés affichés pour les trois choix de conflit et pour le groupe d'éléments. -->

<div class="capture">Capture à venir : récapitulatif d'import avec conflits</div>
