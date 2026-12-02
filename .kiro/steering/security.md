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

- **PDF de bilan** (Phase 2a) : contient des **données patient**. Généré à la demande, **généré en mémoire puis enregistré à l'emplacement choisi par le praticien** via le sélecteur de fichier (aucun fichier temporaire ; pas de `share_plus` : l'envoi passe par l'outil MSSanté du praticien). Le praticien reste responsable de l'emplacement et de la suppression du fichier après envoi ; le formulaire le lui rappelle. Le partage sécurisé relève du praticien.
- **Fichier d'échange de template de bilan** (Phase 2a) : **non chiffré**, pour le **partage communautaire**. Justifié car un template est une **trame vierge sans aucune donnée patient** (inclut uniquement structure + scores + fonds). À ne pas confondre avec `.ksdata` (données patient, chiffré).

## Authentification

- **PIN 6 chiffres**, hashé via **PBKDF2-SHA256 + sel aléatoire 32 octets**.
- **Biométrie** optionnelle (local_auth) en complément du PIN.
- **Blocage après 5 tentatives** PIN incorrectes (lockout temporaire persistant).

## Session & verrouillage

Deux mécanismes distincts et complémentaires, portés par `AuthService` :

1. **Verrouillage différé en arrière-plan** (`scheduleDelayedLock`, `delayedLockMinutes = 10`)
   - À chaque passage en `paused` / `inactive` / `hidden`, un verrouillage est **programmé dans 10 minutes** (`entrerArrierePlan`) — jamais immédiat. À échéance, le minuteur verrouille le service **et prévient l'interface** (`onVerrouillageAutomatique`), même si la fenêtre est encore visible (sans focus).
   - Au retour au premier plan (`resumed` → `revenirPremierPlan`), la décision se prend **d'après l'horloge** (heure d'entrée en arrière-plan ≥ 10 min), pas d'après le minuteur : le système peut suspendre le processus et le minuteur ne s'exécute alors jamais. Puis resynchronisation de l'état d'authentification local sur l'état réel du service.
   - Verrouillage **immédiat** uniquement sur `detached` (fermeture réelle de l'app).
   - Objectif : laisser les captures caméra/galerie se dérouler (le picker fait passer l'app en `paused`) et éviter les verrouillages intempestifs lors de courtes interruptions.
   - Le timer est en mémoire : si l'OS tue le process en arrière-plan, l'app redémarre sur l'écran de verrouillage, donc la sécurité reste préservée.

**Affichage du verrouillage (quel que soit le mécanisme)** : une fois la session ouverte, l'écran de verrouillage est affiché **par-dessus** l'application (`VerrouillageSuperpose`, branché dans `MaterialApp.router(builder:)`), sans navigation. L'écran courant, ses formulaires et ses brouillons non sauvegardés restent montés mais **masqués, inertes et sans focus** (`Offstage` + `ExcludeFocus` + `TickerMode`) ; le déverrouillage les restitue tels quels. Le routeur ne redirige vers `/lock` qu'avant la première authentification du lancement (`AuthNotifier.sessionOuverte`). Si l'OS tue le process, les saisies non sauvegardées sont perdues (inchangé).

2. **Timeout d'inactivité** (`sessionTimeoutMinutes = 15`)
   - **Minuteur actif** dans `AuthNotifier` (`_inactiviteTimer`) : l'écran se verrouille de lui-même après 15 minutes sans activité, sans attendre un toucher. Le contrôle sur `keyLastActivity` (`checkSessionTimeout`) est conservé au retour au premier plan et à chaque activité, au cas où le minuteur aurait été suspendu.
   - Sont une **activité** : toucher, molette, survol souris (`Listener` de `KapSuiviApp`) et touche du clavier physique (`HardwareKeyboard`). Prise en compte au plus une fois toutes les 5 s. La saisie au clavier **tactile** (logiciel) n'est pas détectée tant qu'on ne touche pas l'écran.

> Détail de conception et historique : voir `.kiro/specs/pin-camera-interruption/`.

## Plateforme

- Permissions iOS caméra, photothèque et Face ID déclarées dans `Info.plist`.
- La signature **release Android** n'utilise jamais la clé debug. `android/app/build.gradle.kts` lit `android/key.properties` (ignoré par git) : `storeFile`, `storePassword`, `keyAlias` (`kapsuivi`), `keyPassword`. Sans ce fichier, la release reste **non signée**. Le keystore de distribution (`kapsuivi-release.jks`, PKCS12, RSA 2048, validité 10 000 jours) est hors dépôt, dans `%USERPROFILE%\.kapsuivi\`. **À sauvegarder hors de la machine avec ses mots de passe** : le perdre empêche toute mise à jour d'une app déjà installée. Build : `flutter build apk --release` ; vérification : `apksigner verify --print-certs -v app-release.apk` (SDK Android, build-tools).

## Sauvegarde et restauration (`.ksbak`)

- Fichier **chiffré** (STREAM ChaCha20-Poly1305 + HKDF-SHA256, `pointycastle`), dérivé d'un **pass** indépendant de la clé de l'appareil : une sauvegarde reste restaurable après changement de clé ou d'appareil. Fiche de pass (PDF + QR) à conserver hors de l'appareil.
- Médias `.enc` en version 2 (ChaCha20-Poly1305) ; versions 0 et 1 (AES-GCM) toujours lisibles, migration en arrière-plan (isolate).
- Export : relecture de contrôle (authentification de tous les messages, empreintes SHA-256) avant le renommage ; un fichier invalide n'est pas conservé.
- Restauration : tout est préparé dans `in_*`, bascule atomique avec production conservée en `bak_*`, retour arrière automatique ; confirmation bloquante et **revalidation du PIN** (compteur de tentatives partagé avec le verrouillage).
- Clé de base : `getOrCreateDbKey` échoue (fail-closed) si la base existe sans clé.
- Android : `compileSdk` 37, permissions `POST_NOTIFICATIONS`, `FOREGROUND_SERVICE` et `FOREGROUND_SERVICE_DATA_SYNC`.
