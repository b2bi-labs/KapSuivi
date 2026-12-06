# Sécurité (esprit HDS)

Principe directeur : **aucune donnée persistante en clair sur le disque**, pas de backend, pas de cloud, pas de télémétrie.

## Chiffrement

- **Base de données** chiffrée au repos via **SQLCipher** (AES-256), activé par
  `hooks: user_defines: sqlite3: source: sqlcipher`.
- **Clé maître** : 256 bits aléatoire, **une seule** pour la base et les médias. Elle n'est jamais rangée en clair : `flutter_secure_storage` (Keystore Android / DPAPI Windows / Keychain iOS) ne garde que son **enveloppe**, chiffrée par une clé dérivée du PIN (voir « Authentification »). Appliquée à SQLCipher via `PRAGMA key` à l'ouverture, qui n'a lieu **qu'après la saisie du PIN**.
- **Fichiers médias** (avatars, futures photos/vidéos de bilans) chiffrés
  individuellement en **ChaCha20-Poly1305** (`.enc` version 2, `FormatEnc` ; les versions 0 et 1, en AES-256-GCM, ne sont plus lues), déchiffrés en mémoire (`MemoryImage`)
  ou via un fichier temporaire supprimé dans un `finally` après lecture vidéo.
- **Export/backup** de données patient chiffré avec mot de passe + signature HMAC (phase 4, `.ksdata`).

## Mémo et suivi

- Les **notes de suivi** (texte) sont dans la base chiffrée ; leurs **photos** sont des médias chiffrés `media/suivi/<photoId>.enc` (même format et même clé que les médias de bilan), déchiffrées en mémoire seulement, jamais copiées en clair. Supprimer une note, un traitement ou un patient supprime le fichier.
- La sauvegarde `.ksbak` embarque ces photos (`Recensement`, colonne `suivi_notes.photo_id`).
- Le mémo affiche des données de la fiche patient (NIR, courriel compris) **dans l'onglet seulement**, jamais dans un journal ni une notification.

## Fichiers sortant du périmètre chiffré

Certains exports produisent volontairement des fichiers **non chiffrés** — à traiter avec discernement :

- **PDF de bilan** (Phase 2a) : contient des **données patient**. Généré à la demande, **généré en mémoire puis enregistré à l'emplacement choisi par le praticien** via le sélecteur de fichier (aucun fichier temporaire ; pas de `share_plus` : l'envoi passe par l'outil MSSanté du praticien). Le praticien reste responsable de l'emplacement et de la suppression du fichier après envoi ; le formulaire le lui rappelle. Le partage sécurisé relève du praticien.
- **Fichier d'échange de template de bilan** (Phase 2a) : **non chiffré**, pour le **partage communautaire**. Justifié car un template est une **trame vierge sans aucune donnée patient** (inclut uniquement structure + scores + fonds). À ne pas confondre avec `.ksdata` (données patient, chiffré).

## Authentification

- **PIN de 8 chiffres** (`AppConstants.pinLength`), pas d'option plus courte. Le PIN n'est **pas stocké** (ni hash ni sel) : il sert à dériver une clé (PBKDF2-HMAC-SHA256, 250 000 itérations fixes, sel de 32 octets) qui déchiffre l'**enveloppe** de la clé maître (`EnveloppeCle`, ChaCha20-Poly1305, 98 octets : version, dérivation, itérations, sel, nonce, clé chiffrée + étiquette ; en-tête authentifié ; somme SHA-256 rangée avec elle). Vérifier le PIN = ouvrir l'enveloppe. Une enveloppe qui annonce moins de 250 000 itérations est **refusée** (pas de rétrogradation) ; au-delà de 2 000 000, aussi (valeur falsifiée).
- **PIN obligatoire au démarrage à froid**, y compris avec la biométrie. **Biométrie** optionnelle (local_auth) **seulement à chaud** (clé déjà en mémoire) ; refusée sinon (`AuthService.authenticateWithBiometrics`). Pas de biométrie sous Windows.
- **Déverrouillage à chaud et revalidation** (export, restauration, clé de sauvegarde) : **vérificateur éphémère** en mémoire (HMAC-SHA256 du PIN avec une clé aléatoire de session), jamais écrit ; la dérivation complète n'a lieu qu'à froid et au changement de PIN.
- **Trois états d'échec** : PIN erroné (seul à compter comme un essai) ; clé inutilisable (coffre vide ou en erreur, enveloppe absente, tronquée, version inconnue, somme fausse, itérations sous le plancher : écran « Données illisibles », ne compte pas) ; base illisible (enveloppe ouverte mais SQLCipher refuse : écran « Base endommagée », ne compte pas). Aucun ne supprime ni ne remplace quoi que ce soit.
- **Changement de PIN atomique** (`EncryptionService.changerPin`) : nouvelle enveloppe écrite à côté (`cle_enveloppe_suivante`), relue et ouverte avec le nouveau PIN, puis elle remplace l'ancienne, puis la copie est supprimée. Un arrêt à n'importe quelle étape laisse un PIN valable (l'ancien ou le nouveau), testé à chaque étape. Écran : Paramètres, Sécurité, « Changer le code PIN » (`ChangerPinForm`, modal en trois saisies ; l'ancien PIN est vérifié à la fin, ses échecs comptent dans le même compteur que le déverrouillage ; la session et la clé ne changent pas).
- **Blocage après 5 tentatives** PIN incorrectes (lockout temporaire persistant). Il borne les essais en ligne ; contre une attaque hors ligne, seules la dérivation et la longueur du PIN protègent (PBKDF2 se calcule vite sur carte graphique : la couche matérielle du coffre reste la première protection).
- **Hygiène mémoire** : un seul exemplaire de la clé maître (`EncryptionService.cleMaitre`, sans copie), PIN manipulé en octets effaçables (`List<int>` / `Uint8List`, vidés après vérification dans `LockScreen`, `PinSetupScreen`, `PinRevalidationForm`), sortie de dérivation et tampons effacés. Limites assumées : une `String` Dart ne s'efface pas (la chaîne hexadécimale de `PRAGMA key` n'existe que le temps de l'appel), la dérivation Dart pure et le canal natif copient le PIN, le verrouillage à chaud masque l'interface mais la clé reste en mémoire. Pas d'obfuscation de la clé.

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

