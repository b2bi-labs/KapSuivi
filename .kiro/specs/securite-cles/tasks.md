# Sécurité des clés — Plan de tâches

> Issu de la revue critique du plan de sécurité (décembre 2026). Références :
> - Audit et durcissement déjà réalisé : `.kiro/specs/securite/tasks.md`
> - Sauvegarde et restauration : `.kiro/specs/sauvegarde-restauration/` (Requirement 16, design §14)
> - Règles : `.kiro/steering/security.md`, `.kiro/steering/tech.md`
>
> Les chemins de code sont relatifs à `kapsuivi/`. Cette spec **remplace** les anciennes tâches de migration de clés et de formats de la spec `securite` (migration de `flutter_secure_storage`, enveloppement de la clé par le PIN, séparation des clés base et médias).

## En bref

**Objectif.** Faire du PIN un vrai verrou de la clé de chiffrement, et pas seulement de l'interface, sans alourdir l'usage quotidien.

**Principe : aucune migration sur place.** Le `.ksbak` ne dépend d'aucune clé de l'appareil (sauvegarde-restauration, Requirement 16.1). Une restauration sur installation propre génère de nouvelles clés et rechiffre la base et les médias. L'application n'étant exploitée que sur un seul appareil, un **rituel manuel unique** (étape 4) remplace tout code de migration.

**Ce que l'utilisateur voit changer**
- Le PIN est demandé à **chaque démarrage à froid** (redémarrage de la tablette, application fermée par le système), y compris quand la biométrie est activée. La biométrie ne sert plus qu'à rouvrir l'app déjà ouverte en mémoire.
- Un **PIN de 8 chiffres** (au lieu de 6), choisi pendant le rituel de passage.
- Des messages d'erreur plus précis : PIN erroné, clé illisible, base endommagée.
- Une fois, le **rituel de passage** (environ une demi-heure) : sauvegarde, installation propre, restauration, nouveau PIN.

**Ce qui ne change pas** : le verrouillage et le déverrouillage au quotidien (instantané à chaud), le format des sauvegardes `.ksbak` et les sauvegardes existantes (restaurables telles quelles), les algorithmes de chiffrement des données.

## Comment ça marche

```
PIN saisi (8 chiffres)
  │  PBKDF2-SHA256 natif, 250 000 itérations (fixes), sel de 32 octets
  ▼
Clé de déverrouillage (éphémère, jamais stockée)
  │  déchiffre (ChaCha20-Poly1305, authentifié)
  ▼
Enveloppe  ── rangée dans ──►  Coffre de l'appareil (Keystore Android / DPAPI Windows)
  │  contient
  ▼
Clé maître de 256 bits (une seule) ──► base SQLCipher  +  médias chiffrés (.enc)
```

