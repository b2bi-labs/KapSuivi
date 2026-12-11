# Partager des modèles (.ksmodele)

Vous pouvez transmettre vos modèles de bilans, vos scores et vos fonds de schéma à un confrère. L'échange passe par un fichier au format **.ksmodele**.

!!! warning "Fichier non chiffré"
    Le fichier `.ksmodele` n'est pas chiffré. Il ne contient aucune donnée de patient, mais ne l'envoyez qu'à des personnes de confiance.

## Exporter

Deux points d'entrée :

- depuis l'écran **Base Bilan**, menu <span class="bouton bouton-icone"><span class="mi">more_vert</span></span> (à droite des onglets), choix <span class="bouton bouton-menu"><span class="mi">file_upload</span> Exporter des éléments</span> ;
- depuis l'**éditeur de modèle**, menu <span class="bouton bouton-icone"><span class="mi">more_vert</span></span>, choix <span class="bouton bouton-menu"><span class="mi">file_upload</span> Exporter</span>. Le modèle ouvert est alors déjà coché. Ce choix est grisé tant que vous n'avez pas sauvegardé vos modifications.

Dans l'assistant d'export :

1. Cochez les modèles, scores et fonds de body chart à partager. Chaque groupe peut se replier et dispose d'un bouton <span class="bouton bouton-texte">Tout sélectionner</span> (qui devient <span class="bouton bouton-texte">Tout désélectionner</span>). Les scores et fonds utilisés par un modèle coché sont cochés automatiquement et ne peuvent pas être décochés.
2. Ajoutez une description si vous le souhaitez (champ **Description (facultatif)**).
3. Appuyez sur <span class="bouton bouton-action"><span class="mi">file_upload</span> Exporter</span>, puis indiquez l'emplacement où enregistrer le fichier. Le bouton reste grisé tant que rien n'est coché.

![Assistant d'export .ksmodele](../../assets/captures/partage-export.png){ .capture-img }

## Importer

1. Dans l'écran Base Bilan, menu <span class="bouton bouton-icone"><span class="mi">more_vert</span></span>, choisissez <span class="bouton bouton-menu"><span class="mi">file_download</span> Importer un fichier</span>, puis sélectionnez le fichier reçu.
2. KapSuivi affiche le contenu dans les groupes **Modèles**, **Scores** et **Fonds de body chart**, avec pour chaque élément un statut :
    - **Nouveau** : absent de votre Base Bilan, il sera ajouté ;
    - **Identique** : déjà présent à l'identique, il est réutilisé sans action de votre part ;
    - **En conflit** : un élément de même identité existe déjà, mais son contenu diffère.
3. Les éléments nouveaux et en conflit sont cochés d'office. Décochez ceux que vous ne voulez pas importer. Un score ou un fond nécessaire à un modèle coché est marqué « requis par un modèle » et ne peut pas être décoché.
4. Pour chaque conflit coché, choisissez un segment :
    - <span class="bouton bouton-segment actif"><span class="mi">check</span> Écraser</span> : remplace votre élément par celui du fichier (choix par défaut) ;
    - <span class="bouton bouton-segment">Ignorer</span> : garde le vôtre ;
    - <span class="bouton bouton-segment">Copier</span> : importe l'élément du fichier comme un nouvel élément.
5. Appuyez sur <span class="bouton bouton-action"><span class="mi">file_download</span> Importer</span>. Le compteur à gauche indique le nombre d'éléments qui seront importés. L'import se fait en une seule opération : en cas d'erreur, rien n'est modifié.

![Récapitulatif d'import avec statuts et conflits](../../assets/captures/partage-import.png){ .capture-img }