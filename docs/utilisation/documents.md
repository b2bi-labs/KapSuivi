# Documents

L'écran **Documents** réunit les bilans de **tous vos patients** en une seule liste. C'est le moyen le plus rapide de retrouver ce qui reste à faire : les bilans à compléter, à finaliser ou à envoyer. Les patients archivés n'y figurent pas.

Vous y accédez par <span class="onglet"><span class="mi">description</span> Documents</span>, dans la navigation principale. Chaque bilan est une carte avec son titre, le patient, la date et le statut. Un appui ouvre le bilan.

![Écran Documents](../assets/captures/documents.png){ .capture-img }

## Trouver les bilans à traiter

Le champ de recherche, en haut, filtre les bilans par titre. La liste affiche le nombre de documents trouvés.

Les bilans sont triés par date, du plus récent au plus ancien. Le menu <span class="bouton bouton-menu"><span class="mi">sort</span> Tri : Date</span> propose trois critères : Date, Titre et Patient. Le bouton <span class="bouton bouton-icone"><span class="mi">arrow_downward</span></span> **Inverser l'ordre** renverse la liste.

Les filtres se règlent dans un panneau. Sur un grand écran (environ 960 px de contenu), il reste affiché à gauche. Sinon, appuyez sur <span class="bouton bouton-contour"><span class="mi">filter_list</span> Filtres</span> pour l'ouvrir. Un badge orange sur ce bouton indique le nombre de critères actifs.

Le panneau comporte deux sections.

**Document**

- **Type** : toujours « Bilan ». Cette ligne s'affiche pour information et ne filtre rien.
- **État** : choisissez un ou plusieurs statuts parmi À compléter, À finaliser, À envoyer, À jour.
- **Tags du document** : les tags que vous attachez aux bilans. Quand vous en choisissez plusieurs, le mode <span class="bouton bouton-segment actif"><span class="mi">looks_one</span> Au moins un</span> affiche les bilans qui portent un des tags choisis. Le mode <span class="bouton bouton-segment"><span class="mi">done_all</span> Tous</span> affiche ceux qui les portent tous. La puce **Sans tag** montre les bilans qui n'ont aucun tag.
- **Date du bilan** : une période. Les boutons <span class="bouton bouton-segment"><span class="mi">history</span> Plus de 7 jours</span> et <span class="bouton bouton-segment"><span class="mi">date_range</span> Plus de 30 jours</span> remplissent les dates pour vous. Vous pouvez aussi saisir les champs **Du** et **Au** au format JJ/MM/AAAA.

**Traitement**

- **État du traitement** : <span class="bouton bouton-segment actif"><span class="mi">all_inclusive</span> Tous</span>, <span class="bouton bouton-segment"><span class="mi">play_circle_outline</span> Actif</span> ou <span class="bouton bouton-segment"><span class="mi">check_circle_outline</span> Clôturé</span>.
- **Tags du traitement** : mêmes modes que pour les bilans, avec la puce **Sans tag**.

Pour effacer tous les critères, appuyez sur <span class="bouton bouton-texte"><span class="mi">filter_alt_off</span> Réinitialiser les filtres</span>, en bas du panneau.

Les tags se créent dans [Paramètres](../configuration/parametres.md#tags) : **Tags de Bilan** pour les bilans, **Tags de Traitement** pour les traitements.

## Combiner les filtres

Les filtres se cumulent. Vous pouvez par exemple afficher les bilans **À finaliser** dont le traitement porte un tag précis.

Chaque filtre actif apparaît sous forme de puce, par exemple « Document : Urgent ». Appuyez sur la croix de la puce pour retirer ce critère. Si aucun bilan ne correspond, KapSuivi affiche « Aucun document ne correspond aux filtres » et un bouton <span class="bouton"><span class="mi">filter_alt_off</span> Réinitialiser les filtres</span>.

!!! note
    Les filtres restent en mémoire pendant la session, et disparaissent à la fermeture de l'application.

## Enregistrer une requête favorite

Une requête favorite mémorise une combinaison de filtres, avec un nom. Le tri est mémorisé avec elle. Le bouton <span class="bouton bouton-contour"><span class="mi">star_outline</span> Favoris</span> ouvre son menu :

- <span class="bouton bouton-menu"><span class="mi">bookmark_add</span> Enregistrer le filtre actuel…</span> : donne un nom à la combinaison de filtres en cours (grisé tant qu'aucun filtre n'est actif). Si une requête porte déjà ce nom, KapSuivi propose de la remplacer ;
- la liste de vos requêtes : un appui en applique une. L'étoile du bouton devient pleine et une ligne « Requête : nom » s'affiche sous les filtres ;
- <span class="bouton bouton-menu"><span class="mi">save</span> Mettre à jour la requête appliquée</span> : apparaît quand vous avez modifié la requête ouverte. La ligne « Requête » porte alors la mention « (modifiée) » et un bouton <span class="bouton bouton-texte">Mettre à jour la requête</span> ;
- <span class="bouton bouton-menu"><span class="mi">edit_note</span> Gérer les requêtes…</span> : apparaît dès qu'une requête existe et ouvre « Mes requêtes », où <span class="bouton bouton-icone"><span class="mi">edit</span></span> renomme et <span class="bouton bouton-icone"><span class="mi">delete_outline</span></span> supprime une requête, après confirmation. Supprimer une requête ne touche pas aux documents.

!!! warning
    Depuis cette liste, vous ne changez pas le statut d'un bilan. Appuyez sur le bilan pour l'ouvrir et le modifier.