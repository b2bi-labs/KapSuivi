# Restaurer une sauvegarde

La restauration **remplace les données de l'appareil** par celles de la sauvegarde. Tout ce qui a été saisi depuis la date de la sauvegarde est perdu.

Vous aurez besoin :

- du **fichier de sauvegarde** (extension `.ksbak`) ;
- du **pass** correspondant : voir [Clé de sauvegarde](cle-de-sauvegarde.md). Si le fichier a été créé sur cet appareil avec le pass actuel, KapSuivi le reconnaît et ne le demande pas.

## Étapes

1. Ouvrez <span class="onglet"><span class="mi">settings</span> Paramètres</span>, groupe **Sauvegarde et restauration**.
2. Appuyez sur <span class="bouton bouton-menu"><span class="mi">settings_backup_restore</span> Importer une sauvegarde</span>.
3. Saisissez votre code PIN.
4. Lisez l'avertissement : les données de l'appareil sont remplacées, mises de côté et rétablies automatiquement si la restauration échoue, le code PIN de l'appareil est conservé, l'application se fermera à la fin. Appuyez sur <span class="bouton bouton-texte">Choisir le fichier</span>.
5. Choisissez le fichier de sauvegarde.
6. Si KapSuivi ne reconnaît pas le pass, saisissez-le, puis appuyez sur <span class="bouton bouton-plein">Valider</span>. Sur Android et iOS, vous pouvez appuyer sur <span class="bouton bouton-texte"><span class="mi">qr_code_scanner</span> Scanner le QR code</span> pour lire la fiche.
7. Consultez la fenêtre **Sauvegarde à restaurer** : date, praticien, appareil, version, nombre de patients, de traitements, de bilans, de modèles, de scores, de fonds et de médias.
8. Appuyez sur <span class="bouton bouton-plein">Restaurer</span> pour lancer l'opération, ou sur <span class="bouton bouton-texte">Annuler</span> pour renoncer.
9. Attendez la fin. À la fin, appuyez sur <span class="bouton bouton-plein">Fermer l'application</span> (sur iOS, <span class="bouton bouton-plein">Terminé</span> : fermez puis relancez l'application vous-même).
10. Relancez KapSuivi et déverrouillez-le avec votre code PIN. L'écran **Restauration à confirmer** apparaît.

![Récapitulatif avant restauration](../assets/captures/sauvegarde-restaurer-recap.png){ .capture-img }

## Confirmer ou annuler

Tant que vous n'avez pas décidé, l'application reste sur l'écran **Restauration à confirmer**. Il compare le contenu de la sauvegarde et celui de la base restaurée, et indique le résultat de deux contrôles : **Intégrité de la base** et **Cohérence des liens entre données**.

- <span class="bouton bouton-plein">Confirmer la restauration</span> supprime définitivement les données précédentes de l'appareil. Une dernière confirmation est demandée. Si les nombres diffèrent, cochez d'abord la case qui reconnaît l'écart. Si la base restaurée n'est pas saine, ce bouton reste inactif.
- <span class="bouton bouton-contour">Annuler et revenir à l'état précédent</span> abandonne les données restaurées et rétablit les anciennes. L'application se ferme : relancez-la.

Si la restauration échoue en cours de route, KapSuivi revient automatiquement à l'état précédent : vos données actuelles ne sont pas perdues. Le résultat reste affiché dans les Paramètres (« Dernière restauration : échec », « annulée » ou « réussie ») jusqu'à ce que vous appuyiez sur <span class="bouton bouton-texte">OK</span>.

KapSuivi refuse une sauvegarde créée par une version plus récente de l'application, et une restauration si l'espace libre est insuffisant. Une sauvegarde plus ancienne est mise à jour automatiquement.

## Sur un autre appareil

La sauvegarde ne dépend pas de l'appareil d'origine. Installez KapSuivi sur le nouvel appareil et créez un code PIN : KapSuivi le demande avant toute restauration, et ce code PIN est conservé. Importez ensuite le fichier avec son pass.

## En cas de problème

Si le fichier ne s'importe pas, voir [Dépannage](../aide/depannage.md#un-fichier-de-sauvegarde-ne-simporte-pas).