## Passage à la clé enveloppée (fait sur la tablette)

> **Ce passage ne se refera pas.** Le rituel sauvegarde / réinitialisation / réimport était exceptionnel : toute évolution future doit se faire sur place, sans perte, et les futures migrations de schéma sont rétrocompatibles. Règles : `.kiro/steering/evolution-donnees.md`.

Plan et état : `.kiro/specs/securite-cles/tasks.md`. Le rituel de passage a été fait sur la tablette. **Il n'y a pas de migration sur place** : une installation existante (clé en clair dans le coffre, ancien PIN de 6 chiffres) est reconnue comme « Données illisibles » (base présente, aucune enveloppe). Le passage s'est fait **une fois**, par un rituel : sauvegarde `.ksbak`, installation propre, nouveau PIN de 8 chiffres, restauration.

- Restent : montée de version de `flutter_secure_storage` (et `file_picker`), dérivation native `BCrypt` sous Windows (aujourd'hui Dart pur, environ 1 s), mesure de la durée réelle de la dérivation sur la tablette.
- Algorithmes symétriques conservés (suffisants face à un ordinateur quantique : 256 bits donnent environ 128 bits de sécurité effective).
- Ordre au lancement : `main.dart` ne rouvre plus la base ; il vérifie seulement qu'une base n'existe pas sans enveloppe. La base s'ouvre après le PIN (`AuthNotifier` → `openAppDatabase`, `baseOuverteProvider`). Plus aucune migration de médias ni de schéma 1 à 5 : une base d'un schéma antérieur à 6 est refusée (`SchemaTropAncienException`), seule une sauvegarde récente est restaurable. Conséquence pour la synchronisation (Phase 3) : un hub ne peut pas démarrer sans surveillance.
## Correction orthographique

- **Locale et sans réseau** : Hunspell est compilé dans l'application (`packages/kapsuivi_orthographe`). Le texte saisi n'est envoyé ni au correcteur du système (Gboard, Google), ni à un service en ligne. Ne **jamais** brancher le correcteur par défaut de Flutter (`DefaultSpellCheckService`) : il passe par le service du système, hors de notre contrôle.
- Le dictionnaire (Dicollecte) et la liste d'appoint ne contiennent aucune donnée patient. Ils sont recopiés en clair dans `Application Support/orthographe/<version>/` (Hunspell lit des fichiers). Les suggestions sont gardées en mémoire (cache de 500 mots) et jamais écrites.
- Pas de « dictionnaire personnel » persistant pour l'instant : s'il en est ajouté un, ses mots peuvent révéler des noms de patients et doivent être chiffrés comme les autres données.

## Plateforme

- Permissions iOS caméra, photothèque et Face ID déclarées dans `Info.plist`.
- La signature **release Android** n'utilise jamais la clé debug. `android/app/build.gradle.kts` lit `android/key.properties` (ignoré par git) : `storeFile`, `storePassword`, `keyAlias` (`kapsuivi`), `keyPassword`. Sans ce fichier, la release reste **non signée**. Le keystore de distribution (`kapsuivi-release.jks`, PKCS12, RSA 2048, validité 10 000 jours) est hors dépôt, dans `%USERPROFILE%\.kapsuivi\`. **À sauvegarder hors de la machine avec ses mots de passe** : le perdre empêche toute mise à jour d'une app déjà installée. Build : `flutter build apk --release` ; vérification : `apksigner verify --print-certs -v app-release.apk` (SDK Android, build-tools).

## Sauvegarde et restauration (`.ksbak`)

- Fichier **chiffré** (STREAM ChaCha20-Poly1305 + HKDF-SHA256, `pointycastle`), dérivé d'un **pass** indépendant de la clé de l'appareil : une sauvegarde reste restaurable après changement de clé ou d'appareil. Fiche de pass (PDF + QR) à conserver hors de l'appareil.
- Médias `.enc` en version 2 (ChaCha20-Poly1305) seulement. Les chemins de médias absolus sont refusés (lecture, suppression, recensement).
- Export : relecture de contrôle (authentification de tous les messages, empreintes SHA-256) avant le renommage ; un fichier invalide n'est pas conservé.
- Restauration : tout est préparé dans `in_*`, bascule atomique avec production conservée en `bak_*`, retour arrière automatique ; confirmation bloquante et **revalidation du PIN** (compteur de tentatives partagé avec le verrouillage).
- Clé de base : la clé maître n'existe qu'après le PIN (`CleVerrouilleeException` sinon) ; une base présente sans enveloppe de clé donne l'écran « Données illisibles » sans rien créer (fail-closed).
- Android : `compileSdk` 37, permissions `POST_NOTIFICATIONS`, `FOREGROUND_SERVICE` et `FOREGROUND_SERVICE_DATA_SYNC`.
