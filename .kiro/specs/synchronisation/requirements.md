# Synchronisation — Requirements

## Introduction

Cette fonctionnalité permet de synchroniser les données d'une **instance** KapSuivi (base SQLite chiffrée + clé + dossier média) entre deux appareils sur un **même réseau local**, sans backend ni cloud, dans le respect de l'esprit HDS (données de santé chiffrées, aucune fuite en clair).

La synchronisation suit une topologie **hub-and-spoke** : un appareil joue le rôle de **hub** (fait autorité pour le transport et l'arbitrage de session), les autres sont des **spokes**. Un spoke est appairé à **un seul** hub ; un hub peut servir **plusieurs** spokes. Dans le cas de deux appareils seulement, l'un est hub et l'autre spoke (P2P de fait).

La résolution de conflits repose sur un **CRDT léger de type LWW-Register par champ**, avec une **horloge logique hybride (HLC)** et des **tombstones** pour les suppressions, garantissant la **convergence** des répliques quel que soit l'ordre d'application des changements.

### Portée (scope)

- **Dans le scope** : synchronisation d'une instance unique (une base, une clé, un dossier média) entre un hub et un ou plusieurs spokes ; appairage sécurisé ; transport chiffré et authentifié ; synchronisation de **toutes les données** de l'instance — données patient, **librairie Base Bilan** (modèles, scores, fonds de body chart) et **paramètres** — structurées **et** fichiers médias ; déclenchement manuel avec retour d'état (périmètre détaillé : Requirement 5.8 et Requirement 10).
- **Hors scope (autres specs)** : le mode multi-utilisateur (plusieurs instances isolées, hub Windows gérant N instances en parallèle) ; la synchronisation automatique en arrière-plan ; la sauvegarde/restauration (`.ksbak`).

### Glossaire

- **Instance** : un jeu de données isolé = une base SQLite chiffrée + sa clé + son dossier média `.enc` + son dossier de fonds de body chart (non chiffrés).
- **Hub** : appareil qui héberge la session de synchronisation et arbitre le transport. Priorité au poste Windows s'il existe.
- **Spoke** : appareil appairé à un hub, qui s'y synchronise.
- **HLC (Hybrid Logical Clock)** : horloge logique combinant temps physique et compteur logique, robuste à la dérive des horloges des appareils.
- **Tombstone** : marqueur de suppression conservé pour propager une suppression sans la « ressusciter » lors d'une sync ultérieure.
- **LWW-Register par champ** : chaque champ d'un enregistrement porte sa propre estampille HLC ; au conflit, la valeur à l'estampille la plus récente l'emporte, champ par champ.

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

### Requirement 4 — Déclenchement manuel et retour d'état

**User story:** En tant qu'utilisateur, je veux déclencher manuellement une synchronisation et voir son état, afin de garder le contrôle sur le moment et de savoir si mes données sont à jour.

#### Acceptance Criteria

1. WHEN l'utilisateur est dans l'application THEN un **bouton de synchronisation** SHALL être présent en bas du navigation rail, **aussi bien sur le hub que sur le spoke**.
2. WHEN l'utilisateur active le bouton **depuis un spoke** THEN le système SHALL ouvrir la connexion vers son hub ET démarrer la synchronisation (toujours possible si le hub écoute).
3. WHEN l'utilisateur active le bouton **depuis le hub** THEN le système SHALL démarrer la synchronisation avec les spokes **actuellement joignables** (application active et à l'écoute) ; les spokes non joignables sont ignorés.
4. IF l'utilisateur active le bouton depuis le hub AND aucun spoke n'est joignable THEN le système SHALL l'indiquer clairement (aucun appareil disponible) sans erreur.
5. WHILE une synchronisation est en cours THEN le bouton SHALL afficher l'état **« en cours »**.
6. WHEN une synchronisation se termine avec succès THEN le système SHALL afficher l'état **« réussie »** ET enregistrer/afficher l'horodatage de la **dernière synchronisation réussie**.
7. WHEN une synchronisation échoue THEN le système SHALL afficher l'état **« échec »** avec une indication exploitable, sans altérer les données locales de façon incohérente.
8. WHEN aucune synchronisation n'a encore eu lieu THEN le système SHALL l'indiquer (jamais synchronisé).
9. The synchronisation SHALL être déclenchée uniquement manuellement à ce stade (pas de synchronisation automatique en arrière-plan).

