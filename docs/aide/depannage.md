# Dépannage

## J'ai oublié mon code PIN

<!-- À VÉRIFIER : sous Windows, aucune procédure de remise à zéro n'est accessible depuis l'écran de verrouillage ; seul l'écran « Données illisibles » propose « Réinitialiser les données… ». Confirmer la marche à suivre avant publication. -->
Le code PIN n'est enregistré nulle part et ne peut pas être récupéré. Sans lui, KapSuivi ne peut pas ouvrir vos données. Si vous avez un fichier de sauvegarde et son pass, vous pourrez les restaurer dans une installation vide, avec un nouveau code (voir [Restaurer](../sauvegarde/restaurer.md)). Sans sauvegarde, les données sont perdues.

## L'accès est bloqué

Après 5 essais erronés, l'écran affiche « Trop d'essais. Réessayez dans 15 minutes. ». Le délai restant diminue ensuite (« … dans 3 minutes. »). Patientez, puis saisissez le bon code. Un message « PIN incorrect. N tentative(s) restante(s). » vous prévient avant le blocage.

## Un message indique que la clé de l'appareil est illisible

En changeant votre code PIN, KapSuivi peut afficher « La clé de l'appareil est illisible. Redémarrez l'application. ». Fermez l'application complètement, puis rouvrez-la.

## L'écran « Données illisibles » ou « Base endommagée » s'affiche

Au démarrage, KapSuivi n'a pas pu ouvrir vos données : la clé est introuvable (« Données illisibles ») ou la base ne s'ouvre pas avec elle (« Base endommagée »). KapSuivi ne modifie ni ne supprime rien. Fermez et relancez l'application : l'incident est parfois passager.

Si le message revient, seule une sauvegarde permet de récupérer vos données. Munissez-vous du fichier `.ksbak` et de la fiche du pass. Sur Android et sur Windows, l'écran propose <span class="bouton bouton-contour"><span class="mi">delete_forever</span> Réinitialiser les données…</span>. Ce bouton supprime toutes les données de l'appareil, après une confirmation. N'y touchez pas avant d'avoir vérifié que vous avez la sauvegarde et son pass. Relancez ensuite KapSuivi, choisissez un nouveau code PIN, puis importez la sauvegarde depuis <span class="onglet"><span class="mi">settings</span> Paramètres</span>.

## Un fichier de sauvegarde ne s'importe pas

- Vérifiez que vous avez le fichier de sauvegarde et le pass qui lui correspond (voir [Clé de sauvegarde](../sauvegarde/cle-de-sauvegarde.md)).
- Vérifiez que le fichier n'a pas été modifié ou tronqué pendant son transfert.
- Si le problème persiste, conservez le fichier et faites-le examiner avant de le supprimer.

## Une modification de bilan n'est pas enregistrée

Un bilan s'enregistre au fil de la saisie. Sous le titre du bilan, l'indicateur affiche « Enregistrement… » puis « Enregistré ». En cas d'échec, il affiche « Échec de l'enregistrement — Réessayer ». Appuyez sur ce message pour relancer l'enregistrement. Si vous quittez le bilan alors que l'échec persiste, KapSuivi affiche « Enregistrement impossible » et vous propose de rester (<span class="bouton bouton-texte">Rester</span>) ou de quitter en perdant les dernières modifications (<span class="bouton bouton-plein">Quitter quand même</span>).

## La correction orthographique ne souligne rien

Vérifiez que l'interrupteur est activé dans [Paramètres](../configuration/parametres.md#correction-orthographique). La correction n'est disponible que sur Android et sur Windows.