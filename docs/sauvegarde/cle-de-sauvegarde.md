# Clé de sauvegarde (pass)

Le **pass** est le secret qui chiffre vos sauvegardes. Une sauvegarde ne se restaure qu'avec le pass qui lui correspond. KapSuivi le crée tout seul à la première utilisation.

Dans <span class="onglet"><span class="mi">settings</span> Paramètres</span>, groupe **Sauvegarde et restauration**, appuyez sur <span class="bouton bouton-menu"><span class="mi">key</span> Clé de sauvegarde</span>. KapSuivi demande d'abord votre code PIN, puis affiche :

- le pass, en 28 caractères répartis en groupes séparés par des tirets ;
- son **QR code**.

Deux boutons permettent d'agir sur le pass :

- <span class="bouton bouton-contour"><span class="mi">print</span> Imprimer la fiche</span> ouvre l'impression du système avec la fiche de clé de sauvegarde (le pass et son QR code) ;
- <span class="bouton bouton-texte"><span class="mi">refresh</span> Générer un nouveau pass</span> crée un autre pass, après confirmation. Les prochaines sauvegardes l'utilisent. Les sauvegardes déjà faites ne s'ouvrent qu'avec la fiche de l'ancien pass : gardez-la.

Tant que le pass n'est pas confirmé, cochez **J'ai noté ou imprimé ce pass**, puis appuyez sur <span class="bouton bouton-plein">Confirmer</span>. L'écran affiche ensuite « Pass confirmé sur cet appareil ». Appuyez sur <span class="bouton bouton-texte">Fermer</span> pour revenir aux Paramètres.

!!! danger "Sans le pass, la sauvegarde est perdue"
    Il n'existe aucun moyen de rouvrir une sauvegarde sans son pass. Ne comptez pas sur votre mémoire.

## Où le conserver

- Imprimez la fiche et rangez-la **à l'écart de l'appareil et du fichier de sauvegarde**, par exemple avec vos documents professionnels importants.
- Ne la stockez pas au même endroit que le fichier : qui détient les deux peut lire vos données.
- Ne l'envoyez pas par un message non sécurisé.

## Le retrouver à la restauration

À la restauration, vous saisissez le pass (les majuscules, les tirets et les espaces n'ont pas d'importance), ou vous scannez le QR code de la fiche avec l'appareil photo de l'application (Android et iOS seulement). Voir [Restaurer une sauvegarde](restaurer.md).

![Clé de sauvegarde : pass, QR code et impression](../assets/captures/sauvegarde-cle.png){ .capture-img }