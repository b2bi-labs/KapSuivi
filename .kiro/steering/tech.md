# Stack technique & outillage

## Stack

| Composant | Choix | Notes |
|---|---|---|
| Framework | Flutter (Dart) | Android + iOS + Windows |
| Base de données | Drift + sqlite3 3.x (SQLCipher) | Base chiffrée AES-256 au repos |
| Moteur SQLite | sqlite3 ^3.0.0, variante SQLCipher via `hooks` | plus de sqlite3_flutter_libs / sqlcipher_flutter_libs |
| Stockage médias | Fichiers `.enc` chiffrés dans `media/` | sous le dossier **Application Support** (voir ci-dessous) ; exception : fonds de body chart **non chiffrés** dans `body_charts/` (`MediaService.saveUnencrypted`) |
| Chiffrement médias/export | ChaCha20-Poly1305 (PointyCastle), `.enc` version 2 (`FormatEnc`)  | via `MediaService.saveEncrypted/readDecrypted` |
| Clé maître | 256 bits aléatoire, **enveloppée par le PIN** (ChaCha20-Poly1305), enveloppe en secure storage | appliquée via `PRAGMA key` à l'ouverture, après la saisie du PIN ; voir `.kiro/specs/securite-cles/tasks.md` |
| Stockage clés | flutter_secure_storage ^11.2 | Keystore Android / DPAPI Windows / Keychain iOS ; sans `encryptedSharedPreferences` (retiré en v11). `file_picker` ^13 : `saveFile` exige les octets et écrit lui-même, `pickFile` renvoie un `PlatformFile` (lire par `readAsByteStream`, le chemin peut manquer) |
| Auth | PIN 8 chiffres + biométrie (à chaud seulement) | local_auth ; PBKDF2-HMAC-SHA256 250 000 itérations : natif Android (`SecretKeyFactory`, canal `fr.kapsuivi/kdf`), Dart pur en isolate ailleurs ; PIN obligatoire au démarrage à froid |
| State management | Riverpod | Providers + StreamProviders réactifs |
| Navigation | go_router | ShellRoute + guards auth |
| PDF | pdf + printing | généré en mémoire, enregistré via `file_picker` (`saveFile`) |
| Fichiers | file_picker | import (fonds, modèles) / enregistrement des PDF générés et des exports |
| Partage | (aucun paquet) | `share_plus` retiré (S4). Données patient : **jamais** partagées ; PDF de bilan enregistré par sélecteur de fichier, envoi via MSSanté |
| Médias | image_picker | Vidéos max ~15 s ; `video_compress` retiré (S4), à réintroduire avec la capture vidéo (7.4b), non supporté sous Windows |
| Sauvegarde `.ksbak` | pointycastle (ChaCha20-Poly1305 + HKDF), barcode, mobile_scanner, flutter_local_notifications | Flux chiffré indépendant de la clé de l'appareil ; QR du pass dessiné avec `barcode` ; scan Android/iOS seulement ; notifications de progression (service `dataSync` Android, toast Windows). Spec : `.kiro/specs/sauvegarde-restauration/` |
| Signature | signature | Capture de tracé tactile/souris (Dart pur, Windows + Android) |
| i18n | flutter_localizations + ARB | FR par défaut, EN préparé |
| Multi-utilisateur + sync locale | À implémenter (Phase 3) | multi-utilisateur prioritaire sur Windows ; mDNS + TLS mutuel envisagé |

## Emplacement du stockage local

- **Base de données** et **médias** sont stockés dans le dossier **Application Support** (`getApplicationSupportDirectory`), privé et non synchronisé.
- **Ne pas utiliser `getApplicationDocumentsDirectory`** : sur Windows il pointe vers `Documents`, dossier visible et potentiellement synchronisé (OneDrive) — inadapté à des données de santé.
- La DB est passée dans `openAppDatabase` via `DriftNativeOptions(databaseDirectory: getApplicationSupportDirectory)` ; les médias via `MediaService._mediaFile`.

## Règles d'outillage

