# Synchronisation — Requirements

## Introduction

Cette fonctionnalité permet de synchroniser les données d'une **instance** KapSuivi (base SQLite chiffrée + clé + dossier média) entre deux appareils sur un **même réseau local**, sans backend ni cloud, dans le respect de l'esprit HDS (données de santé chiffrées, aucune fuite en clair).

La synchronisation suit une topologie **hub-and-spoke** : un appareil joue le rôle de **hub** (fait autorité pour le transport et l'arbitrage de session), les autres sont des **spokes**. Un spoke est appairé à **un seul** hub ; un hub peut servir **plusieurs** spokes. Dans le cas de deux appareils seulement, l'un est hub et l'autre spoke (P2P de fait).

La résolution de conflits repose sur un **CRDT léger de type LWW-Register par champ**, avec une **horloge logique hybride (HLC)** et des **tombstones** pour les suppressions, garantissant la **convergence** des répliques quel que soit l'ordre d'application des changements.

### Portée (scope)

- **Dans le scope** : synchronisation d'une instance unique (une base, une clé, un dossier média) entre un hub et un ou plusieurs spokes ; appairage sécurisé ; transport chiffré et authentifié ; synchronisation de **toutes les données** de l'instance — données patient, **librairie Base Bilan** (modèles, scores, fonds de body chart) et **paramètres** — structurées **et** fichiers médias ; déclenchement **manuel** ou **périodique côté spoke** tant que l'application est ouverte, avec retour d'état (périmètre détaillé : Requirement 5.8 et Requirement 10).
- **Hors scope (autres specs)** : le mode multi-utilisateur (plusieurs instances isolées, hub Windows gérant N instances en parallèle) ; toute synchronisation lancée **application en arrière-plan ou fermée** (planification système, tâche de fond) ; la sauvegarde/restauration (`.ksbak`).
- **Dans le scope (disponibilité du hub)** : le **hub** doit pouvoir rester à l'écoute alors que l'interface est verrouillée ou masquée (Requirements 11 à 14).

### Glossaire

- **Instance** : un jeu de données isolé = une base SQLite chiffrée + sa clé + son dossier média `.enc` + son dossier de fonds de body chart (non chiffrés).
- **Hub** : appareil qui héberge la session de synchronisation et arbitre le transport. Priorité au poste Windows s'il existe.
- **Spoke** : appareil appairé à un hub, qui s'y synchronise.
- **HLC (Hybrid Logical Clock)** : horloge logique combinant temps physique et compteur logique, robuste à la dérive des horloges des appareils.
- **Tombstone** : marqueur de suppression conservé pour propager une suppression sans la « ressusciter » lors d'une sync ultérieure.
- **LWW-Register par champ** : chaque champ d'un enregistrement porte sa propre estampille HLC ; au conflit, la valeur à l'estampille la plus récente l'emporte, champ par champ.
- **Verrouillage à chaud** : l'écran de verrouillage est affiché par-dessus l'application (verrouillage différé, timeout d'inactivité). `AuthService.lockSession()` ne fait passer que l'état d'authentification à « non authentifié » : la clé maître reste en mémoire et la base reste ouverte.
- **Démarrage à froid** : lancement du processus (ou relance après qu'il a été arrêté). La clé maître n'existe pas encore : elle n'apparaît qu'après la saisie du PIN (`securite-cles`).
- **Emplacement de clé (key slot)** : copie de la clé maître enveloppée par un secret donné. Aujourd'hui un seul emplacement existe (enveloppe PIN). Le Requirement 12 en ajoute un par spoke.
- **Hub résident** : hub qui reste actif en arrière-plan (zone de notification sous Windows, service de premier plan sous Android), sans fenêtre visible.

---

## Requirements

### Requirement 1 — Appairage sécurisé d'un spoke avec un hub

**User story:** En tant que kinésithérapeute, je veux appairer une tablette (spoke) avec un hub de façon sécurisée, afin d'établir une relation de confiance persistante sans ressaisir de secret à chaque synchronisation.

#### Acceptance Criteria

1. WHEN l'utilisateur lance l'appairage sur le hub THEN le système SHALL générer un **code éphémère à 6 chiffres**, l'afficher, et ouvrir une fenêtre d'appairage.
2. WHEN la fenêtre d'appairage est ouverte THEN le code SHALL expirer automatiquement après un délai court (cible : 2 minutes) et devenir invalide.
3. WHEN un appairage réussit avec un code THEN ce code SHALL être invalidé immédiatement (usage unique).
4. WHEN un spoke soumet un code incorrect THEN le système SHALL incrémenter un compteur d'échecs ET, au-delà d'un seuil (cible : 5 tentatives), fermer la fenêtre d'appairage.
5. WHEN l'utilisateur saisit le code valide sur le spoke THEN le hub et le spoke SHALL échanger des certificats et établir une **clé/identité de confiance persistante** propre à cette paire hub↔spoke.
6. WHEN l'échange de certificats a lieu THEN le code à 6 chiffres SHALL servir à **authentifier les certificats échangés** (confirmation d'empreinte), de sorte qu'un intercepteur réseau ne puisse pas s'insérer (anti-MITM).
7. WHEN l'appairage est terminé avec succès THEN les identités de confiance (certificats/clés) SHALL être stockées dans le secure storage de chaque appareil et réutilisées pour les synchronisations suivantes sans redemander le code.
8. WHEN un spoke est déjà appairé à un hub AND tente de s'appairer à un autre hub THEN le système SHALL refuser OU exiger une confirmation explicite de rupture de l'appairage existant (un spoke = un seul hub).
9. WHEN l'utilisateur consulte les appareils appairés THEN le système SHALL permettre de **révoquer** un appairage (supprimer l'identité de confiance).
10. WHEN un appairage est révoqué THEN le système SHALL régénérer le pass de sauvegarde (spec `sauvegarde-restauration`, Requirement 1.5), afin qu'un appareil retiré ne puisse pas déchiffrer les sauvegardes créées ensuite.

### Requirement 2 — Transport chiffré et authentifié

**User story:** En tant que responsable des données de santé, je veux que tout échange de synchronisation soit chiffré et authentifié mutuellement, afin qu'aucune donnée ne circule en clair et qu'aucun appareil non autorisé ne puisse se synchroniser.

#### Acceptance Criteria

1. WHEN une session de synchronisation s'établit entre un hub et un spoke appairés THEN la liaison SHALL utiliser **TLS mutuel (mTLS)** : les deux parties présentent et vérifient un certificat (certificats échangés/épinglés lors de l'appairage).
2. IF un appareil présente un certificat non reconnu (non appairé) THEN le système SHALL refuser la connexion.
3. WHILE des données transitent THEN elles SHALL rester chiffrées de bout en bout sur la liaison (aucune donnée de santé en clair sur le réseau).
4. WHEN une session de synchronisation se termine ou échoue THEN aucune donnée de santé en clair ne SHALL subsister sur disque en dehors des bases/médias chiffrés légitimes (fichiers temporaires nettoyés).
5. The hub (serveur) SHALL **exiger** le certificat du spoke (authentification cliente obligatoire) et rejeter toute connexion sans certificat valide épinglé.

