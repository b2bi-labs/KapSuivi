# Sauvegarde et restauration — Requirements

## Introduction

Cette fonctionnalité exporte l'instance locale complète de KapSuivi (base, médias, fonds de body chart) dans un fichier unique chiffré (`.ksbak`), puis permet de la réimporter pour remplacer les données de l'appareil.

La sauvegarde est protégée par un pass de sauvegarde généré par l'application. Il n'existe qu'un pass actif à la fois. Il est conservé en base, synchronisé, et imprimable sur une fiche avec QR code. Le fichier ne contient jamais le secret en clair.

Hors périmètre : l'export des données patient `.ksdata`, le partage de la Base Bilan `.ksmodele`, et la synchronisation elle-même. Cette spec amende la spec `synchronisation` (voir Dépendances).

## Glossaire

- **Pass** : secret de 128 bits généré par l'application, encodé en Crockford Base32 (26 caractères) suivi d'une somme de contrôle (2 caractères). Un seul pass actif, stocké en base et synchronisé.
- **Fiche de pass** : document imprimable contenant le pass, son QR code, son uuid, la date d'émission et la version de l'application.
- **Pass vérifié** : pass que l'utilisateur a confirmé avoir noté ou imprimé, sur cet appareil. Cet état est local et n'est pas synchronisé.
- **Instance** : ensemble des données d'un appareil, identifié par un `instance_id`.
- **Compteurs** : nombre de patients, traitements, bilans, modèles de bilan, scores, fonds de body chart et médias, calculés sur le périmètre exporté (Requirement 6).
- **Groupe Sauvegarde et restauration** : entrées Exporter une sauvegarde, Importer une sauvegarde et Clé de sauvegarde, dans les Paramètres.
- **Dossiers de bascule** : `bak_*` (données mises de côté) et `in_*` (données restaurées en préparation).

## Requirements

### Requirement 1 — Pass de sauvegarde

**User story:** En tant que kinésithérapeute, je veux qu'un pass robuste soit généré pour moi, afin de ne pas avoir à choisir de mot de passe.

1. WHEN un pass est nécessaire et qu'aucun pass n'existe, THE système SHALL générer un pass aléatoire de 128 bits à partir d'une source cryptographique.
2. THE pass SHALL être affiché en sept groupes de quatre caractères séparés par des tirets, suivi de sa somme de contrôle.
3. WHEN l'utilisateur saisit un pass, THE système SHALL accepter les minuscules, les tirets et les espaces, et vérifier la somme de contrôle avant toute tentative de déchiffrement.
4. THE système SHALL conserver un seul pass actif. Une régénération le remplace par un nouveau pass, et l'ancien n'est pas conservé sur l'appareil.
5. THE pass SHALL être régénéré seulement dans deux cas : sur action manuelle de l'utilisateur, ou à la révocation d'un appairage de synchronisation.
6. THE fichier `.ksbak` SHALL n'exposer en clair que l'uuid du pass utilisé, jamais le secret.

### Requirement 2 — Fiche de pass imprimable

**User story:** En tant que kinésithérapeute, je veux imprimer une fiche de pass, afin de conserver le secret hors de l'appareil.

1. THE système SHALL permettre d'imprimer la fiche depuis l'écran Clé de sauvegarde.
2. THE fiche SHALL contenir le pass en texte et en QR code, l'uuid du pass, la date d'émission, la version de l'application et un avertissement : conserver la fiche précieusement, car sans le pass les sauvegardes sont irrécupérables après un wipe complet ou un changement d'appareil.
3. THE fiche SHALL ne contenir ni donnée patient, ni nom du praticien, ni nom de l'appareil.
4. THE impression SHALL passer par le paquet `printing`. Le partage (`share_plus`) n'est pas utilisé pour cette fiche.

### Requirement 3 — Vérification du pass avant une sauvegarde

**User story:** En tant que kinésithérapeute, je veux être certain d'avoir noté mon pass avant de créer une sauvegarde.