> **Ne JAMAIS appeler `dart` directement.** Toujours passer par `flutter` :
> `flutter pub get`, `flutter pub run <outil>`, `flutter test`, etc.
> `dart run` ne voit pas le SDK Flutter dans ce projet et échoue avec
> « flutter_test from sdk which doesn't exist ».

> **build_runner** fonctionne avec drift 2.34 + drift_dev 2.34 + analyzer 8.13
> (support du dot-shorthand Dart 3.13). Génération :
> ```
> flutter pub run build_runner build --delete-conflicting-outputs
> ```
> `app_database.g.dart` est **généré automatiquement** — ne pas l'éditer à la main.
> Erreur `build_runner_core introuvable` après changement de versions :
> supprimer `.dart_tool/` puis `flutter pub get`.
> Les getters métier (`nomComplet`, `initiales`, `estActif`) sont dans des
> **extensions** au bas de `app_database.dart` (hors du `.g.dart` régénéré).

## Plateformes cibles

- **Prioritaire** : tablette Android (portrait + paysage)
- **Secondaire** : smartphone Android, iOS, Windows

### Android
- `compileSdk = 37` (SDK Platform 37 à installer), `targetSdk = 36`, `minSdk = 26` (Android 8.0+) ; desugaring des bibliothèques Java activé (`flutter_local_notifications`)
- NDK 28.2.13676358 (code natif SQLite/SQLCipher)

### Windows
- **Prérequis build** : le composant **C++ ATL** de Visual Studio Build Tools est requis (`flutter_secure_storage_windows` inclut `atlstr.h`). Sans lui, le build échoue sur `error C1083: 'atlstr.h'`. L'ajouter via Visual Studio Installer → composant « C++ ATL ».
- **SQLCipher** compile et s'ouvre correctement sur Windows (DB chiffrée fonctionnelle).
- **Limitations plugins desktop** :
  - `image_picker` : **pas de caméra native**. `ImageSource.camera` se comporte comme un sélecteur de fichiers. `MediaService` masque donc « Prendre une photo » sur desktop et force la galerie (voir `design.md`).
  - `local_auth` : s'appuie sur Windows Hello ; indisponible si Hello n'est pas configuré (le PIN reste le fallback).
  - `video_compress` : **aucun support Windows**. À conditionner par plateforme avant toute utilisation (Phase 2a, capture vidéo de bilans), sinon risque de casse build/runtime.

### Layout responsive (shell)
- Tablette (≥ 600 px) : NavigationRail latéral + contenu
- Smartphone (< 600 px) : NavigationBar bas + navigation en pile

## Décisions techniques notables

| Décision | Raison |
|---|---|
| Drift plutôt qu'Isar | Isar 3.x incompatible avec analyzer récent (Dart 3.13+) |
| drift 2.34 + analyzer 8.13 | Débloque build_runner (dot-shorthand) ; getters métier en extensions |
| compileSdk 37 sur tous les sous-projets | `flutter_local_notifications` 23 et `androidx.core` 1.19 exigent l'API 37 ; `targetSdk` reste 36 |
| SQLCipher via hooks (sqlite3 3.x) | Chiffrement DB sans libs dédiées (devenues inutiles/EOL) |
| NDK 28.2.13676358 | Code natif SQLite/SQLCipher |
| Touches mortes du clavier physique Android composées côté natif | Le moteur Flutter insère `(char) getUnicodeChar()` pour une touche physique : le drapeau « accent combinant » est perdu et ^ / ¨ s'insèrent seuls avant la lettre. `MainActivity.dispatchKeyEvent` + `ComposeurTouchesMortes.kt` mémorisent l'accent, le combinent (`KeyCharacterMap.getDeadChar`) puis l'envoient par le canal `fr.kapsuivi/clavier` ; `core/utils/touches_mortes_android.dart` l'écrit dans le champ actif (`userUpdateTextEditingValue`). À retirer si le moteur corrige le défaut. Clavier physique uniquement (clavier à l'écran inchangé) |

