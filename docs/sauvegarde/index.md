# Sauvegarde et restauration

KapSuivi fonctionne sans serveur ni compte en ligne : vos données ne sont qu'à un seul endroit, l'appareil que vous utilisez. La sauvegarde est donc la seule copie de secours de vos dossiers patients.

!!! danger "La sauvegarde est de votre responsabilité"
    Personne d'autre que vous ne détient une copie de vos données. Si l'appareil est perdu, volé, cassé ou réinitialisé, et que vous n'avez pas de sauvegarde exploitable, **vos données patients sont définitivement perdues**. Il en va de même si vous avez la sauvegarde mais plus le pass qui permet de la restaurer.

## Ce qu'il faut retenir

- **Faites des sauvegardes régulières**, et avant toute mise à jour de l'application ou tout changement d'appareil.
- **Copiez le fichier de sauvegarde hors de l'appareil** : une sauvegarde qui reste sur l'appareil disparaît avec lui.
- **Conservez le pass séparément du fichier**, sur la fiche de clé de sauvegarde. Le fichier est chiffré : sans le pass, il est inutilisable.
- **Vérifiez de temps en temps** que vous savez retrouver votre fichier et votre pass.

## Dans cette rubrique

1. [Exporter une sauvegarde](exporter.md) : créer le fichier.
2. [Clé de sauvegarde (pass)](cle-de-sauvegarde.md) : la conserver et la retrouver.
3. [Restaurer une sauvegarde](restaurer.md) : récupérer vos données sur cet appareil ou sur un autre.

## Comment ça marche

Une sauvegarde est un fichier unique, chiffré à l'aide d'un **pass** propre à votre sauvegarde. Ce pass ne dépend ni de votre code PIN ni de l'appareil : vous pouvez donc restaurer vos données sur un autre appareil, même après un changement de code PIN.

La sauvegarde contient les données de la base (patients, traitements, bilans, modèles, scores, fonds de body chart, informations du praticien, tags) et les médias chiffrés (photos, signature, fonds importés). Elle ne contient ni votre code PIN ni les clés de l'appareil.

La sauvegarde et la restauration se trouvent dans <span class="onglet"><span class="mi">settings</span> Paramètres</span>, groupe **Sauvegarde et restauration**. Ce groupe propose <span class="bouton bouton-menu"><span class="mi">backup</span> Exporter une sauvegarde</span>, <span class="bouton bouton-menu"><span class="mi">settings_backup_restore</span> Importer une sauvegarde</span> et <span class="bouton bouton-menu"><span class="mi">key</span> Clé de sauvegarde</span>.