1. WHILE le pass actif n'est pas vérifié, THE système SHALL bloquer la création d'un fichier `.ksbak`.
2. THE système SHALL, pour lever ce blocage, afficher le pass en texte et en QR code, avec une case à cocher explicite indiquant que le pass est noté ou imprimé.
3. WHEN l'utilisateur confirme, THE système SHALL marquer le pass comme vérifié sur cet appareil.
4. THE restauration n'est pas soumise à cette règle.

### Requirement 4 — Accès protégé par PIN

**User story:** En tant que kinésithérapeute, je veux que mon PIN soit demandé pour toute opération sensible, afin qu'une personne ayant accès à l'appareil déverrouillé ne puisse pas exporter les données ni le pass.

1. THE page Paramètres SHALL contenir un groupe « Sauvegarde et restauration » avec les entrées Exporter une sauvegarde, Importer une sauvegarde et Clé de sauvegarde.
2. WHEN l'utilisateur lance une opération de ce groupe, THE système SHALL exiger la saisie du PIN de l'appareil. Cette exigence s'applique à chaque opération, à chaque ouverture de l'écran Clé de sauvegarde, et à chaque ouverture de la fiche. La revalidation n'est jamais mise en cache.
3. WHEN le PIN saisi est erroné, THE système SHALL compter l'échec dans le compteur partagé avec l'écran de déverrouillage. Après 5 échecs, le blocage de 15 minutes s'applique aussi à l'opération.
4. THE PIN de l'appareil SHALL être conservé tel quel lors d'une restauration. Le hash du PIN n'est jamais inclus dans une sauvegarde.

### Requirement 5 — Avertissements et confirmation

**User story:** En tant que kinésithérapeute, je veux comprendre les conséquences d'une opération avant de la lancer.

1. AVANT toute exportation, restauration ou régénération de pass, THE système SHALL afficher une explication courte et les avertissements propres à l'opération, et n'exécuter l'opération qu'après confirmation explicite. Le bouton d'annulation est le choix par défaut.
2. Les avertissements SHALL contenir au minimum :
   - **Export** : le fichier contient toutes les données patient. Il est chiffré avec le pass, sans lequel il est irrécupérable. Le pass doit être conservé séparément du fichier.
   - **Import** : toutes les données de cet appareil seront remplacées. Elles sont mises de côté et restaurées automatiquement si la restauration échoue. Tous les appairages de synchronisation seront révoqués. Le PIN de cet appareil est conservé. Le pass devra être revérifié. L'application se fermera à la fin de la restauration ; il faudra la relancer.
   - **Régénération** : les prochaines sauvegardes utiliseront le nouveau pass. Les sauvegardes faites avec l'ancien pass ne s'ouvriront qu'avec la fiche de cet ancien pass.

### Requirement 6 — Périmètre exporté et compteurs

**User story:** En tant que kinésithérapeute, je veux que la sauvegarde contienne mes données utiles et seulement elles, et que je puisse vérifier qu'elle est complète.

1. THE export SHALL inclure : les patients (y compris archivés), les traitements, les bilans, les modèles de bilan, les scores, les fonds de body chart non masqués, les fonds masqués encore référencés par un modèle ou un bilan, et les médias référencés (avatars, signature, photos de bilan).
2. THE export SHALL exclure : les fonds masqués non référencés, les médias orphelins, les lignes orphelines (sans parent), et les éléments supprimés.
3. Les compteurs SHALL être calculés sur ce même périmètre, à l'export (inscrits dans les métadonnées chiffrées) et à la restauration (recalculés sur la base restaurée).
4. Le recensement des références SHALL couvrir toutes les colonnes et tous les champs JSON qui référencent un média ou un fond. Un test SHALL vérifier cette exhaustivité. En cas de doute sur une référence, le média SHALL être conservé.
5. L'export SHALL travailler sur un instantané de la base. La base de production n'est jamais modifiée par l'export.

