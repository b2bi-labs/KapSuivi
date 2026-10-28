# Sécurité (esprit HDS)

Principe directeur : **aucune donnée persistante en clair sur le disque**, pas de backend, pas de cloud, pas de télémétrie.

## Chiffrement

- **Base de données** chiffrée au repos via **SQLCipher** (AES-256), activé par
  `hooks: user_defines: sqlite3: source: sqlcipher`.
- **Clé base** : 256 bits aléatoire stockée dans `flutter_secure_storage`
  (Keystore Android / Secure Enclave iOS), appliquée via `PRAGMA key` à l'ouverture.
- **Fichiers médias** (avatars, futures photos/vidéos de bilans) chiffrés
  individuellement en **AES-256-GCM** (`.enc`), déchiffrés en mémoire (`MemoryImage`)
  ou via un fichier temporaire supprimé dans un `finally` après lecture vidéo.
- **Export/backup** de données patient chiffré avec mot de passe + signature HMAC (phase 4, `.ksdata`).

## Fichiers sortant du périmètre chiffré

Certains exports produisent volontairement des fichiers **non chiffrés** — à traiter avec discernement :

- **PDF de bilan** (Phase 2a) : contient des **données patient**. Généré à la demande, **enregistré/ouvert localement** (pas de `share_plus` : l'envoi passe par l'outil MSSanté du praticien). L'emplacement d'écriture et le nettoyage des temporaires doivent minimiser la persistance en clair. Le partage sécurisé relève du praticien.
- **Fichier d'échange de template de bilan** (Phase 2a) : **non chiffré**, pour le **partage communautaire**. Justifié car un template est une **trame vierge sans aucune donnée patient** (inclut uniquement structure + scores + fonds). À ne pas confondre avec `.ksdata` (données patient, chiffré).

## Authentification

- **PIN 6 chiffres**, hashé via **PBKDF2-SHA256 + sel aléatoire 32 octets**.
- **Biométrie** optionnelle (local_auth) en complément du PIN.
- **Blocage après 5 tentatives** PIN incorrectes (lockout temporaire persistant).

## Session & verrouillage

Deux mécanismes distincts et complémentaires, portés par `AuthService` :

1. **Verrouillage différé en arrière-plan** (`scheduleDelayedLock`, `delayedLockMinutes = 10`)
   - À chaque passage en `paused` / `inactive`, un verrouillage est **programmé dans 10 minutes** — jamais immédiat.
   - Annulé au retour au premier plan (`resumed` → `cancelDelayedLock`), avec resynchronisation de l'état d'authentification local sur l'état réel du service.
   - Verrouillage **immédiat** uniquement sur `detached` (fermeture réelle de l'app).
   - Objectif : laisser les captures caméra/galerie se dérouler (le picker fait passer l'app en `paused`) et éviter les verrouillages intempestifs lors de courtes interruptions.
   - Le timer est en mémoire : si l'OS tue le process en arrière-plan, l'app redémarre sur l'écran de verrouillage, donc la sécurité reste préservée.

2. **Timeout d'inactivité** (`checkSessionTimeout`, `sessionTimeoutMinutes = 15`)
   - Basé sur `keyLastActivity` ; verrouille après 15 minutes sans activité.

> Détail de conception et historique : voir `.kiro/specs/pin-camera-interruption/`.

## Plateforme

- Permissions iOS caméra, photothèque et Face ID déclarées dans `Info.plist`.
- La signature **release Android** n'utilise plus la clé debug ; un keystore de distribution doit être injecté par l'environnement CI/local avant publication.