- **Deux verrous à franchir** pour lire la clé : le coffre de l'appareil (protégé par le matériel) **et** le PIN.
- **Le PIN n'est stocké nulle part**, ni en clair ni sous forme de hash. Un hash gardé à côté de l'enveloppe serait un second moyen d'attaque hors ligne, au coût du plus faible des deux. Vérifier le PIN, c'est réussir à déchiffrer l'enveloppe.
- **Déverrouillage à froid** (démarrage de l'app) : PIN, dérivation complète, déchiffrement de l'enveloppe, ouverture de la base.
- **Déverrouillage à chaud** (l'app tourne, l'écran s'est verrouillé) : la clé est déjà en mémoire. Un **vérificateur éphémère** (HMAC du PIN avec une clé de session aléatoire), calculé après la saisie à froid et gardé **uniquement en mémoire**, contrôle le PIN instantanément. Il n'existe jamais sur le disque et disparaît avec le processus.
- **Biométrie** : seulement pour ce déverrouillage à chaud. Elle ne touche jamais à la clé, donc elle ne peut pas être le maillon faible.

## Décisions

| Sujet | Décision | Raison |
|---|---|---|
| Algorithmes de chiffrement | Conservés : SQLCipher (AES-256, HMAC-SHA512), médias ChaCha20-Poly1305 (`.enc` v2), `.ksbak` (HKDF-SHA256 + ChaCha20-Poly1305 en flux), pass de 128 bits | Solides. Face à un ordinateur quantique, un chiffrement symétrique de 256 bits garde environ 128 bits de sécurité : suffisant. AES-128 lui-même est jugé sûr par quasi-consensus : inutile d'allonger le pass |
| Clé publique | Aucune dans l'app, sauf la couche matérielle de `flutter_secure_storage` v10 et suivants (RSA-OAEP d'après un ticket du projet, **à vérifier**) et TLS en Phase 3 | Seule la clé publique est vulnérable au quantique. Si la couche RSA tombait, **seule l'enveloppe par le PIN protégerait encore** la clé : d'où l'intérêt d'un PIN fort |
| Clé maître | **Une seule** clé aléatoire de 256 bits. Pas de sous-clés HKDF | Les deux clés auraient le même stockage, le même déverrouillage et la même mémoire : gain pratique quasi nul pour un coût de maintenance permanent |
| Dérivation du PIN | **PBKDF2-HMAC-SHA256 natif, 250 000 itérations, fixes** (sel de 32 octets) | Décision du 3 décembre 2026, d'après le banc d'essai (tâche 2.1). Galaxy Tab S5e SM-T720 (Android 11, release) : environ 3,9 µs par itération, donc **250 000 ≈ 1 s** ; 600 000 = 2,3 s, trop long. Aucune implémentation Java ne fait mieux (la boucle sur `Mac` est plus lente que `SecretKeyFactory`). PC Windows (natif) : 250 000 ≈ 85 ms. Le Dart pur est exclu (PC : 482 ms pour 100 000, 2 257 ms pour 600 000). Le nombre d'itérations est écrit dans l'enveloppe : il peut être relevé plus tard (voir 3.1) |
| Hash du PIN | **Supprimé** (`pin_hash`, `pin_salt`) | Voir « Comment ça marche » |
| Stockage de l'enveloppe | `flutter_secure_storage` **à jour** (Keystore / DPAPI), **pas de fichier à nous** | Pas de code natif de coffre à maintenir ; pas de clé enveloppée laissée dans un fichier lisible. Une montée de version future du plugin **ne peut plus compter sur un rituel** (voir `.kiro/steering/evolution-donnees.md`) : elle exige une lecture sans perte de l'ancien stockage |
| Longueur du PIN | **8 chiffres pour tous**, sans option à 6 chiffres | Multiplie par 100 le coût d'une attaque hors ligne (10⁸ combinaisons au lieu de 10⁶) : plus rentable que d'affiner l'algorithme. Une seule règle, pas de réglage à maintenir. Le PIN actuel n'est pas converti : un nouveau PIN est choisi pendant le rituel |
| Mémoire | Hygiène (peu de copies, effacement), **pas d'obfuscation** de la clé | Un masque en mémoire se lit comme la clé ; la base et le déchiffrement des médias exigent la clé en clair : faux sentiment de sécurité |

## Ce qu'on a écarté, et pourquoi

| Idée | Pourquoi non |
|---|---|
| Migrer `flutter_secure_storage` sur place (paliers 9, 10, 11) | Des utilisateurs du plugin ont perdu des données lors de ses migrations (ticket #1043), et la v11 a supprimé les chemins de migration depuis la v9 avec perte silencieuse (ticket #1235). Le rituel évite tout cela |
| Brancher la restauration dans l'écran « Données illisibles » | La réinstallation suivie d'un import depuis les Paramètres donne le même résultat |
| Sous-clés base et médias par HKDF | Gain théorique, coût permanent |
| Argon2id ou scrypt en Dart pur | Trop lents sur la tablette (le Dart pur est de 10 à 20 fois plus lent que le natif) |
| Argon2id ou PBKDF2 en code C compilé pour toutes les plateformes (hooks de compilation) | Gain réel mais limité pour un PIN numérique : Argon2id (qui consomme de la mémoire) freine mieux les cartes graphiques, mais d'un facteur de l'ordre de **30 à 60** (estimation du 3 décembre 2026, **corrigée** : première estimation de 5 à 10 trop basse ; calcul de principe fondé sur la bande passante mémoire d'une RTX 4090, aucun banc d'essai Argon2id trouvé), pour du code cryptographique à maintenir. Le vrai levier reste la longueur du secret (passer de 8 à 12 chiffres multiplie le coût par 10 000). À reconsidérer si un secret plus long est proposé un jour |
| Itérations calibrées selon l'appareil, ou 600 000 itérations en 2,3 s | Écartées : valeur fixe retenue pour la simplicité (une seule règle, un seul test) |
| Obfuscation de la clé en mémoire | Voir « Décisions » |
| Phrase de passe obligatoire sous Windows | Contrainte d'usage forte pour un gain modeste ; BitLocker et le verrouillage de la session Windows couvrent l'essentiel |
| Biométrie liée à une clé matérielle au démarrage à froid | Complexité Android native, et la biométrie deviendrait un maillon de la chaîne de déchiffrement. Le PIN obligatoire à froid est plus simple et évite aussi de l'oublier |

## Étapes dans l'ordre

| Étape | Contenu | Dépend de | Impact utilisateur |
|---|---|---|---|
| 1. Correctifs rapides | Veille, libpng, copies en clair, import `.ksmodele`, plugin, messages | rien | aucun |
| 2. Mesure | Banc d'essai de la dérivation du PIN sur la tablette | rien | aucun |
| 3. Livraison | Nouvelle version des clés | étape 2 | PIN de 8 chiffres à chaque démarrage à froid |
| 4. Passage | Rituel unique sur l'appareil réel | étape 3, export et restauration essayés sur l'appareil | une demi-heure, une fois |
| 5. Finalisation | Documentation et code devenu inutile | étape 4 | aucun |

## Étape 1 — Correctifs rapides (sans impact utilisateur)

- [x] 1.1 **Outiller la veille des vulnérabilités** : ajouter `osv-scanner --lockfile kapsuivi/pubspec.lock` (script manuel ou CI), un contrôle mensuel de `flutter pub outdated`, et un rappel pour consulter le catalogue KEV de la CISA.
  - *Fait* : script `kapsuivi/tool/verifier_vulnerabilites.ps1` (osv-scanner, `flutter pub outdated`, rappel KEV), exécuté une fois.
  - *Fait* : osv-scanner 2.7.1 installé. Premier passage (3 décembre 2026) : 158 paquets analysés dans `pubspec.lock`, **aucune vulnérabilité signalée**.
  - Reste à la charge de l'utilisateur : poser le rappel mensuel.
- [x] 1.2 **Vérifier la version de libpng du moteur Flutter** (au moins 1.6.56) sur Flutter 3.50.1 ; suivre l'issue Flutter #190987 si besoin. L'app décode des PNG choisis par l'utilisateur et, avec l'import `.ksmodele`, des images venant d'autres kinés.
  - *Fait* : le `DEPS` du tag Flutter 3.50.1 (SDK installé) épingle `third_party/libpng` au commit `ced6b6c0` (18 août 2026), dont `png.h` annonce **1.6.58**, donc au-delà de 1.6.56. Version déduite des sources du moteur, pas mesurée sur le binaire ; l'état de l'issue #190987 n'est pas vérifié.
- [x] 1.3 **Copie en clair de la base à l'export** : `ExportService` écrit un instantané **entièrement en clair** (`instantane_*.sqlite.tmp`) dans `dossierTemporaire`. Vérifier où il pointe ; un plantage le laisse sur le disque. Le supprimer au lancement (comme les `media_*`) et au début d'un export. Test : un instantané laissé par un plantage est supprimé au lancement suivant.
  - *Fait (atténuation)* : le fichier reste créé, mais il est nettoyé. Le supprimer complètement est l'objet de la tâche 1.8. `dossierTemporaire` = `<dossier temporaire du système>/exports`. `ExportService.nettoyerInstantanes` (instantanés et annexes `-journal`, `-wal`, `-shm`) est appelé dans `main.dart` et au début de chaque export. Test : `test/nettoyage_instantanes_test.dart`.
- [x] 1.4 **Import `.ksmodele`** (fichier non chiffré partagé entre kinés : **entrée non fiable**) :
  - Vérifier que l'`uuid` et l'extension lus dans le fichier ne servent pas à construire un chemin (`saveUnencryptedBytes` : `body_charts/<fileBaseName><ext>`). Si c'est le cas, valider ou régénérer ces valeurs.
  - Ajouter des limites de taille du fichier et des images, de profondeur du JSON et de longueur des formules, et valider les images avant affichage.
  - Test avec un fichier piégé (uuid avec `../`, extension inattendue, image démesurée).
  - *Fait* : la faille était **réelle** : l'`uuid` du fichier servait tel quel de nom de fichier (`body_charts/<uuid><ext>`), donc un `uuid` en `../..` permettait d'écrire hors du dossier prévu, et la suppression d'un fond effaçait le chemin enregistré. Corrections :
    - `uuid` limité à `[A-Za-z0-9_-]` (64 caractères au plus) pour modèles, scores et fonds ; extensions d'image restreintes à `.png`, `.jpg`, `.jpeg`, `.webp`, `.gif` ;
    - limites : 64 Mio par fichier (contrôlé avant lecture), 500 éléments par type, 500 éléments par score, ≈ 10 Mio par image, 64 niveaux d'imbrication JSON (calculés sans récursion), 1 000 caractères par formule ;
    - toutes les images sont vérifiées (signature PNG, JPEG, GIF, WebP) **avant** toute écriture ;
    - `MediaService` refuse tout chemin relatif contenant `..`, `.`, un segment vide, `\`, `:` ou un caractère nul, et ne supprime plus un chemin douteux hérité d'une base.
    - Tests : `test/echange_securite_test.dart`.
  - **À vérifier sur la base actuelle** : qu'aucun fond ne porte un chemin douteux (`SELECT uuid, image_path FROM fonds_body_chart WHERE image_path LIKE '%..%' OR image_path LIKE '%:%'`).
- [x] 1.5 **Option `resetOnError` de `flutter_secure_storage`** : vérifier sa valeur actuelle. Si elle est active, une erreur du Keystore efface tous les secrets en silence : la fixer à `false`.
  - *Fait* : la valeur par défaut du plugin en version 9.2.4 est déjà `false` (vérifié dans ses sources). Elle est maintenant écrite explicitement dans les quatre instances (`EncryptionService`, `AuthService`, `PassRepository`, `ThemeModeStore`) pour qu'un changement de défaut dans une version future n'efface rien.
- [x] 1.6 **Message de verrouillage** « Compte verrouillé. Contactez le support » : le blocage dure 15 minutes et il n'existe pas de support. Remplacer par un message exact (durée restante).
  - *Fait* : « Trop d'essais. Réessayez dans N minute(s). », décompte rafraîchi toutes les 5 secondes, affiché aussi au lancement pendant un blocage. **Défaut corrigé au passage** : le pavé restait désactivé après l'échéance du blocage tant qu'aucune action ne rafraîchissait l'état. `AuthService.isLocked` tient maintenant compte de l'échéance et `blocageRestant` expose la durée. Tests : `test/blocage_pin_test.dart`.
- [x] 1.7 **Écran « Données illisibles »**
  - Remplacer « disponible dans une prochaine version » par la procédure réelle : réinstaller l'application (sous Windows, supprimer d'abord l'ancien dossier de données), puis importer une sauvegarde `.ksbak` depuis les Paramètres. Le branchement direct de la restauration dans cet écran n'est **pas** nécessaire.
  - Afficher cet écran aussi quand la clé existe **mais n'ouvre pas la base** (aujourd'hui `main.dart` n'intercepte que `CleDonneesAbsenteException` ; l'échec semble survenir plus tard, à la première requête : à vérifier).
  - *Fait* : confirmé, Drift n'ouvre la base qu'à la première requête. `openAppDatabase` exécute maintenant `SELECT 1` et lève `BaseIllisibleException` en cas d'échec (clé qui ne convient pas ou fichier endommagé ; rien n'est modifié ni supprimé). `main.dart` affiche alors l'écran « Base endommagée » (même procédure de récupération, détail technique en petit, dossier de données sous Windows). Le texte de l'écran « Données illisibles » décrit la procédure réelle. Tests : `test/ouverture_base_illisible_test.dart`.

- [x] 1.8 **Plus aucun instantané en clair sur le disque (export)**
  - **Idée** : l'instantané en clair de la base ne vit que **en mémoire**, dans un système de fichiers virtuel de `sqlite3` (`InMemoryFileSystem`, `package:sqlite3/common.dart`). Aucun format ni aucune clé ne change, et un plantage ne laisse rien sur le disque.
  - **Prototype validé** (3 décembre 2026, `sqlite3` 3.9.2, test jetable) :
    - `sqlite3.registerVirtualFileSystem(InMemoryFileSystem(name: 'ksbak-mem'))` ;
    - la base de production est ouverte avec `uri: true` et sa clé ; `ATTACH DATABASE 'file:/snap.db?vfs=ksbak-mem' AS plaintext KEY ''` puis `sqlcipher_export('plaintext')` ;
    - le fichier en mémoire commence par `SQLite format 3`, se rouvre par une seconde connexion (`sqlite3.open('/snap.db', vfs: 'ksbak-mem')`), supporte `DELETE` et `VACUUM` (avec `PRAGMA temp_store = MEMORY` pour que les temporaires ne passent pas par le disque) ; le dossier ne contient que la base de production.
  - **À faire** :
    - dans `ExportService`, remplacer l'instantané fichier par ce fichier en mémoire : élagage et recensement par Drift (`NativeDatabase.opened`) sur la connexion en mémoire, entrée de la base écrite depuis `fileData` par morceaux ;
    - nom du VFS unique par export, désenregistré dans un `finally` (comme la suppression de l'instantané aujourd'hui) ;
    - garde de taille : au-delà d'un seuil à fixer après mesure de la base réelle (la mémoire utilisée est environ celle de la base, une à deux fois), repli sur le fichier temporaire actuel, nettoyé comme en 1.3 ;
    - tests : `export_service_test`, `ksbak_compatibilite_test` inchangés ; ajouter « aucun fichier `instantane_*` n'est créé pendant un export ».
  - **Limites** : la mémoire d'un processus peut être écrite dans le fichier d'échange du système (swap) ; c'est le cas de toute donnée en clair en mémoire, et sans commune mesure avec un fichier laissé dans le dossier temporaire.

  - *Fait* (3 décembre 2026) : `ExportService` crée l'instantané dans un `InMemoryFileSystem` propre à l'export (nom unique, retiré et écrasé de zéros dans un `finally`). Élagage, recensement et `VACUUM` passent par une connexion Drift sur ce fichier en mémoire ; l'entrée de la base est lue par morceaux de 1 Mio. Repli sur le fichier temporaire (nettoyé comme en 1.3) quand la base dépasse `ExportService.seuilMemoireDefaut` (256 Mio, injectable). Aucun format ni aucune clé ne change. Tests : `test/export_service_test.dart` (aucune copie sur le disque pendant l'export, deux exports de suite, repli au-delà du seuil) ; `ksbak_compatibilite_test` et `restauration_service_test` inchangés et verts.
  - **Reste à mesurer** : la mémoire utilisée sur la tablette avec la base réelle ; ajuster le seuil si besoin.

- [x] 1.9 **Même principe pour la restauration** *(constaté pendant 1.8)*
  - `RestaurationService.preparer` écrivait la base **en clair** dans `in_clair.sqlite.tmp` (Application Support) avant de la rechiffrer avec la clé de l'appareil. Elle existait donc en clair pendant la restauration.
  - *Fait* : nouvelle classe `BaseEnClair` (`lib/features/sauvegarde/data/base_en_clair.dart`). Le flux de la base est reçu dans un `InMemoryFileSystem` propre à la restauration ; `chiffrerVers` fait `ATTACH` depuis ce système virtuel puis `sqlcipher_export('main', 'plaintext')` vers la base chiffrée avec la clé de l'appareil, en conservant `user_version`. Au-delà de `seuilMemoire` (256 Mio, injectable), le contenu déjà reçu bascule dans `in_clair.sqlite.tmp` (repli, supprimé dans tous les cas et à la reprise après coupure). La mémoire est écrasée de zéros et le système virtuel retiré dans un `finally`, y compris en cas d'échec ; la copie disparaît dès la base chiffrée écrite, avant l'ouverture et la migration de `in_kapsuivi_db.sqlite`.
  - Tests : `restauration_service_test.dart` (aucun fichier en clair sur le disque pendant la restauration, repli au-delà du seuil avec le même résultat, échec en cours de flux sans reste) ; `ksbak_compatibilite_test` et `operation_sauvegarde_test` inchangés et verts.

- [x] 1.10 **Bouton « Réinitialiser les données » (écran « Données illisibles », Windows et Android)**
  - Sous Windows, réinstaller ne supprime pas les données ; sous Android, les supprimer passe par les réglages du système. L'écran propose **Réinitialiser les données…**, avec un avertissement (tout sera supprimé définitivement, seule la restauration d'une sauvegarde `.ksbak` avec son pass récupérera les données, sans sauvegarde elles seront perdues), un bouton **Annuler** par défaut, et un clic hors de la boîte ne la ferme pas.
  - `ReinitialisationDonnees` (`lib/core/utils/reinitialisation_donnees.dart`) supprime, **par leur nom**, la base et ses annexes, `media/`, `body_charts/`, les marqueurs et résultats de restauration, `bak_*`, `in_*` et `*.tmp`, puis les copies temporaires (`exports/`, `media_*`), puis vide le coffre de l'appareil (clé, PIN, réglages). Le reste du dossier n'est pas touché. Le coffre n'est vidé **que si tous les fichiers ont été supprimés** : un échec partiel (fichier utilisé par un autre programme) est signalé avec les éléments en cause et l'opération peut être relancée. Refus d'un dossier invalide (racine d'un disque).
  - Après suppression : message « Données réinitialisées » et bouton **Quitter KapSuivi** (retour au système sous Android via `SystemNavigator.pop`, `exit(0)` ailleurs) ; au relancement l'application repart de zéro (création du PIN), puis Paramètres, Importer une sauvegarde.
  - Le bouton n'apparaît que sous **Windows et Android** (`DonneesIllisiblesApp.reinitialisationDisponible`, `peutReinitialiser` injectable) et quand le dossier des données est connu (chemin renvoyé par `getApplicationSupportDirectory`) ; le chemin n'est affiché que sous Windows. Ailleurs (iOS), le texte indique de réinstaller l'application. Sous Android, le coffre est vidé avec les mêmes options que l'application (`encryptedSharedPreferences`, `resetOnError: false`).
  - **Essayé sous Windows** par l'utilisateur (3 décembre 2026) : clé introuvable et base endommagée provoquées à la main, bouton et suppression fonctionnent. **Reste à essayer sur la tablette Android** (coffre du système, retour au système après la suppression). Tests : `test/reinitialisation_donnees_test.dart`, `test/donnees_illisibles_app_test.dart`.

## Étape 2 — Mesure sur la tablette

- [x] 2.1 **Banc d'essai de la dérivation du PIN** sur la Galaxy Tab S5e SM-T720 (Snapdragon 670, Android 11 au mieux).
  - Mode release (`flutter run --release`), petit écran temporaire qui mesure et affiche les durées.
  - Candidats : PBKDF2-SHA256 **natif** Android (`javax.crypto`, via le canal déjà présent dans `MainActivity`) à 100 000, 600 000 et 1 000 000 d'itérations, et PBKDF2 en Dart pur en comparaison.
  - **Règle initiale** : garder le plus grand nombre d'itérations qui déverrouille en **1 seconde ou moins** sur la tablette, avec un minimum de 600 000 ; sinon revoir la décision avant l'étape 3. **Le minimum de 600 000 n'est pas tenable** (voir les résultats) : décision révisée le 3 décembre 2026, **250 000 itérations fixes** (≈ 1 s sur la tablette), avec le PIN à 8 chiffres.
  - Windows : `BCryptDeriveKeyPBKDF2` via `win32` (mesure PC déjà faite).
  - **Écrit, reste à lancer sur la tablette** (3 décembre 2026) :
    - `tool/bench_pbkdf2.dart` (point d'entrée séparé, sans effet sur l'application ni sur ses données) et `tool/bench_pbkdf2_logique.dart` (médiane et règle de décision, testées : `test/bench_pbkdf2_logique_test.dart`) ;
    - côté Android, `Pbkdf2Canal.kt` (canal `fr.kapsuivi/kdf`, `PBKDF2WithHmacSHA256`, calcul hors du fil de l'interface) branché dans `MainActivity` ; il servira de base à la dérivation de l'étape 3. L'APK de debug compile avec ce code ;
    - mesure : 100 000, 600 000, 1 000 000 et 2 000 000 itérations en natif (médiane de 3), Dart pur à 100 000 et 600 000 dans un isolate, vérification que le natif et le Dart donnent la même clé, puis le verdict de la règle ci-dessus.
    - **Commande** (tablette en mode développeur, débogage USB activé) : `flutter devices` puis `flutter run --release -t tool/bench_pbkdf2.dart -d <identifiant>`, bouton « Lancer le banc d'essai ». Le mode affiché doit être **RELEASE**. Recopier le résultat affiché (ou les lignes `BENCH` de la console) dans cette tâche.
  - **Résultat n° 1, SM-T720** (Android, `RP1A.200720.012.T720XXS3DWA1`, 8 processeurs, mode RELEASE, `SecretKeyFactory` = implémentation Java de BouncyCastle) : 100 000 itérations = 400 ms ; **600 000 = 2 332 ms** ; 1 000 000 = 3 894 ms ; 2 000 000 = 7 741 ms (médianes de 3, très stables). Soit environ 3,9 µs par itération (le PC Windows natif : 0,34 µs). **La règle n'est pas tenue** (600 000 itérations ne tiennent pas en 1 s). Le Dart pur n'a pas été relevé.
  - **Suite** : le banc d'essai compare maintenant deux implémentations natives qui donnent la même clé : `pbkdf2` (BouncyCastle, Java) et `pbkdf2Mac` (boucle PBKDF2 sur `Mac("HmacSHA256")`, qui s'appuie sur le fournisseur natif du système, donc sur les instructions SHA2 du processeur).
  - **Résultat n° 2, SM-T720** : `pbkdf2` (BouncyCastle) : 100 000 = 391 ms ; 600 000 = 2 326 ms ; 1 000 000 = 3 867 ms ; 2 000 000 = 7 735 ms. `pbkdf2Mac` (fournisseur `AndroidOpenSSL`) : 100 000 = 593 ms ; 600 000 = 3 674 ms ; 1 000 000 = 5 954 ms ; 2 000 000 = 11 929 ms. **Même clé** produite par les deux. `pbkdf2Mac` est **plus lente** (le coût des appels JNI à chaque itération dépasse le gain du calcul natif). **Aucune implémentation Java ne tient 600 000 itérations en 1 s sur cette tablette** ; le meilleur résultat est 2,3 s.
  - **Décision (3 décembre 2026)** : **250 000 itérations, fixes**, PBKDF2-HMAC-SHA256 par `SecretKeyFactory` sous Android (≈ 0,98 s sur la SM-T720 d'après 3,9 µs par itération) et `BCryptDeriveKeyPBKDF2` sous Windows (≈ 85 ms). Pas de calibration par appareil, pas de code C. La variante `pbkdf2Mac` a été retirée du code ; le banc d'essai (`tool/bench_pbkdf2.dart`) reste pour recontrôler la durée sur un autre appareil, avec les paliers 100 000, 250 000, 600 000 et 1 000 000.
  - **À contrôler** : la durée réelle de 250 000 itérations sur la tablette (non mesurée directement : extrapolée des mesures à 100 000 et 600 000, très linéaires) ; relancer le banc d'essai mis à jour.
  - **Honnêteté sur le niveau de protection** : PBKDF2 se calcule très vite sur carte graphique. Avec un PIN de 8 chiffres (10⁸ possibilités), un attaquant équipé et en possession de l'enveloppe la casserait en un temps de l'ordre de l'heure, que l'on soit à 250 000 ou à 600 000 itérations (ordre de grandeur non vérifié). La protection vient d'abord de la couche matérielle (Keystore, DPAPI) qui empêche d'obtenir l'enveloppe, puis de la longueur du secret.

## Étape 3 — Nouvelle version des clés

- [~] 3.1 **Enveloppe et stockage** *(code fait, reste la montée de version du plugin et le contournement `file_picker`)*
  - Clé maître de 256 bits générée aléatoirement, enveloppée par la clé dérivée du PIN (étape 2), chiffrée en ChaCha20-Poly1305.
  - Format versionné : `[version][identifiant de dérivation][itérations][sel 32 octets][nonce][clé chiffrée + tag]`, en-tête authentifié comme donnée associée, **somme de contrôle SHA-256 de l'enveloppe** gardée avec elle (hors partie chiffrée).
  - Le nombre d'itérations est **250 000** (fixe). Toute enveloppe qui en annonce **moins** est **refusée** à la lecture (pas de rétrogradation) ; une enveloppe qui en annonce plus est acceptée. Si une version future relève la valeur, l'enveloppe est réécrite au prochain démarrage à froid, une fois le PIN vérifié.
  - Enveloppe rangée dans `flutter_secure_storage` **à jour** ; retirer le contournement `file_picker` de `android/build.gradle.kts` (voir la spec `securite`, note sur `file_picker`). **Aucun** fichier de clé à nous.
  - `pin_hash` et `pin_salt` **supprimés**.
  - Vérifier le chiffrement de la couche matérielle du plugin (RSA-OAEP ou clé AES du Keystore) et le consigner ici.
  - *Fait* (3 décembre 2026) : `lib/core/security/enveloppe_cle.dart` (98 octets : version 1, dérivation 1, itérations, sel 32, nonce 12, clé chiffrée + étiquette ; en-tête de 38 octets authentifié ; plancher refusé sans dériver ; borne haute 2 000 000 contre une valeur falsifiée ; valeur rangée `<base64>:<SHA-256>` en **une seule écriture**, donc enveloppe et somme jamais séparées), `derivation_pin.dart` (canal natif Android `fr.kapsuivi/kdf` qui reçoit le PIN en **octets**, Dart pur en isolate ailleurs), `EncryptionService` (clé en mémoire, `creerCle`, `deverrouiller`, `changerPin`). `pin_hash`, `pin_salt` et `db_encryption_key` ne sont plus ni écrits ni lus. Défaut trouvé par les tests : `ChaCha20Poly1305` de pointycastle signale une étiquette fausse par une `ArgumentError` (pas `InvalidCipherTextException`), traitée comme un PIN erroné.
  - **Fait le 4 décembre 2026 (exception unique, décidée par l'utilisateur)** : `flutter_secure_storage` 9.2.4 vers **11.2.0** et `file_picker` 11.0.3 vers **13.3.2** (obligatoire : `flutter_secure_storage_windows` 4 exige `win32` 6, que `file_picker` 11 interdit). La version 11 ne lit pas le coffre de la version 9 (`encryptedSharedPreferences` retiré, algorithmes anciens supprimés) : **passage par le rituel avec perte du coffre** (export .ksbak, installation, « Réinitialiser les données », nouveau PIN, import, reconfirmation du pass). Code adapté : `encryptedSharedPreferences` retiré des 5 instances ; `file_picker` 13 (`pickFile`, `readAsByteStream`, `saveFile` qui exige les octets et écrit lui-même, retourne une `Uri`) dans `enregistrement_fichier.dart`, l'import de fonds, l'import .ksmodele, la restauration et l'export desktop (fichier vide créé par le sélecteur puis rempli en flux) ; contournement `file_picker` retiré de `android/build.gradle.kts`. **Reste à vérifier sur appareil** : Android (import/export, coffre) et Windows (build avec `win32` 6, ATL).
  - *Ancien « Reste »* : (1) monter `flutter_secure_storage` (9.2.4 vers 11.2.0, avec ses sous-paquets) et `file_picker` (11.0.3 vers 13.x, pour retirer le contournement de `android/build.gradle.kts`) : changements d'API à prévoir ; **le rituel ne se refera pas** : n'y passer que si la lecture sans perte de l'ancien coffre est démontrée (tests sur un coffre rempli en version 9, avec reprise), sinon rester sur la version 9 ; (2) **Windows** : la dérivation passe aujourd'hui par le **Dart pur** (environ 0,9 s pour 250 000 itérations sur le PC, mesuré à 2,3 s pour 600 000) ; la version native `BCryptDeriveKeyPBKDF2` (≈ 85 ms, dépendance `win32`) est une optimisation non faite ; (3) vérifier la couche matérielle du plugin (point ci-dessus).- [x] 3.2 **Vérification du PIN** *(fait, testé : `test/cles_pin_test.dart`, `test/auth_cles_test.dart`)*
  - **Démarrage à froid, changement de PIN, activation ou désactivation d'une option de sécurité** : dérivation native complète, déchiffrement authentifié de l'enveloppe (un échec = mauvais PIN), comparaison en temps constant.
  - **Déverrouillage à chaud et revalidation d'une opération sensible** (export, restauration, clé de sauvegarde) : vérificateur éphémère en mémoire (HMAC-SHA256 du PIN avec une clé aléatoire de session), jamais écrit sur le disque ni dans le secure storage, recalculé après un changement de PIN. Pas de mise en cache de la revalidation entre opérations.
  - Le blocage après 5 essais (persistant) borne les essais en ligne ; il ne protège pas contre une attaque hors ligne, seules la dérivation et la longueur du PIN le font.
  - **Changement de PIN atomique** : écrire la nouvelle enveloppe, la relire et la vérifier, puis remplacer l'ancienne. Jamais l'inverse.
  - **Trois états d'échec distincts** (aucun ne supprime ni ne remplace quoi que ce soit) :
    1. **PIN erroné** : la couche matérielle et la somme de contrôle sont bonnes, le déchiffrement authentifié échoue. Compte comme un essai ; l'utilisateur réessaie.
    2. **Clé inutilisable** : stockage vide ou en erreur, enveloppe absente, d'une version inconnue, tronquée, ou somme de contrôle fausse. Ne compte **pas** comme un essai. Écran « Données illisibles ».
    3. **Base illisible** : l'enveloppe s'est déchiffrée (le PIN est donc bon) mais SQLCipher refuse d'ouvrir la base (`SQLITE_NOTADB`) ou le fichier est vide ou tronqué. Ne compte **pas** comme un essai. Écran « Base endommagée » avec la même procédure de récupération. Une mauvaise clé et un fichier corrompu donnent la même erreur côté SQLCipher et ne peuvent pas être distingués ; la récupération est la même.
- [x] 3.3 **Ordre au lancement** *(fait)*
  - La base ne peut plus s'ouvrir avant le déverrouillage. `main.dart` (qui ouvre la base avant l'authentification), les migrations (`MigrationCheminsMedias`, `MigrationFormatMedias`) et l'écran de confirmation de restauration passent **après** la saisie du PIN.
  - `RestaurationService.reprendreAuLancement()` reste en tête : il ne touche qu'aux fichiers, sans clé.
  - **Conséquence pour la Phase 3 (synchronisation)** : un poste hub ne peut plus démarrer sans surveillance. Noté dans `.kiro/specs/synchronisation/requirements.md`.
- [x] 3.4 **Biométrie et PIN de 8 chiffres** *(fait)*
  - Biométrie acceptée **uniquement** quand la clé est déjà en mémoire ; PIN obligatoire au démarrage à froid.
  - **PIN de 8 chiffres** pour tous : `AppConstants.pinLength` passe à 8 (les écrans de création, de verrouillage et de revalidation l'utilisent déjà), et `AuthService.setupPin` doit être corrigé (expression `^\d{6}$` et message « 6 chiffres » écrits en dur). Valider automatiquement à 8 chiffres, vérifier l'affichage des 8 pastilles et les textes. Pas d'option à 6 chiffres.
  - Le PIN actuel n'est pas converti : le nouveau PIN est choisi pendant le rituel (étape 4).
  - Texte d'aide : ne pas réutiliser le PIN d'une carte bancaire.
  - *Fait* : `AppConstants.pinLength = 8`, `AuthService.pinValide` (8 chiffres ASCII exactement), texte d'aide à la création du PIN, biométrie refusée à froid (`authenticateWithBiometrics`) et bouton biométrique masqué tant que la clé n'est pas en mémoire (`LockScreen`).
- [x] 3.5 **Hygiène mémoire** *(fait dans la mesure du possible, limites ci-dessous)*
  - **Peu de copies de la clé** : un seul `Uint8List` tenu par un objet unique (`GestionnaireCles`). Supprimer les copies intermédiaires actuelles (`base64Decode`, `Uint8List.fromList`) et la chaîne hexadécimale de `PRAGMA key` conservée après l'ouverture (`_toHex` dans `openAppDatabase`), qu'une chaîne Dart ne permet pas d'effacer.
  - **Effacer les copies temporaires** après usage (`fill(0)`) : sortie de la dérivation, clé déchiffrée de l'enveloppe, tampons des médias lorsque c'est possible.
  - **Ne pas conserver le PIN** dans une `String` au-delà de la saisie : liste d'entiers effaçable, vidée après vérification (`LockScreen`, `PinSetupScreen`, `PinRevalidationForm`).
  - **Limite assumée** : le verrouillage à chaud masque l'interface mais la clé reste en mémoire (comme aujourd'hui). Il protège contre l'accès visuel et tactile, pas contre la lecture de la mémoire du processus.
  - *Fait* : `EncryptionService.cleMaitre` renvoie l'exemplaire unique, sans copie ; le PIN est saisi dans une `List<int>` vidée après chaque vérification (`LockScreen`, `PinSetupScreen`, `PinRevalidationForm`), puis passé en `Uint8List` effacé dans un `finally` ; sortie de dérivation et tampon de déchiffrement effacés ; la chaîne hexadécimale de `PRAGMA key` n'est plus conservée dans une variable de `openAppDatabase` (elle est reconstruite dans `setup` à chaque ouverture de connexion et ne peut pas être effacée : limite d'une `String` Dart). Les copies faites par `Isolate.run` et par le canal natif (côté Kotlin, effacées après le calcul) ne sont pas maîtrisables côté Dart.
- [x] 3.7 **Écran de changement de PIN** *(fait)* : Paramètres, Sécurité, « Changer le code PIN » ; `lib/features/auth/presentation/widgets/changer_pin_form.dart` (PIN actuel, nouveau, confirmation), `AuthService.changerPin` (compteur et blocage partagés, nouveau PIN de 8 chiffres et différent de l'ancien). Tests : `test/changer_pin_form_test.dart`, `test/auth_cles_test.dart`.
- [x] 3.6 **Tests** *(faits)*
  - Enveloppe refusée sous le plancher d'itérations ; enveloppe altérée ; mauvais PIN.
  - Un cas par état d'échec (dont : somme de contrôle fausse n'incrémente pas le compteur).
  - Changement de PIN interrompu à chaque étape.
  - Ouverture de la base seulement après déverrouillage.
  - Les `.ksbak` des fixtures restaurés avec le nouveau schéma de clés.
  - Mettre à jour les tests qui utilisent un PIN de 6 chiffres.
  - *Fait* : `test/enveloppe_cle_test.dart` (format, vecteurs PBKDF2 connus, plancher, altération de **chaque octet**, somme de contrôle), `test/cles_pin_test.dart` (création, démarrage à froid, vérificateur sans dérivation, états d'échec, changement de PIN interrompu à **chaque étape** avec les deux PIN essayés), `test/auth_cles_test.dart` (PIN de 8 chiffres, somme fausse = aucun essai compté, biométrie refusée à froid, base ouverte seulement après un PIN accepté, base illisible = `ErreurDemarrage`), `test/ouverture_base_illisible_test.dart` (clé verrouillée). Les tests existants utilisent `test/helpers_pin.dart` (1 000 itérations au lieu de 250 000). **Reste** : restaurer les `.ksbak` des fixtures (tâche T15 de la spec sauvegarde, non commencée) avec le nouveau schéma.

## Étape 4 — Passage à la nouvelle version

- [x] 4.1 **Essai préalable sur la tablette** *(fait, 3 décembre 2026)* : exporter avec les vraies données (l'export mobile garde le fichier en mémoire) et mesurer la durée d'une restauration.
- [x] 4.2 **Rituel de passage** *(fait sur la Galaxy Tab S5e SM-T720 par l'utilisateur ; déverrouillage ressenti aussi fluide, voire plus qu'avant, ce qui est cohérent avec le passage du Dart pur au natif ; durée réelle de 250 000 itérations toujours non mesurée)* (une seule fois, sur l'appareil réel)
  1. **Sur la version actuelle** : vérifier le pass, exporter un `.ksbak` (rapport **complet** : aucun média manquant ni illisible), copier le fichier **hors de l'appareil**, garder la fiche du pass.
  2. **Essai à blanc** : restaurer ce `.ksbak` sur un autre appareil (par exemple le PC Windows) pour prouver que fichier et pass sont bons.
  3. **Désinstaller** l'ancienne version (sous Windows, supprimer l'ancien dossier de données), installer la nouvelle.
  4. Choisir un **nouveau PIN de 8 chiffres**, puis Paramètres, Importer la sauvegarde.
  5. **Reconfirmer le pass.**
  - Ne sont **pas** dans la sauvegarde : le PIN, la biométrie, le thème, la confirmation du pass.
  - Installer la nouvelle version **par-dessus** l'ancienne sans sauvegarde : l'application affiche « Données illisibles » (base présente, aucune enveloppe de clé). Rien n'est supprimé tant que l'on n'appuie pas sur **Réinitialiser les données** ; l'ancienne clé reste dans le coffre, donc réinstaller l'ancienne version (même signature) redonne accès aux données pour faire l'export. **Ne pas appuyer sur Réinitialiser avant d'avoir un `.ksbak` vérifié.**
  - Une installation de développement (tablette ou PC d'essai) qui contient déjà des données de l'ancienne version est dans le même cas : exporter avant de lancer cette version, ou repartir de zéro.

## Étape 5 — Finalisation

- [ ] 5.1 **Documentation** : les documents ont été mis à jour à l'avance, avec la mention « décidé, non implémenté » pour ce qui n'existe pas encore (`.kiro/steering/security.md`, `tech.md`, `product.md`, `structure.md`, spec `synchronisation`, spec `sauvegarde-restauration`). Après le passage, retirer ces mentions et décrire l'état réel (PIN de 8 chiffres, enveloppe de la clé, démarrage à froid avec PIN).
- [x] 5.2 **Code devenu inutile** *(fait le 4 décembre 2026, après le rituel ; l'utilisateur refera un lot d'export/sauvegarde pour confirmer)* : retirer la lecture des formats `.enc` versions 0 et 1 (AES-GCM) et le code de migration associé (`MigrationFormatMedias`, `GestionnaireCles.anciennesClesMedias`), puisque la restauration a tout réécrit en version 2.
  - *Fait* : supprimés `migration_format_media.dart`, `migration_chemins_medias.dart` (et leurs tests), `ouverture_session.dart` ; `FormatEnc` ne lit que la version 2 (`chiffrer(clair, cle)`, `dechiffrer(donnees, cle)`, plus de `ResultatEnc` ni de clés multiples) ; `EncryptionService.encryptBytes/decryptBytes` (AES-GCM) retirés ; `GestionnaireCles` sans `anciennesClesMedias` ; `ExportService`/`RestaurationService` sans `chiffreur`, `cleMedias` au lieu de `clesMedias` ; `Recensement` sans `racineSupport` (un chemin absolu est une anomalie) ; `MediaService` refuse les chemins absolus (lecture, suppression) ; **migrations de schéma 1 à 5 retirées** de `AppDatabase` (`onUpgrade` lève `SchemaTropAncienException` sous la version 6) ; tests `sync_ready_migration_test` réduit aux repositories, `reparation_bilan_tag_liens_test` supprimé, `schema_v6_sauvegarde_test` vérifie le refus. 673 tests passent.

## Points à vérifier

- Durée de la dérivation sur la tablette (étape 2) : conditionne tout le reste.
- ~~Où pointe `dossierTemporaire`~~ : vérifié (tâche 1.3).
- ~~`uuid` et extension venant d'un fichier `.ksmodele` dans les chemins~~ : vérifié, faille réelle corrigée (tâche 1.4). Reste à contrôler la base actuelle (requête indiquée en 1.4).
- ~~Option `resetOnError` du plugin~~ : vérifié, `false` par défaut, désormais explicite (tâche 1.5).
- ~~Échec de l'ouverture de la base quand la clé existe mais ne l'ouvre pas~~ : vérifié, détecté à l'ouverture (tâche 1.7).
- Algorithme de la couche matérielle du plugin à jour (tâche 3.1).
- Export sur tablette avec les vraies données : mémoire et durée (tâche 4.1).

## Définition de « terminé »

Pour chaque tâche : `flutter analyze` propre, `flutter test` au vert, et un essai manuel sur tablette Android et sur Windows. La nouvelle version des clés exige en plus un test de restauration d'un `.ksbak` créé **avant** le passage, d'abord sur un autre appareil (essai à blanc), puis sur l'appareil réel.