### Requirement 7 — Création d'une sauvegarde

**User story:** En tant que kinésithérapeute, je veux produire un fichier unique contenant toutes mes données utiles.

1. WHEN l'export est confirmé, THE système SHALL produire un fichier `.ksbak` unique, enregistré à l'emplacement choisi par l'utilisateur.
2. L'export ne crée pas de copie de sécurité. Il ne modifie aucune donnée.
3. THE fichier SHALL comporter un en-tête en clair (marque du format, version du format, uuid du pass, sel, en-tête du flux chiffré, taille des messages) et un corps chiffré.
4. Le premier message chiffré SHALL contenir les métadonnées : version du schéma, version de l'application, date de création, nom du praticien, nom de l'appareil, taille des données et compteurs.
5. Les messages suivants SHALL contenir les entrées de la base (SQLite, en clair à l'intérieur du flux), les médias déchiffrés et les fonds de body chart.
6. Le chiffrement SHALL être authentifié par message. L'en-tête complet SHALL être inclus comme donnée associée à chaque message. Le dernier message SHALL porter le tag de fin de flux.
7. Les chemins des entrées SHALL être limités à `db/`, `media/` et `body_charts/`.
8. THE fichier SHALL exclure : le PIN, les réglages biométrie et thème, la clé de base, la liste locale des pass vérifiés, les identités de synchronisation.
9. En cas d'échec, THE système SHALL supprimer le fichier partiel et afficher un message explicite. Les fichiers temporaires SHALL être supprimés dans tous les cas.

### Requirement 8 — Restauration

**User story:** En tant que kinésithérapeute, je veux restaurer une sauvegarde après une panne, une réinstallation ou un changement d'appareil, en connaissant précisément ce que je vais restaurer.

1. Avant le choix du fichier, THE système SHALL exiger la revalidation du PIN, puis afficher les avertissements et demander confirmation (Requirements 4 et 5).
2. THE système SHALL lire l'en-tête du fichier. Une marque ou une version de format inconnue SHALL entraîner un refus.
3. THE système SHALL utiliser le pass local dont l'uuid coïncide avec celui de l'en-tête. Si aucun pass local ne convient, ou si le déchiffrement échoue avec lui, THE système SHALL demander le pass, saisi au clavier ou scanné par QR code (Requirement 12).
4. THE système SHALL déchiffrer le premier message (métadonnées). Si le déchiffrement échoue, THE système SHALL afficher « Pass incorrect ou fichier altéré » et ne modifier aucune donnée.
5. IF la version du schéma de la sauvegarde est plus récente que celle de l'application, THE système SHALL refuser la restauration. IF elle est plus ancienne, THE système SHALL migrer la base restaurée vers le schéma courant.
6. THE système SHALL afficher, avant confirmation, la date, le nom du praticien, le nom de l'appareil, la version de l'application et les compteurs de la sauvegarde.
7. AVANT toute modification, THE système SHALL vérifier que l'espace libre est au moins égal à la taille des données. Sinon, il refuse la restauration.
8. THE système SHALL préparer la restauration dans les dossiers `in_*`, sans toucher à la production. Une erreur à ce stade supprime les `in_*` et produit le résultat `échec`.
9. THE bascule SHALL remplacer la production par les `in_*` en renommant les dossiers existants en `bak_*` (Requirement 10).
10. THE pass restauré SHALL remplacer le pass local, et être marqué non vérifié sur cet appareil.
11. THE restauration SHALL révoquer tous les appairages de synchronisation, réinitialiser les métadonnées de synchronisation, et attribuer un nouvel `instance_id`.
12. THE restauration SHALL être refusée pendant une synchronisation en cours.
13. Une fois la bascule réussie, THE système SHALL se fermer après affichage du résultat. Au lancement suivant, la décision de confirmation ou d'annulation est bloquante (Requirement 9).
14. THE restauration SHALL rester possible quand la base locale est illisible ou que sa clé est absente (Requirement 16.7). Dans ce cas, la base préparée dans `in_*` est chiffrée avec une clé neuve, créée par `GestionnaireCles`, et la base illisible est mise de côté dans `bak_*` comme les autres éléments.

### Requirement 9 — Confirmation ou annulation de la restauration

**User story:** En tant que kinésithérapeute, je veux vérifier que la restauration est complète avant de supprimer l'état précédent, et pouvoir revenir en arrière.

1. WHILE une restauration réussie n'a pas été confirmée ou annulée, THE système SHALL n'afficher que l'écran « Restauration à confirmer », après déverrouillage. Cette décision reste en attente même si l'application est fermée ou tuée. Il n'existe aucune option « plus tard ».
2. Cet écran SHALL afficher les compteurs de la sauvegarde et les compteurs recalculés sur la base restaurée, ainsi que le résultat de `integrity_check` et de `foreign_key_check`.
3. WHEN les compteurs sont identiques et l'intégrité est correcte, THE bouton Confirmer SHALL être disponible.
4. WHEN les compteurs diffèrent mais l'intégrité est correcte, THE bouton Confirmer SHALL être disponible après une case de reconnaissance de l'écart.
5. WHEN l'intégrité n'est pas correcte, THE bouton Confirmer SHALL être désactivé. Seule l'annulation est possible.
6. WHEN l'utilisateur confirme, THE système SHALL recalculer les compteurs sur la base, supprimer les `bak_*`, puis supprimer le marqueur. La suppression est irréversible et demande une confirmation explicite.
7. WHEN l'utilisateur annule, THE système SHALL remettre les `bak_*` en production (Requirement 10), après un avertissement. Comme l'application est bloquée pendant cette période, aucune donnée modifiée ne peut être perdue.

### Requirement 10 — Marqueur, retour arrière et reprise après coupure

**User story:** En tant que kinésithérapeute, je veux que l'application retrouve un état cohérent après une coupure, y compris une coupure d'alimentation.

1. THE système SHALL tenir un marqueur `restauration_en_cours.json` dont l'état est `preparation`, `bascule`, `reussie` ou `annulation`. Chaque écriture du marqueur et du résultat SHALL être atomique (fichier temporaire, synchronisation, renommage).
2. AU lancement, si le marqueur existe :
   - `preparation` : suppression des `in_*`, résultat `échec` ;
   - `bascule` : retour arrière (point 3), résultat `échec` ;
   - `reussie` : écran de confirmation (Requirement 9) ;
   - `annulation` : reprise de l'annulation, résultat `annulée`.
3. Retour arrière : pour chaque élément qui existait avant la bascule, si `bak_*` existe, la version présente en production est supprimée et `bak_*` est renommé vers le nom de production. Si `bak_*` n'existe pas, l'élément est encore en production et n'est pas touché. Pour un élément qui n'existait pas avant, la version présente en production est supprimée.
4. Chaque action SHALL être idempotente : une coupure pendant une action est reprise au lancement suivant.
5. Le résultat (`réussie`, `échec`, `annulée`) SHALL être écrit avant la fermeture de l'application, affiché au lancement suivant, et supprimé à l'acquittement.
6. Au lancement, THE système SHALL supprimer les fichiers temporaires `.tmp` restants, et les `in_*` sans marqueur.

### Requirement 11 — Notifications de progression

**User story:** En tant que kinésithérapeute, je veux suivre l'avancement d'une sauvegarde depuis la barre de notifications.

1. WHEN une opération démarre sur Android ou Windows, THE système SHALL afficher une notification de progression, mise à jour au fil de l'opération, puis la remplacer par le résultat.
2. Le contenu des notifications SHALL être générique (type d'opération, pourcentage, étape). Aucune donnée patient, aucun nom de fichier personnel ne SHALL y apparaître.
3. Sur Android, THE système SHALL utiliser un canal dédié, demander la permission de notification à l'exécution, et continuer l'opération si la permission est refusée (la progression reste visible dans l'application).
4. Sur Android, pendant une opération en arrière-plan, THE système SHALL maintenir le processus actif par un service de premier plan de type `dataSync`, déclaré avec la permission correspondante.
5. Sur Windows, THE notification SHALL être un toast avec barre de progression, émis par une application identifiée.
6. Sur iOS, THE progression SHALL être affichée dans l'application uniquement.

### Requirement 12 — Saisie et scan du pass

**User story:** En tant que kinésithérapeute, je veux pouvoir saisir mon pass ou le scanner depuis la fiche imprimée.

1. THE saisie au clavier SHALL être disponible sur toutes les plateformes.
2. THE scan du QR code SHALL être disponible sur Android et iOS. Sur Windows, la saisie au clavier est la seule méthode.
3. Le QR code SHALL encoder la même chaîne que celle affichée en texte.

### Requirement 13 — Verrouillage pendant une opération

**User story:** En tant que kinésithérapeute, je veux que le verrouillage automatique n'interrompe pas une opération, et que je retrouve son état au déverrouillage.

1. Le verrouillage automatique (inactivité, arrière-plan) SHALL ne pas annuler ni redémarrer une opération en cours.
2. Une opération SHALL s'exécuter indépendamment de l'écran qui l'a lancée et publier son état : étape, progression, résultat ou erreur. Au déverrouillage, l'état courant SHALL être affiché.
3. Un résultat obtenu pendant le verrouillage SHALL être conservé jusqu'à ce que l'utilisateur le consulte.
4. Les étapes de saisie et de confirmation (avertissements, saisie du pass, confirmation finale) restent ouvertes lors d'un verrouillage, avec leur contenu.
5. Le passage en fermeture de l'application (`detached`) reste un verrouillage immédiat.

### Requirement 14 — Plateformes

**User story:** En tant que kinésithérapeute, je veux utiliser cette fonction sur Android, iOS et Windows, avec le même niveau de protection.

1. THE fonction SHALL être disponible sur Android, iOS et Windows.
2. Le chiffrement, la revalidation du PIN et les confirmations SHALL être identiques sur les trois plateformes.
3. Après une restauration, THE application SHALL se fermer. Sur Android, la fermeture se fait par `SystemNavigator.pop()`. Sur iOS, l'utilisateur relance l'application. Sur Windows, l'utilisateur la relance manuellement.
4. Au lancement, THE système SHALL afficher l'écran de verrouillage avant toute donnée.

### Requirement 15 — Schéma, chemins et migration

**User story:** En tant que kinésithérapeute, je veux que mes données existantes soient migrées sans perte lors de la mise à jour.

1. THE schéma SHALL inclure une table `pass_sauvegarde` avec une seule ligne active, et une table `instance` avec un seul `instance_id`.
2. THE chemins des médias en base (avatar, signature, fonds de body chart) SHALL être stockés relatifs à leur dossier racine, avec `/` comme séparateur, quelle que soit la plateforme.
3. La migration des installations existantes SHALL être exécutée au premier lancement, de façon idempotente. Elle convertit les chemins absolus en chemins relatifs, sans déplacer aucun fichier.
4. La migration ne crée aucun pass. Le pass est généré au premier besoin (Requirement 1.1).

### Requirement 16 — Compatibilité avec l'évolution des clés et des formats

**User story:** En tant que kinésithérapeute, je veux qu'une sauvegarde créée aujourd'hui reste restaurable après les mises à jour de sécurité de l'application, et qu'une mise à jour ne puisse pas rendre mes données illisibles sans possibilité de retour.

1. THE fichier `.ksbak` SHALL ne dépendre d'aucune clé de l'appareil : la base et les médias y sont stockés déchiffrés, et protégés uniquement par le pass. Aucune évolution du stockage ou de la dérivation des clés de l'appareil ne SHALL modifier le format du fichier.
2. THE export, la restauration, la base de production et `MediaService` SHALL obtenir les clés de l'appareil par un point d'accès unique, `GestionnaireCles` (`clePourBase()`, `clePourMedias()`). Aucun autre code ne lit la clé directement dans le secure storage.
3. THE restauration SHALL accepter tout fichier dont le `formatVersion` est connu de l'application et dont la version de schéma est inférieure ou égale à la version courante (Requirement 8.5). Un `formatVersion` abandonné SHALL rester lisible tant qu'une version publiée l'a produit, ou être refusé avec un message explicite si ce n'est plus le cas.
4. WHILE un marqueur de restauration ou un dossier `bak_*` existe, AUCUNE migration de clé ni de format de média ne SHALL s'exécuter. Le marqueur est traité en premier au lancement, avant toute migration (design §14.3).
5. THE migration des clés ou du format des médias SHALL être non destructive, reprenable et idempotente : l'ancienne version d'un fichier n'est supprimée qu'après relecture réussie de la nouvelle. Les fichiers `.enc` SHALL porter un octet de version du format. Pendant la migration, le déchiffrement SHALL essayer la clé courante, puis l'ancienne.
6. BEFORE une migration qui modifie le stockage des clés, THE système SHALL proposer de créer une sauvegarde `.ksbak` (si le pass est vérifié) et avertir qu'un échec de migration peut rendre la base illisible. L'utilisateur peut passer outre après confirmation explicite. La migration ne démarre pas tant que l'ancienne clé n'a pas été relue et validée par l'ouverture de la base.
7. IF le fichier de base existe mais que sa clé est absente ou ne l'ouvre pas, THE système SHALL ne PAS générer de nouvelle clé. Il SHALL afficher un écran « Données illisibles » qui propose la restauration d'une sauvegarde (Requirement 8.14), sans rien supprimer.
8. THE dépôt SHALL conserver des fichiers `.ksbak` de référence (un par `formatVersion` publié et par version de schéma de clés) avec leur pass de test, et un test automatisé SHALL les restaurer à chaque évolution du format, des migrations de base ou des clés.

## Dépendances

- **Spec `synchronisation`** : cette spec doit être amendée. Elle doit imposer la régénération du pass à la révocation d'un appairage (Requirement 1.5 de cette spec), la gestion de l'`instance_id`, le refus de fusion entre instances différentes, et la réinitialisation choisie par l'utilisateur. La réinitialisation réutilise le mécanisme de bascule, avec blocage et confirmation. L'`instance_id` de l'appareil réinitialisé est remplacé par celui de la source.
- **Dépendances de paquets** : `qr_flutter`, `mobile_scanner`, `device_info_plus`, `package_info_plus`, `flutter_local_notifications`. Le dernier exige Flutter 3.44 minimum, à vérifier. Ces paquets restent à confirmer.
- **Steering** : `security.md` (PIN, verrouillage, chiffrement), `sync-ready.md` (uuid, dates, FK par uuid).
- **Spec `securite-cles`** (`.kiro/specs/securite-cles/tasks.md`, issue de la revue critique de décembre 2026) : l'enveloppement de la clé maître par le PIN dépend de cette spec et du Requirement 16. Le passage à la nouvelle version des clés se fait **par restauration d'un `.ksbak` sur installation propre**, sans migration sur place : la restauration régénère les clés et rechiffre la base et les médias. La séparation des clés base et médias est abandonnée. Le PIN, la biométrie, le thème et la confirmation du pass ne sont pas dans la sauvegarde et sont à refaire après la restauration (Requirement 4.4 : le PIN de l'appareil est conservé tel quel quand la restauration se fait sur une installation en cours). La spec `securite` (`.kiro/specs/securite/tasks.md`) garde l'audit et les correctifs déjà livrés.
