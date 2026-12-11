# Exporter un bilan en PDF

Ouvrez le bilan, appuyez sur <span class="bouton bouton-icone"><span class="mi">more_vert</span></span>, puis choisissez <span class="bouton bouton-menu"><span class="mi">picture_as_pdf</span> Exporter en PDF</span>. Le formulaire s'ouvre. Réglez-le, puis appuyez sur <span class="bouton bouton-plein"><span class="mi">picture_as_pdf</span> Générer et enregistrer</span>. KapSuivi génère le PDF et vous demande où l'enregistrer. Si vous fermez le sélecteur de fichier sans choisir d'emplacement, le formulaire reste ouvert. Une fois le PDF enregistré, KapSuivi affiche « PDF enregistré » avec son emplacement.

Le formulaire propose :

- **Texte libre (facultatif)** : un texte inséré après l'en-tête du praticien, avant la signature. Il bénéficie de la correction orthographique, si elle est active.
- **Exporter le détail des scores en annexe** : ajoute le détail des scores à la fin du PDF.
- **Exporter les champs non remplis** : décochez-la pour omettre les champs vides.

KapSuivi retient ces trois réglages pour le traitement : ils sont repris à votre prochain export.

Le PDF reprend l'en-tête de vos informations de praticien, les informations du patient et le contenu du bilan. Il n'inclut pas les éléments désactivés ni ceux marqués « invisibles dans le PDF », ni les champs vidéo. Le nom du fichier proposé est de la forme NOM_Prénom_Titre-du-bilan_AAAA-MM-JJ.pdf.

Si le nom et prénom ou la profession du praticien manquent, le formulaire affiche un avertissement : l'en-tête sera incomplet. Complétez-les dans Paramètres, **Informations praticien**.

!!! warning "Données en clair"
    Le PDF contient les données du patient **en clair**. Envoyez-le par votre messagerie sécurisée, puis supprimez le fichier s'il ne vous est plus utile.

![Formulaire d'export PDF](../assets/captures/bilan-export-pdf.png){ .capture-img }

Voir aussi : [Sécurité et confidentialité](../configuration/securite.md#documents-exportes).