# Patients

L'écran Patients affiche la liste de tous vos patients, classée par ordre alphabétique (NOM Prénom).

![Liste des patients](../assets/captures/patients-liste.png){ .capture-img }

## Créer un patient

1. Appuyez sur <span class="bouton bouton-fab"><span class="mi">person_add</span> Nouveau patient</span>.
2. Renseignez les trois champs obligatoires : **Nom**, **Prénom** et **Date de naissance**. Vous pouvez aussi saisir le **NIR** (numéro de sécurité sociale), l'**Email** et le **Genre**.
3. Appuyez sur <span class="bouton bouton-plein"><span class="mi">check</span> Créer le patient</span>.

KapSuivi met le nom en majuscules, et chaque mot du prénom commence par une majuscule.

!!! warning "Doublon possible"
    Avant l'enregistrement, KapSuivi vérifie si un patient porte déjà le même nom, le même prénom et la même date de naissance, ou le même numéro de sécurité sociale. Dans ce cas, il affiche un message avec le patient existant. Vérifiez que vous ne créez pas un doublon, puis appuyez sur <span class="bouton bouton-plein">Créer quand même</span> ou sur <span class="bouton bouton-texte">Annuler</span>.

## Retrouver un patient

Tapez le nom ou le prénom dans le champ de recherche **Rechercher un patient...**. La liste se filtre pendant la saisie.

## Modifier la fiche d'un patient

Ouvrez le patient depuis la liste. La fiche a deux onglets : <span class="onglet"><span class="mi">medical_services</span> Traitements</span> et <span class="onglet"><span class="mi">info</span> Infos</span>. L'onglet Infos est organisé en trois blocs : **Administratif**, **Données de santé** et **Mode de vie**. Chaque bloc a son crayon <span class="bouton bouton-icone"><span class="mi">edit</span></span> pour le modifier séparément. Dans le formulaire, appuyez sur <span class="bouton bouton-plein"><span class="mi">check</span> Enregistrer</span>.

Le numéro de sécurité sociale est contrôlé à la saisie. Le genre se remplit à partir du numéro si vous ne l'avez pas indiqué.

![Fiche patient, bloc Administratif](../assets/captures/patient-infos.png){ .capture-img }

## Photo du patient

Dans la barre supérieure de la fiche, appuyez sur l'avatar du patient (il porte une petite pastille de caméra). Un menu propose :

- <span class="bouton bouton-menu"><span class="mi">camera_alt</span> Prendre une photo</span> et <span class="bouton bouton-menu"><span class="mi">photo_library</span> Choisir depuis la galerie</span> sur tablette et smartphone ;
- <span class="bouton bouton-menu"><span class="mi">image</span> Choisir une image</span> sur ordinateur, où il n'y a pas de caméra ;
- <span class="bouton bouton-menu"><span class="mi">movie</span> Depuis une vidéo</span> sur Android : vous choisissez une image dans une vidéo, qui n'est pas copiée dans KapSuivi ;
- <span class="bouton bouton-menu"><span class="mi">delete</span> Supprimer la photo</span>, si le patient en a une.

La photo est ensuite recadrée en carré, puis enregistrée chiffrée.

![Menu de la photo du patient](../assets/captures/patient-avatar.png){ .capture-img }

## Supprimer un patient

Dans la barre supérieure de la fiche, appuyez sur <span class="bouton bouton-icone"><span class="mi">delete</span></span>. KapSuivi demande : « Supprimer ce patient ? ». Confirmez avec <span class="bouton bouton-plein">Supprimer</span>.

!!! warning "Suppression définitive"
    La suppression est irréversible et efface le patient avec tous ses documents. Faites une sauvegarde avant si vous voulez garder une trace.