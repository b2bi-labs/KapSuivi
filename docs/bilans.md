---
layout: default
title: Bilans
order: 5
---

# Bilans

Un bilan est le relevé d'un patient à un moment donné. Il se crée à partir d'un modèle, que vous construisez dans [Base Bilan](base-bilan.html).

Deux écrans se suivent : la **liste des bilans** du traitement, puis la **réalisation** d'un bilan, où vous remplissez les sections.

## La liste des bilans

Dans l'onglet Bilans d'un traitement, chaque bilan s'affiche avec son titre, sa date et son statut. Le bilan le plus récent est en tête. Un appui ouvre le bilan.

### Créer un bilan

1. Appuyez sur le bouton <span class="bouton"><span class="mi">add</span> Nouveau bilan</span>, en bas à droite de l'onglet Bilans.
2. Choisissez l'origine du bilan, dans l'un des deux onglets :
   - **Depuis un bilan existant** : KapSuivi copie un bilan précédent, avec ses champs et ses valeurs. Le titre devient « {modèle} - Suivi ».
   - **Depuis un nouveau modèle** : le bilan part d'un modèle vierge. Le titre devient « {modèle} - Initial ».
3. Le bilan est créé et s'ouvre aussitôt.

<div class="attention">
Si le modèle est incomplet, KapSuivi affiche « Modèle incomplet » et liste les points à compléter. Le bilan peut tout de même être créé.
</div>

<div class="capture">Capture à venir : formulaire Nouveau bilan</div>

### Supprimer un bilan

Ouvrez le bilan, puis choisissez **Supprimer le bilan** dans le menu <span class="mi">more_vert</span>. KapSuivi demande une confirmation : « Supprimer ce bilan ? ». La suppression est définitive.

## Réaliser un bilan

L'écran d'un bilan s'ouvre en plein écran. Ses sections se parcourent une à une, avec les boutons précédent et suivant.

<div class="capture">Capture à venir : réalisation d'un bilan, une section ouverte</div>

### Titre

Le bouton <span class="mi">edit</span> **Renommer le bilan** change le titre.

### Statut

La barre supérieure affiche le statut du bilan. Appuyez dessus pour le changer. Le statut se choisit à la main : KapSuivi ne le modifie pas tout seul.

| Statut | Couleur |
|---|---|
| À compléter | orange |
| À finaliser | bleu |
| À envoyer | violet |
| À jour | vert |

<!-- À VÉRIFIER : ce que signifie chaque statut dans votre pratique. Les libellés sont ceux du code. -->

Le statut sert aussi à retrouver vos bilans dans l'écran [Documents](documents.html).

### Enregistrement

Vos saisies s'enregistrent automatiquement. Si l'enregistrement échoue, KapSuivi affiche « Enregistrement impossible » et indique que les dernières modifications n'ont pas été sauvegardées. Relancez alors la saisie, et prévenez le responsable de l'application si l'échec se répète.

### Exporter en PDF

Ouvrez le menu <span class="mi">more_vert</span> du bilan, puis choisissez **Exporter en PDF**. Le formulaire demande un texte libre, puis KapSuivi vous demande où enregistrer le fichier.

Le PDF reprend l'en-tête de vos informations de praticien, les informations du patient et le contenu du bilan.

<div class="attention">
Le PDF contient les données du patient **en clair**. Envoyez-le par votre messagerie sécurisée, puis supprimez le fichier s'il ne vous est plus utile.
</div>

<div class="capture">Capture à venir : formulaire d'export PDF</div>