> **Note technique (contrainte physique)** : quel que soit l'initiateur (hub ou spoke), c'est **toujours le spoke qui ouvre la connexion TCP** vers le hub (serveur). Le hub ne peut donc synchroniser qu'avec les spokes dont l'application est active au moment du déclenchement — une tablette en arrière-plan n'écoute pas. Cette limite est assumée en v1 manuelle (les deux appareils sont présents et actifs lors d'une synchronisation volontaire).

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
3. The synchronisation SHALL **exclure** les réglages **propres à l'appareil**, qui ne doivent jamais quitter celui-ci : PIN (hash + sel), biométrie, compteur/blocage de tentatives, clé de la base, identités de confiance d'appairage, rôle hub/spoke, préférences d'affichage locales (thème).
4. WHEN un nouveau paramètre est ajouté à l'application THEN sa conception SHALL préciser s'il est **d'instance** (synchronisé) ou **d'appareil** (local) ; par défaut, un paramètre métier est d'instance.

---

## Prérequis techniques identifiés

- Les tables actuelles utilisent des **clés primaires auto-incrémentées** (`id`), incompatibles avec une identité stable multi-appareils. La synchronisation DOIT s'appuyer sur les colonnes **`uuid`** (convention sync-ready, `.kiro/steering/sync-ready.md`), présentes sur `patients`, `traitements`, `traitement_tags` et toutes les tables Bilan.
- **Dette à résorber avant la synchronisation** :
  - FK encore exprimées par `id` : `traitements.patientId` → `patientUuid` ; `traitement_tag_liens` (`traitementId`/`tagId`) → `traitementUuid`/`tagUuid`.
  - Table **`praticiens`** (singleton `id = 1`) **non sync-ready** : ni `uuid` ni `dateCreation`. Ajouter un `uuid` stable et `dateCreation` ; au premier appairage, le praticien du spoke et celui du hub représentent la **même** entité (adoption de l'`uuid` du hub, puis fusion champ par champ — R10.2).
- Le schéma devra être étendu pour porter les **métadonnées CRDT** : estampilles HLC par champ (ou journal d'opérations), identifiant d'appareil d'origine, et table de **tombstones**.

- **Ouverture de la base après la saisie du PIN** (implémentée, voir `.kiro/specs/securite-cles/tasks.md`) : la clé maître est enveloppée par le PIN et la base ne s'ouvre qu'après le déverrouillage, y compris au démarrage à froid. Un **hub** ne peut donc pas démarrer sans surveillance : il ne publie le service mDNS et n'accepte les connexions qu'une fois la base ouverte, et refuse toute connexion de synchronisation tant que la base est fermée. À reprendre en design.

### Pistes techniques (à valider en design, pas des engagements)

- **Transport mTLS** : réalisable en **`dart:io` natif**, sans dépendance externe.
  - Hub (serveur) : `HttpServer.bindSecure(..., requestClientCertificate: true)` ou `SecureServerSocket`, avec `SecurityContext.setTrustedCertificates(...)` pour n'accepter que les spokes appairés.
  - Spoke (client) : `HttpClient` / `SecureSocket` avec `SecurityContext` (certificat client) + `badCertificateCallback` pour **épingler** le certificat du hub appairé.
- **Génération des certificats d'identité** (clé + X.509 auto-signé par appareil, à l'appairage) : pas d'API haut niveau dans `dart:io`. Candidats : **`pointycastle`** (déjà présent) ou `basic_utils`. **Point le moins trivial, à prototyper.**
- **Découverte réseau** : **mDNS/DNS-SD**. Candidat : package **`nsd`** (publication + découverte, couvre Windows + Android). `multicast_dns` seul ne publie pas. Prévoir le **repli par adresse manuelle** si le multicast est bloqué.
- **Anti-MITM à l'appairage** : logique applicative (confirmation d'empreinte de certificat dérivée du code à 6 chiffres), par-dessus le transport.
- **Risque principal** à lever par prototype : génération de certificats X.509 et comportement du **serveur mTLS sur les deux plateformes (Windows + Android)**.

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
