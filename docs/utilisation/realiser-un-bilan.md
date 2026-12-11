# Bilans
Un bilan est le relevé d'un patient à un moment donné. Il se crée à partir d'un modèle, que vous construisez dans [Base Bilan](../configuration/base-bilan/index.md).

Deux écrans se suivent : la **liste des bilans** du traitement, puis la **réalisation** d'un bilan, où vous remplissez les sections.

## La liste des bilans

Dans l'onglet <span class="onglet"><span class="mi">assignment</span> Bilans</span> d'un traitement, chaque bilan s'affiche avec son titre, sa date, son statut et ses tags. Le bilan le plus récent est en tête. Un appui ouvre le bilan.

### Créer un bilan

1. Appuyez sur <span class="bouton bouton-fab"><span class="mi">add</span> Nouveau bilan</span>, en bas à droite de l'onglet Bilans.
2. Choisissez l'origine du bilan, avec l'un des deux boutons du haut. Chaque liste a sa barre de recherche :
    - <span class="bouton bouton-segment"><span class="mi">copy_all</span> Depuis un bilan existant</span> : KapSuivi copie un bilan précédent, avec ses champs et ses valeurs. Le titre devient « {modèle} - Suivi ». Appuyez sur le bilan à copier.
    - <span class="bouton bouton-segment"><span class="mi">note_add</span> Depuis un nouveau modèle</span> : le bilan part d'un modèle vierge. Le titre devient « {modèle} - Initial ». Appuyez sur le modèle voulu.
3. Le bilan est créé et s'ouvre aussitôt. Sa date est celle du jour et son statut est **À compléter**.

Si le traitement n'a encore aucun bilan, le formulaire s'ouvre sur « Depuis un nouveau modèle ». Si vous n'avez aucun modèle, KapSuivi vous invite à en créer un dans la Base Bilan.

!!! warning "Modèle incomplet"
    Pour un bilan créé depuis un modèle, KapSuivi peut afficher « Modèle incomplet » : il liste alors les points à compléter. Appuyez sur <span class="bouton bouton-texte">Annuler</span> pour corriger le modèle, ou sur <span class="bouton bouton-plein">Créer quand même</span> pour créer le bilan tel quel.

![Formulaire Nouveau bilan](../assets/captures/bilan-nouveau.png){ .capture-img }

### Supprimer un bilan

Ouvrez le bilan, puis appuyez sur <span class="bouton bouton-icone"><span class="mi">more_vert</span></span> et choisissez <span class="bouton bouton-menu"><span class="mi">delete_outline</span> Supprimer le bilan</span>. KapSuivi demande une confirmation : « Supprimer ce bilan ? ». Le bilan est supprimé avec ses valeurs, photos, vidéos et annotations. La suppression est définitive. Si des courbes de suivi utilisent des valeurs de ce bilan, elles les perdent, et la confirmation vous le dit.

## Réaliser un bilan

L'écran d'un bilan s'ouvre en plein écran. Ses sections se parcourent une à une, avec deux boutons qui portent le titre de la section voisine : <span class="bouton bouton-texte"><span class="mi">chevron_left</span> titre de la section précédente</span> et <span class="bouton bouton-texte">titre de la section suivante <span class="mi">chevron_right</span></span>.

Dans le menu <span class="bouton bouton-icone"><span class="mi">more_vert</span></span>, <span class="bouton bouton-menu">Sections en onglets</span> et <span class="bouton bouton-menu">Sections en rail latéral</span> changent l'affichage des sections. Le rail demande un écran assez large : sinon, les sections restent en onglets. Si la section contient des blocs titrés, <span class="bouton bouton-texte"><span class="mi">unfold_less</span> Tout replier</span> les referme tous, puis devient <span class="bouton bouton-texte"><span class="mi">unfold_more</span> Tout développer</span>. Sur un petit écran, ce bouton n'affiche que son icône.

![Réalisation d'un bilan, une section ouverte](../assets/captures/bilan-realisation.png){ .capture-img }

### Titre

Le bouton <span class="bouton bouton-icone"><span class="mi">edit</span></span> **Renommer le bilan** ouvre une fenêtre où vous changez le titre.

### Statut

La barre supérieure affiche le statut du bilan sous forme de pastille colorée. Appuyez dessus pour ouvrir la liste des statuts et en choisir un autre. Le statut se choisit à la main : KapSuivi ne le modifie pas tout seul.

| Statut | Couleur |
|---|---|
| À compléter | orange |
| À finaliser | bleu |
| À envoyer | violet |
| À jour | vert |

<!-- À VÉRIFIER : ce que signifie chaque statut dans votre pratique. Les libellés sont ceux du code. -->

Le statut sert aussi à retrouver vos bilans dans l'écran [Documents](documents.md).

### Date

La pastille de date, à côté du statut, ouvre un calendrier. Vous pouvez antidater un bilan, mais pas choisir une date après aujourd'hui.

### Tags

La pastille <span class="mi">sell</span> **Tags** ouvre le choix des tags du bilan. Ils se créent dans [Paramètres](../configuration/parametres.md#tags). Les tags choisis s'affichent dans la barre, puis sur la carte du bilan dans la liste.

### Enregistrement

Vos saisies s'enregistrent automatiquement. Un indicateur affiche **Enregistrement…**, puis **Enregistré**. Si l'enregistrement échoue, l'indicateur affiche « Échec de l'enregistrement — Réessayer ». Si vous quittez le bilan dans ce cas, KapSuivi affiche « Enregistrement impossible » et prévient que les dernières modifications seront perdues. Appuyez sur <span class="bouton bouton-texte">Rester</span> pour garder le bilan ouvert, ou sur <span class="bouton bouton-plein">Quitter quand même</span> pour partir.

### Exporter en PDF

Depuis le menu <span class="bouton bouton-icone"><span class="mi">more_vert</span></span> du bilan, appuyez sur <span class="bouton bouton-menu"><span class="mi">picture_as_pdf</span> Exporter en PDF</span> : voir [Exporter un bilan en PDF](export-pdf.md).