# Sécurité et confidentialité

Les données de santé de vos patients sont sensibles. KapSuivi est conçu pour les garder chez vous.

## Où sont mes données

- Elles sont enregistrées **sur l'appareil**, dans l'espace privé de l'application.
- Aucun compte en ligne n'est requis, et aucun serveur ne reçoit vos données.
- La base de données et les photos sont chiffrées sur l'appareil.
- Les seuls transferts sont ceux que vous lancez vous-même : export d'un bilan en PDF, sauvegarde, partage d'un modèle.
- Une sauvegarde est chiffrée. Un PDF de bilan et un fichier de modèles `.ksmodele` ne le sont pas (voir plus bas).

## Verrouillage

L'application se verrouille :

- **10 minutes** après son passage en arrière-plan. Si vous revenez avant, elle reste ouverte ;
- après **15 minutes d'inactivité** (aucun toucher, clic ni touche) ;
- immédiatement quand vous la fermez.

Quand l'écran de verrouillage apparaît, l'écran en cours reste en place derrière, masqué. Après le déverrouillage, vous retrouvez vos saisies non enregistrées.

Pour la reprendre, saisissez votre code PIN, ou, sur un appareil Android compatible, utilisez la biométrie si vous l'avez activée. La biométrie ne sert qu'à rouvrir une application déjà lancée : au démarrage de l'application, le code PIN est toujours demandé.

![Écran de verrouillage : saisie du code PIN](../assets/captures/ecran-verrouillage.png){ .capture-img }

Après 5 essais erronés, l'accès est bloqué 15 minutes.

!!! warning "Votre code PIN"
    Ne partagez pas votre code PIN, et ne laissez pas l'application ouverte sur un appareil que d'autres peuvent utiliser.

## Documents exportés

Un PDF de bilan contient les données du patient en clair, contrairement à l'application. Une fois transmis, conservez-le dans un espace sécurisé, ou supprimez-le. Voir [Exporter un bilan en PDF](../utilisation/export-pdf.md).

## Fichiers de modèles

Un fichier `.ksmodele` contient des modèles, des scores et des fonds de schémas, sans donnée de patient. Il n'est pas chiffré. Voir [Partage de modèles](base-bilan/partage-ksmodele.md).

## Sauvegardes

Une sauvegarde contient vos données. Conservez-la hors de l'appareil, dans un lieu sûr, et gardez la clé de sauvegarde séparée du fichier. Voir [Sauvegarde et restauration](../sauvegarde/index.md).