### Requirement 3 — Découverte des appareils sur le réseau local

**User story:** En tant qu'utilisateur, je veux voir les appareils appairés disponibles sur mon réseau local, afin de lancer une synchronisation sans configuration manuelle d'adresse.

#### Acceptance Criteria

1. WHEN un appareil est configuré en **hub** THEN il SHALL publier un service de synchronisation sur le réseau local via **mDNS/DNS-SD** (type de service dédié, ex. `_kapsuivi-sync._tcp`), annonçant son port et des métadonnées (identifiant d'instance, version de protocole).
2. WHEN l'utilisateur ouvre l'écran de synchronisation sur un **spoke** THEN le système SHALL découvrir automatiquement, via mDNS/DNS-SD, les hubs appairés joignables sur le réseau local.
3. WHEN un appareil appairé est découvert THEN le système SHALL l'afficher comme disponible pour la synchronisation.
4. IF aucun appareil appairé n'est joignable THEN le système SHALL l'indiquer clairement (aucun appareil disponible).
5. IF la découverte mDNS est indisponible (multicast bloqué, isolation réseau, pare-feu) THEN le système SHALL le signaler sans bloquer l'application ET proposer un **repli par saisie manuelle d'adresse** (IP/nom d'hôte) pour joindre un appareil appairé.
6. WHEN un appareil est joint par saisie manuelle THEN l'authentification mutuelle (Requirement 2) SHALL rester obligatoire (le repli manuel ne contourne jamais la vérification d'identité).

### Requirement 4 — Déclenchement (manuel et périodique) et retour d'état

**User story:** En tant qu'utilisateur, je veux déclencher une synchronisation à la main, ou la laisser se relancer régulièrement tant que mon application est ouverte, et voir son état, afin que mes appareils restent à jour sans que j'y pense.

#### Acceptance Criteria

1. WHEN l'utilisateur est dans l'application THEN un **bouton de synchronisation** SHALL être présent en bas du navigation rail, **aussi bien sur le hub que sur le spoke**.
2. WHEN l'utilisateur active le bouton **depuis un spoke** THEN le système SHALL ouvrir la connexion vers son hub ET démarrer la synchronisation (toujours possible si le hub écoute).
3. WHEN l'utilisateur active le bouton **depuis le hub** THEN le système SHALL démarrer la synchronisation avec les spokes **actuellement joignables** (application active et à l'écoute) ; les spokes non joignables sont ignorés.
4. IF l'utilisateur active le bouton depuis le hub AND aucun spoke n'est joignable THEN le système SHALL l'indiquer clairement (aucun appareil disponible) sans erreur.
5. WHILE une synchronisation est en cours THEN le bouton SHALL afficher l'état **« en cours »**.
6. WHEN une synchronisation se termine avec succès THEN le système SHALL afficher l'état **« réussie »** ET enregistrer/afficher l'horodatage de la **dernière synchronisation réussie**.
7. WHEN une synchronisation échoue THEN le système SHALL afficher l'état **« échec »** avec une indication exploitable, sans altérer les données locales de façon incohérente.
8. WHEN aucune synchronisation n'a encore eu lieu THEN le système SHALL l'indiquer (jamais synchronisé).
9. The synchronisation SHALL pouvoir être déclenchée **manuellement** (bouton) ET **périodiquement** par le **spoke** (critères 10 à 16). Aucune synchronisation ne SHALL être lancée **application en arrière-plan ou fermée** : pas de planification système ni de tâche de fond.
10. WHEN le **spoke** est **ouvert** (processus vivant, base ouverte, application au **premier plan**, interface éventuellement verrouillée) AND appairé à un hub AND la synchronisation périodique est activée THEN il SHALL lancer une synchronisation à **intervalle régulier**, sans action de l'utilisateur.
11. The synchronisation périodique SHALL être un **réglage de l'appareil** (non synchronisé, Requirement 10 critère 3) : activation et intervalle choisis par l'utilisateur, valeurs par défaut à fixer en design.
12. WHEN une synchronisation périodique est due AND une synchronisation est déjà en cours (manuelle ou périodique) THEN elle SHALL être ignorée, jamais empilée.
13. WHEN le hub est injoignable (éteint, application fermée, autre réseau) THEN la tentative périodique SHALL échouer **silencieusement** : pas d'alerte à chaque échec, pas de blocage de l'interface, intervalle entre tentatives qui s'allonge après des échecs répétés (repli progressif). L'état « hub injoignable » SHALL rester consultable (Requirement 3, critère 4).
14. WHEN l'application passe en arrière-plan ou se ferme THEN les tentatives périodiques SHALL s'arrêter ; elles reprennent au retour au premier plan, avec une première tentative sans attendre l'intervalle complet.
15. WHEN une synchronisation périodique modifie des données THEN les écrans ouverts SHALL se mettre à jour (flux réactifs). La conception SHALL préciser le comportement d'un écran en cours d'édition (brouillon non enregistré d'un modèle, d'un score ou d'une fiche) si le même enregistrement est modifié par la fusion.
16. The état de la synchronisation (Requirement 4, critères 5 à 8) SHALL s'appliquer à l'identique aux synchronisations périodiques ; seul un **échec persistant** (plusieurs tentatives, hub joignable mais refus ou erreur de fusion) SHALL être signalé à l'utilisateur, une seule fois jusqu'au prochain succès.
17. WHEN plusieurs spokes se synchronisent en même temps THEN le hub SHALL les traiter sans corruption (en parallèle ou en file), conformément au Requirement 7. Le hub SHALL NOT lancer lui-même de synchronisation périodique : l'initiative revient toujours au spoke.

> **Note technique (contrainte physique)** : quel que soit l'initiateur (hub ou spoke), c'est **toujours le spoke qui ouvre la connexion TCP** vers le hub (serveur). Le hub ne peut donc synchroniser qu'avec les spokes dont l'application est active au moment du déclenchement — une tablette en arrière-plan n'écoute pas. Pour qu'un spoke puisse joindre le hub, **le processus du hub doit être vivant**, avec la clé et la base ouvertes (Requirement 11) : sous Windows c'est atteignable (Requirement 13), sous Android seulement « au mieux » (Requirement 14). Aucun mécanisme de réveil à distance n'est prévu (cloud exclu). La synchronisation périodique d'un spoke repose sur ce même principe : elle réussit seulement si le hub est vivant.

### Requirement 5 — Synchronisation des données structurées (CRDT par champ)

**User story:** En tant que kinésithérapeute travaillant sur plusieurs appareils, je veux que les modifications faites sur chaque appareil fusionnent sans perte lorsque je synchronise, afin de ne jamais perdre une saisie.

#### Acceptance Criteria

1. WHEN un enregistrement est modifié THEN chaque **champ** modifié SHALL recevoir une estampille **HLC** et un identifiant d'appareil d'origine.
2. WHEN deux appareils ont modifié des **champs différents** du même enregistrement THEN la synchronisation SHALL **conserver les deux modifications** (fusion champ par champ).
3. WHEN deux appareils ont modifié le **même champ** du même enregistrement THEN la valeur portant l'estampille **HLC la plus récente** SHALL l'emporter, l'autre étant écrasée de façon déterministe.
4. WHEN les mêmes changements sont appliqués dans des ordres différents sur deux répliques THEN les deux répliques SHALL **converger vers le même état** (commutativité, idempotence).
5. WHEN un enregistrement est créé sur un appareil THEN il SHALL être identifié par son **uuid** (jamais par la clé auto-incrémentée locale) pour éviter les collisions d'identité entre appareils.
6. WHEN un enregistrement est supprimé THEN la suppression SHALL être représentée par un **tombstone** horodaté (HLC), propagé à la synchronisation, de sorte qu'un enregistrement supprimé ne réapparaisse pas.
7. WHEN un tombstone et une modification concurrente du même enregistrement existent THEN la résolution SHALL être déterministe et identique sur toutes les répliques.
8. The synchronisation SHALL couvrir **toutes les données de l'instance**, sans exception de périmètre métier :
   - **Données patient** : patients, traitements, tags de traitement et leurs liaisons ; bilans réalisés, définitions de champs (`traitement_champs_bilan`), valeurs de bilan, sessions de suivi et valeurs hors bilan ; tags de bilan et leurs liaisons ; et toute table future (notes de suivi, exercices, prescriptions…).
   - **Librairie Base Bilan** : modèles de bilan (`templates`), scores (`scores`), fonds de body chart (`fonds_body_chart`, y compris l'état de masquage).
   - **Paramètres** : informations praticien (singleton, signature incluse) et librairies de tags (traitement et bilan) — cf. Requirement 10.
9. WHEN une entité est stockée sous forme de **document JSON** (structure d'un modèle, définition d'un score, agencement figé d'un bilan, valeur composite) THEN ce document SHALL être traité comme **un seul champ** pour la résolution LWW (le document le plus récent l'emporte en entier ; pas de fusion interne au JSON en v1).
10. WHEN des invariants d'intégrité applicatifs existent (refus de suppression d'un score référencé par un modèle, comptage de références des fonds, absence de lignée orpheline — design Bilan §3.1, §9.3) THEN la synchronisation SHALL les **préserver après fusion** (ex. un score supprimé sur un appareil mais référencé par un modèle modifié sur l'autre ne doit pas laisser de référence pendante : la résolution SHALL être déterministe et documentée en design).

### Requirement 6 — Synchronisation des fichiers médias

**User story:** En tant que kinésithérapeute, je veux que tous les fichiers (avatars, photos/vidéos de bilans, signature, fonds de body chart) se synchronisent aussi, afin que mes données et ma Base Bilan soient identiques sur tous mes appareils.

#### Acceptance Criteria

1. WHEN un enregistrement référence un fichier absent localement THEN la synchronisation SHALL transférer ce fichier depuis l'appareil qui le possède. Sont concernés : les médias **chiffrés** (`.enc` : avatars, photos/vidéos de bilans, signature praticien) ET les fonds de body chart **importés** (fichiers **non chiffrés** de `body_charts/`). Les fonds **prédéfinis** (assets packagés) ne sont pas transférés : seule leur ligne en base est synchronisée.
2. WHEN un fichier est transféré THEN il SHALL être **chiffré pendant le transport** (mTLS) ET conserver au repos son **régime d'origine** : un média `.enc` reste chiffré (jamais écrit en clair sur disque) ; un fond de body chart reste non chiffré (schéma générique sans donnée patient — design Bilan §9.5).
3. WHEN le même média logique diffère entre deux appareils THEN la résolution SHALL se faire **par fichier** (LWW par fichier via son estampille), le fichier entier gagnant ou perdant (pas de fusion partielle de binaire).
4. WHEN un enregistrement portant un média est supprimé (tombstone) THEN le fichier média associé SHALL être supprimé de façon cohérente après propagation.
5. IF le transfert d'un média échoue THEN la synchronisation des données structurées SHALL rester cohérente ET le média manquant SHALL pouvoir être retransféré à une synchronisation ultérieure.

### Requirement 7 — Fiabilité, atomicité et reprise

**User story:** En tant qu'utilisateur, je veux qu'une synchronisation interrompue ne corrompe jamais mes données, afin de pouvoir relancer sans risque.

#### Acceptance Criteria

1. WHEN une synchronisation est interrompue (réseau coupé, app fermée, erreur) THEN les données locales SHALL rester dans un état **cohérent** (pas de corruption, pas d'enregistrement à moitié écrit).
2. WHEN une synchronisation est relancée après interruption THEN le système SHALL reprendre correctement et **converger** sans dupliquer ni perdre de données.
3. WHEN des changements sont appliqués localement THEN ils SHALL l'être de façon **transactionnelle** (tout ou rien par lot cohérent).
4. WHEN la même synchronisation est rejouée (changements déjà appliqués) THEN l'opération SHALL être **idempotente** (aucun effet en double).
5. WHEN une incompatibilité de version de protocole/schéma est détectée entre deux appareils THEN le système SHALL refuser la synchronisation avec un message clair plutôt que de risquer une corruption.

### Requirement 8 — Rôles hub / spoke

**User story:** En tant qu'utilisateur configurant mon cabinet, je veux désigner le rôle de chaque appareil, afin d'avoir une topologie stable et prévisible.

#### Acceptance Criteria

1. WHEN l'instance est configurée THEN le système SHALL permettre de désigner l'appareil comme **hub** ou **spoke**.
2. IF un poste Windows est présent dans l'installation THEN il SHALL être proposé en priorité comme hub.
3. WHEN deux appareils seulement sont appairés THEN l'un SHALL être hub et l'autre spoke (synchronisation directe entre les deux).
4. WHEN un spoke se synchronise THEN il SHALL le faire **uniquement avec son hub** (jamais directement avec un autre spoke).
5. WHEN plusieurs spokes sont appairés au même hub THEN chacun SHALL se synchroniser indépendamment avec le hub, qui fait autorité pour l'arbitrage de session.
6. The **hub** SHALL tenir le rôle de **serveur réseau** (publication mDNS + écoute des connexions entrantes) ; le **spoke** SHALL tenir le rôle de **client** (ouverture des connexions sortantes). Ce partage des rôles réseau est **indépendant de l'initiateur** du déclenchement (hub ou spoke).
7. WHEN un appareil Android est désigné comme hub THEN le système SHALL l'accepter, mais avec les limites du Requirement 14 ; un poste Windows reste le hub recommandé (critère 2).

### Requirement 9 — Isolation et confidentialité des instances

**User story:** En tant que responsable des données de santé, je veux que la synchronisation reste cloisonnée à une instance, afin qu'aucune donnée d'une instance ne fuite vers une autre.

#### Acceptance Criteria

1. WHEN une synchronisation a lieu THEN elle SHALL concerner **une seule instance** (une base + sa clé + ses médias) et ne jamais mélanger les données de deux instances.
2. WHEN un appareil héberge plusieurs instances (cas hub Windows multi-utilisateur, hors scope implémentation ici) THEN la conception SHALL rester compatible avec une synchronisation **par instance indépendante** (pas d'hypothèse d'une base unique globale).
3. WHEN des identités de confiance sont stockées THEN elles SHALL être associées à l'instance concernée, sans permettre à un spoke d'une instance d'accéder aux données d'une autre.

### Requirement 10 — Synchronisation des paramètres

**User story:** En tant que kinésithérapeute, je veux que mes paramètres soient identiques sur tous mes appareils, afin de ne pas les ressaisir et d'obtenir des documents cohérents quel que soit l'appareil.

#### Acceptance Criteria

1. The synchronisation SHALL couvrir les **paramètres de l'instance** : informations praticien (tous les champs, y compris la **signature** — média chiffré, Requirement 6) et les librairies de **tags de traitement** et de **tags de bilan** (nom, couleur).
2. WHEN les informations praticien sont modifiées sur deux appareils THEN la fusion SHALL se faire **champ par champ** (Requirement 5), le praticien étant une entité **unique par instance** (singleton) identifiée par un `uuid` stable partagé.
3. The synchronisation SHALL **exclure** les réglages **propres à l'appareil**, qui ne doivent jamais quitter celui-ci : PIN (hash + sel), biométrie, compteur/blocage de tentatives, clé de la base, identités de confiance d'appairage, rôle hub/spoke, réglages de synchronisation périodique (Requirement 4, critère 11), préférences d'affichage locales (thème).
4. WHEN un nouveau paramètre est ajouté à l'application THEN sa conception SHALL préciser s'il est **d'instance** (synchronisé) ou **d'appareil** (local) ; par défaut, un paramètre métier est d'instance.

### Requirement 11 — Hub disponible interface verrouillée

**User story:** En tant que kinésithérapeute, je veux que mon hub reste joignable par mes tablettes même lorsque son écran est verrouillé, afin de synchroniser sans devoir déverrouiller le poste du hub.

#### Acceptance Criteria

1. WHEN un **verrouillage à chaud** survient (verrouillage différé, timeout d'inactivité) AND la clé maître et la base sont ouvertes THEN le service de synchronisation du hub SHALL continuer à publier le service mDNS et à accepter les connexions, sans interruption.
2. The service de synchronisation du hub SHALL dépendre de l'**état de la clé et de la base** (`EncryptionService.deverrouille`, base ouverte), et **non** de l'état d'authentification de l'interface (`AuthState`).
3. WHEN une session de synchronisation est en cours AND un verrouillage à chaud survient THEN la session SHALL se poursuivre sans être interrompue.
4. WHILE l'interface est verrouillée THEN la synchronisation SHALL n'afficher **aucune donnée de santé** (notifications et états limités à l'état et à l'horodatage, cf. `security.md`).
5. WHEN le processus s'arrête (fermeture réelle, arrêt par le système) THEN la clé SHALL disparaître de la mémoire et le service SHALL s'arrêter ; il ne SHALL reprendre qu'après un nouveau déverrouillage (démarrage à froid).
6. WHILE la base n'est pas ouverte (démarrage à froid avant déverrouillage) THEN le hub SHALL refuser toute connexion de synchronisation, sauf le point d'entrée de déverrouillage du Requirement 12 s'il est activé.
7. WHEN une restauration ou une réinitialisation est en attente de confirmation THEN le hub SHALL refuser toute connexion de synchronisation (Requirement « Identité d'instance et réinitialisation », critère 6).

### Requirement 12 — Déverrouillage du hub par un spoke appairé (variante à valider)

**User story:** En tant que kinésithérapeute, je veux que mon hub puisse redémarrer (coupure de courant, mise à jour) et reprendre la synchronisation sans saisir son PIN, lorsqu'une de mes tablettes appairées le déverrouille, afin de ne pas dépendre d'une présence devant le hub.

> **Statut : variante à étudier.** Elle assouplit un principe de `securite-cles` (PIN obligatoire au démarrage à froid). Elle ne SHALL être retenue qu'après un prototype et une relecture de sécurité. Sans elle, un hub redémarré attend la saisie manuelle du PIN (Requirement 11, critère 6).
>
> **Écartée** : ranger la clé maître dans le secure storage enveloppée par la clé mTLS **du même appareil**. Cette clé privée doit être lisible en octets (`SecurityContext.usePrivateKeyBytes`), donc rangée au même endroit que l'enveloppe : l'enveloppage n'apporte aucune barrière et revient à stocker la clé maître sans PIN.

#### Acceptance Criteria

1. The fonction SHALL être **désactivée par défaut** et activée explicitement par l'utilisateur sur le hub, avec un avertissement sur ses conséquences.
2. WHEN un spoke est appairé AND la fonction est activée AND le hub est déverrouillé THEN le hub SHALL générer un secret aléatoire `S` de 256 bits propre à ce spoke, le transmettre au spoke par le canal mTLS authentifié, et conserver la clé maître enveloppée par `S` dans un **emplacement de clé** dédié (format `EnveloppeCle` versionné), sans modifier l'emplacement PIN.
3. The spoke SHALL conserver `S` **dans sa base chiffrée** (protégée par son propre PIN), et **non** dans le seul secure storage, afin qu'un spoke volé ne suffise pas à ouvrir le hub.
4. WHEN le hub démarre à froid THEN il SHALL écouter avec ses certificats et la liste de ses spokes appairés, stockés dans le secure storage (hors base), et n'exposer que le point d'entrée de déverrouillage. Toute autre requête SHALL être refusée tant que la base est fermée.
5. WHEN un spoke appairé authentifié en mTLS présente un `S` valide THEN le hub SHALL ouvrir l'emplacement correspondant, ouvrir la base et passer en service normal (Requirement 11).
6. IF `S` est invalide THEN le hub SHALL refuser sans révéler quel emplacement existe, compter l'échec dans un compteur persistant et bloquer temporairement le point d'entrée au-delà d'un seuil.
7. WHEN un appairage est révoqué (Requirement 1, critère 9) THEN l'emplacement de ce spoke SHALL être détruit.
8. The emplacement PIN SHALL rester valide et utilisable en toutes circonstances (le PIN du hub ouvre toujours la base).
9. The ajout d'un emplacement SHALL être une évolution **additive et rétrocompatible** du format de l'enveloppe, sans rituel de réinstallation (`evolution-donnees.md`).
10. The risque résiduel (hub et spoke volés ensemble, spoke déjà déverrouillé) SHALL être documenté dans `security.md` à l'adoption de la fonction.
11. WHEN un spoke ouvert tente une synchronisation (manuelle ou périodique, Requirement 4) AND le hub répond qu'il est **verrouillé** (base fermée) THEN le spoke SHALL présenter `S` pour le déverrouiller, puis poursuivre la synchronisation. Le déverrouillage SHALL ainsi se faire sans action de l'utilisateur dès qu'un spoke est ouvert à portée.

### Requirement 13 — Hub résident sous Windows

**User story:** En tant que kinésithérapeute, je veux que le poste Windows de mon cabinet serve de hub en arrière-plan, discrètement, afin que mes tablettes puissent se synchroniser sans que j'aie à laisser l'application ouverte à l'écran.

#### Acceptance Criteria

1. WHEN le mode hub résident est activé THEN l'application SHALL pouvoir démarrer à l'ouverture de session Windows **sans fenêtre visible** (paramètre de lancement), avec une **icône dans la zone de notification**.
2. WHEN l'utilisateur ferme la fenêtre en mode hub résident THEN l'application SHALL se **masquer** dans la zone de notification au lieu de quitter ; l'arrêt SHALL exiger « Quitter » dans le menu de l'icône. Le verrouillage immédiat sur `detached` SHALL être adapté en conséquence.
3. WHEN la fenêtre est masquée THEN l'interface SHALL être verrouillée (Requirement 11), la clé et la base restant ouvertes.
4. The service de synchronisation SHALL tourner **dans le même processus que l'interface** : ni service Windows, ni second exécutable, afin de partager la base, la clé et l'emplacement de stockage (voir « Compatibilité MSIX »).
5. WHEN le démarrage à l'ouverture de session est proposé THEN il SHALL être **activable et désactivable** dans les paramètres et SHALL respecter une désactivation faite par l'utilisateur dans Windows.
6. The icône SHALL indiquer l'état du hub (en attente du PIN, actif, erreur) par son aspect et son infobulle, sans donnée de santé.
7. The port d'écoute et les règles de pare-feu entrantes nécessaires (TCP du serveur, UDP 5353 pour mDNS) SHALL être documentés, et l'invite d'autorisation ne SHALL pas être le seul moyen de les obtenir (démarrage sans fenêtre). Le repli par adresse manuelle (Requirement 3, critère 5) SHALL rester disponible.
8. Limites assumées : le hub n'existe que pendant qu'une **session Windows est ouverte** ; il n'est pas joignable en veille ou hibernation ; le mode économie d'énergie de Windows peut ralentir ses minuteurs sans empêcher l'écoute.

#### Compatibilité MSIX

- Le MSIX en pleine confiance (`runFullTrust`) n'est pas isolé comme une application UWP : écoute réseau, icône de notification et processus non suspendu restent possibles.
- `msix` gère le démarrage à l'ouverture de session (`startup_task`, paramètre de lancement transmis à `main`). Le démarrage peut n'être actif qu'après un premier lancement par l'utilisateur ; **à vérifier**.
- Les écritures de l'application empaquetée sont **redirigées** vers le dossier du paquet : un processus extérieur (service Windows) ne voit pas la même base. D'où le critère 4.
- Le paquet signé à la main (`windows.yml`) et celui du Store (`windows-store.yml`) ont **deux identités distinctes** : leurs données et leurs appairages ne sont pas partagés ; le passage de l'un à l'autre passe par un `.ksbak`.
- Les règles de pare-feu peuvent être déclarées dans le manifeste du MSIX, mais l'outil `msix` ne les génère pas : **à vérifier** (y compris l'exigence de droits d'administrateur).

### Requirement 14 — Hub Android « au mieux »

**User story:** En tant qu'utilisateur sans poste Windows, je veux pouvoir désigner une tablette Android comme hub, en connaissant clairement ses limites, afin de synchroniser deux tablettes.

#### Acceptance Criteria

1. WHEN aucun poste Windows n'est présent THEN une tablette Android SHALL pouvoir être désignée hub (Requirement 8, critère 7), avec une mention indiquant que la disponibilité n'est pas garantie.
2. WHILE un hub Android écoute THEN l'écoute SHALL tourner dans un **service de premier plan** avec notification permanente visible, démarré par l'utilisateur depuis l'application. Le type de service SHALL permettre une écoute continue : le type `dataSync` utilisé pour la sauvegarde est limité à environ 6 heures par période de 24 heures depuis Android 15 et n'y convient pas. **À valider** (type `specialUse` et justification Google Play).
3. The application SHALL NOT supposer un **démarrage automatique** à l'allumage de l'appareil : après un redémarrage, le hub reste indisponible jusqu'à l'ouverture de l'application et la saisie du PIN. Le Requirement 12 n'y change rien tant que le processus n'est pas vivant.
4. IF le système arrête le service THEN l'application SHALL l'indiquer à la prochaine ouverture, et un spoke qui ne peut joindre le hub SHALL afficher un message exploitable (hub injoignable, causes probables : application fermée, Wi-Fi coupé, service arrêté).
5. The application SHALL NOT utiliser de **réveil à distance** par notification push (service en ligne exclu).
6. The application SHALL guider l'utilisateur pour exclure KapSuivi des optimisations de batterie et garder le Wi-Fi actif (verrou multicast pour mDNS). Les constructeurs qui arrêtent les services de premier plan restent une limite connue.
7. WHEN une tablette Android est **spoke** THEN la synchronisation SHALL s'exécuter sous un service de premier plan court (comme la sauvegarde), tant que l'utilisateur est présent.

---

## Prérequis techniques identifiés

- Les tables actuelles utilisent des **clés primaires auto-incrémentées** (`id`), incompatibles avec une identité stable multi-appareils. La synchronisation DOIT s'appuyer sur les colonnes **`uuid`** (convention sync-ready, `.kiro/steering/sync-ready.md`), présentes sur `patients`, `traitements`, `traitement_tags` et toutes les tables Bilan.
- **Dette à résorber avant la synchronisation** :
  - FK encore exprimées par `id` : `traitements.patientId` → `patientUuid` ; `traitement_tag_liens` (`traitementId`/`tagId`) → `traitementUuid`/`tagUuid`.
  - Table **`praticiens`** (singleton `id = 1`) **non sync-ready** : ni `uuid` ni `dateCreation`. Ajouter un `uuid` stable et `dateCreation` ; au premier appairage, le praticien du spoke et celui du hub représentent la **même** entité (adoption de l'`uuid` du hub, puis fusion champ par champ — R10.2).
- Le schéma devra être étendu pour porter les **métadonnées CRDT** : estampilles HLC par champ (ou journal d'opérations), identifiant d'appareil d'origine, et table de **tombstones**.

- **Ouverture de la base après la saisie du PIN** (implémentée, voir `.kiro/specs/securite-cles/tasks.md`) : la clé maître est enveloppée par le PIN et la base ne s'ouvre qu'après le déverrouillage, y compris au démarrage à froid. Un **hub** ne peut donc pas démarrer sans surveillance : il ne publie le service mDNS et n'accepte les connexions qu'une fois la base ouverte, et refuse toute connexion de synchronisation tant que la base est fermée (Requirement 11, critère 6). Le **verrouillage à chaud** ne ferme ni la clé ni la base : le hub reste donc joignable interface verrouillée. Seul le **démarrage à froid** exige le PIN, sauf variante du Requirement 12. À reprendre en design.

### Pistes techniques (à valider en design, pas des engagements)

- **Transport mTLS** : réalisable en **`dart:io` natif**, sans dépendance externe.
  - Hub (serveur) : `HttpServer.bindSecure(..., requestClientCertificate: true)` ou `SecureServerSocket`, avec `SecurityContext.setTrustedCertificates(...)` pour n'accepter que les spokes appairés.
  - Spoke (client) : `HttpClient` / `SecureSocket` avec `SecurityContext` (certificat client) + `badCertificateCallback` pour **épingler** le certificat du hub appairé.
- **Génération des certificats d'identité** (clé + X.509 auto-signé par appareil, à l'appairage) : pas d'API haut niveau dans `dart:io`. Candidats : **`pointycastle`** (déjà présent) ou `basic_utils`. **Point le moins trivial, à prototyper.**
- **Découverte réseau** : **mDNS/DNS-SD**. Candidat : package **`nsd`** (publication + découverte, couvre Windows + Android). `multicast_dns` seul ne publie pas. Prévoir le **repli par adresse manuelle** si le multicast est bloqué.
- **Anti-MITM à l'appairage** : logique applicative (confirmation d'empreinte de certificat dérivée du code à 6 chiffres), par-dessus le transport.
- **Risque principal** à lever par prototype : génération de certificats X.509 et comportement du **serveur mTLS sur les deux plateformes (Windows + Android)**.
- **Prototypes à ajouter pour le hub résident** (à faire avec le **MSIX produit par la CI**, pas seulement avec un build non empaqueté) :
  - Windows : démarrage masqué à l'ouverture de session (`startup_task`), icône de notification (candidats `tray_manager` et `window_manager`, compatibilité avec Flutter 3.47 et avec `ContournementAxTree` non vérifiée), écoute mTLS et publication mDNS (`nsd`) depuis le paquet, invite et règles de pare-feu, comportement en veille.
  - Android : écoute dans un service de premier plan de type adapté (`specialUse`), durée de vie réelle sous Android 14 et 15, comportement de mDNS en veille du Wi-Fi, constructeurs à batterie agressive.
  - Sécurité (Requirement 12) : format d'enveloppe à plusieurs emplacements, compteur d'échecs du point d'entrée de déverrouillage, relecture de sécurité avant adoption.
- **Découplage à prévoir dans le code** : `AuthService.lockSession()` ne touche ni la clé ni la base ; le service de synchronisation doit s'appuyer sur `EncryptionService.deverrouille` et `baseOuverteProvider` plutôt que sur `AuthState`.

### Requirement 6 — Identité d'instance et réinitialisation

**User story:** En tant que kinésithérapeute, je veux que deux appareils aux données différentes ne se fusionnent jamais sans mon choix, et qu'une restauration ne soit pas écrasée par une synchronisation.

#### Acceptance Criteria

1. Chaque instance SHALL avoir un `instance_id` stocké en base. Une restauration SHALL en attribuer un nouveau, jamais repris de la sauvegarde.
2. WHEN deux appareils se connectent avec des `instance_id` différents THEN le système SHALL refuser toute fusion automatique.
3. WHEN des `instance_id` diffèrent THEN le système SHALL présenter un écran de décision affichant les deux appareils côte à côte (nom de l'appareil, date de dernière modification, compteurs calculés en direct), et laisser l'utilisateur choisir l'appareil à réinitialiser, ou annuler. Aucun appareil n'a d'autorité par défaut.
4. WHEN l'utilisateur choisit l'appareil à réinitialiser THEN le système SHALL mettre de côté ses données, les remplacer par la copie reçue de l'autre appareil, puis demander confirmation selon le même mécanisme que la restauration (blocage, comptes, annulation).
5. Après réinitialisation, l'appareil réinitialisé SHALL adopter l'`instance_id` de l'appareil source, afin que les synchronisations suivantes soient incrémentales.
6. WHILE une restauration ou une réinitialisation est en attente de confirmation, THE appareil SHALL refuser toute connexion de synchronisation.
7. Les métadonnées de synchronisation (horodatages, tombstones, état des pairs) SHALL être vidées lors d'une restauration, et ne SHALL pas être exportées dans un fichier de sauvegarde.


## Drapeau « partagée » (prérequis aux suppressions)

Chaque table métier porte un booléen `partagee` (défaut `0`), défini dans `.kiro/steering/sync-ready.md` (D12).

1. The système SHALL mettre `partagee` à `1` avant tout envoi d'une ligne, et avant le stockage d'une ligne reçue.
2. The `partagee` SHALL être fusionné par OU logique entre appareils : `1` l'emporte, et il ne repasse jamais à `0`.
3. The `partagee` SHALL être transporté avec la ligne, sans être soumis au LWW des champs métier.
4. WHEN la pose de `partagee` a lieu THEN la `dateMiseAJour` SHALL NOT être modifiée.
5. WHEN une ligne a `partagee = 1` THEN sa suppression SHALL prendre la forme d'un tombstone, jamais d'un `DELETE`.
6. The hub SHALL accepter et conserver un tombstone pour un `uuid` qu'il ne connaît pas.
