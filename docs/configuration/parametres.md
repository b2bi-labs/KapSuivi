# Paramètres

L'écran <span class="onglet"><span class="mi">settings</span> Paramètres</span> regroupe les réglages de l'application. Il se compose des groupes **Praticien**, **Sécurité**, **Apparence**, **Saisie** (Android et Windows seulement), **Tags** et **Sauvegarde et restauration**.

![Écran Paramètres](../assets/captures/parametres.png){ .capture-img }

## Informations praticien

Vos nom, profession, coordonnées, numéros ADELI et RPPS, et votre signature. Voir [Premiers pas](../demarrer/premiers-pas.md#3-renseigner-vos-informations-de-praticien).

## Changer le code PIN

Appuyez sur <span class="bouton bouton-menu"><span class="mi">pin</span> Changer le code PIN</span> (sous-titre : « Code à 8 chiffres demandé à chaque démarrage »). KapSuivi demande trois saisies : le code actuel, le nouveau code, puis sa confirmation. Le nouveau code doit être différent de l'actuel. Un message « Code PIN modifié. » confirme le changement.

Chaque saisie erronée du code actuel compte dans les essais autorisés. Au bout de 5 essais, l'accès est bloqué 15 minutes.

## Déverrouillage biométrique

L'interrupteur **Déverrouillage biométrique** (sous-titre : « Empreinte ou visage, en complément du code PIN ») permet de rouvrir l'application verrouillée sans saisir le code. Il est prévu pour les appareils Android compatibles. Pour l'activer, KapSuivi vous demande de vous authentifier une première fois. L'interrupteur est grisé si l'appareil n'offre aucune biométrie. Au démarrage de l'application, le code PIN reste obligatoire.

## Apparence

Choisissez **Suivre le système**, **Clair** ou **Sombre**.

## Tags

Les tags classent vos traitements et vos bilans. Il existe deux listes :

- <span class="bouton bouton-menu"><span class="mi">label</span> Tags de Traitement</span> : pour classer les traitements ;
- <span class="bouton bouton-menu"><span class="mi">sell</span> Tags de Bilan</span> : pour classer les bilans.

Dans chaque liste :

1. Appuyez sur <span class="bouton bouton-fab"><span class="mi">add</span> Nouveau tag</span>.
2. Saisissez un nom, choisissez une couleur, puis appuyez sur <span class="bouton bouton-plein"><span class="mi">check</span> Créer</span>.
3. Pour changer un tag, appuyez sur <span class="bouton bouton-icone"><span class="mi">edit</span></span>, puis sur <span class="bouton bouton-plein"><span class="mi">check</span> Enregistrer</span>.
4. Pour le supprimer, appuyez sur <span class="bouton bouton-icone"><span class="mi">delete_outline</span></span> et confirmez.

Supprimer un tag le retire de tous les traitements, ou de tous les bilans, qui l'utilisent.

![Gestion des tags](../assets/captures/parametres-tags.png){ .capture-img }

## Correction orthographique

Dans le groupe **Saisie**, l'interrupteur **Correction orthographique** souligne les mots inconnus dans les champs de texte libre et propose des corrections.

Tout se passe sur l'appareil : aucun texte n'est envoyé en ligne. Ce groupe n'apparaît que sur Android et sur Windows.

## Sauvegarde et restauration

Le groupe **Sauvegarde et restauration** permet d'exporter une sauvegarde, de l'importer et d'afficher la clé de sauvegarde. Il fait l'objet d'une rubrique à part : voir [Sauvegarde et restauration](../sauvegarde/index.md).