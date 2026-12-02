# Sécurité — Plan de tâches

> Issu de l'audit des dépendances et de la stack (décembre 2026). Références :
> - Sauvegarde et restauration : `.kiro/specs/sauvegarde-restauration/` (Requirement 16, design §14)
> - Règles : `.kiro/steering/security.md`, `.kiro/steering/tech.md`
>
> Les chemins de code sont relatifs à `kapsuivi/`. Les versions et CVE sont celles relevées lors de l'audit ; les revérifier à l'exécution de chaque tâche.

## Résultats de l'audit

Aucune CVE critique ni KEV n'est exploitable directement dans la configuration actuelle. Points à traiter :

| Réf. | Constat | Gravité | Tâche |
|---|---|---|---|
| F1 | Flutter 3.47.7 / Dart 3.13.5 : GHSA-frr6-h895-5pxp (TLS, certificats intermédiaires eMudhra compromis), corrigée dans Flutter 3.47.8 et Dart 3.13.7. Sans effet aujourd'hui (aucun réseau), mais la synchronisation (Phase 3) utilisera `dart:io`. | Moyen | S1 |
| F2 | Moteur Flutter : libpng 1.6.54 signalée dans Flutter 3.44.8 (CVE-2026-25646, CVE-2026-33636 sur ARM/Neon, CVE-2026-33416, corrigées en libpng 1.6.56). Version embarquée par 3.47.7 non vérifiée. L'app décode des PNG choisis par l'utilisateur (galerie, avatars, fonds). | Moyen | S1 |
| F3 | `file_picker` 8.3.7 : CVE-2026-38093, traversée de chemin Android (toutes versions jusqu'à 10.3.10 ; version corrigée non confirmée). | Élevé | S6 |
| F4 | `flutter_secure_storage` 9.2.4 repose sur `EncryptedSharedPreferences` (androidx security-crypto, déprécié) ; la v11 supprime la migration depuis la v9 (perte silencieuse). Il stocke la clé de la base. | Élevé | S3, S9 |
| F5 | `getOrCreateDbKey()` génère une clé neuve quand la lecture renvoie `null`, même si une base chiffrée existe. | Élevé | S3 |
| F6 | Android : `allowBackup` non défini (actif par défaut), pas de `FLAG_SECURE`. | Élevé | S2 |
| F7 | Clé de la base non protégée par le PIN ; hash du PIN en PBKDF2 100 000 itérations ; même clé pour la base et les médias. | Moyen | S10, S11 |
| F8 | 14 dépendances directes jamais importées (surface native et réseau inutile). | Moyen | S4 |
| F9 | `sqlite3` 3.5.2 (SQLCipher 4.18.0) : CVE-2026-11824 / 11822 (FTS5, corrigées en SQLite 3.53.2), CVE-2026-51936 (`sqlcipher_export`, corrigée en SQLCipher 4.15.0) : probablement non exploitables ici ; mise à jour recommandée. | Faible | S5 |
| F10 | Kotlin Gradle plugin 2.4.0 : CVE-2026-53914 (désérialisation du cache de build), corrigée en 2.4.20. N'agit que si le cache de build Gradle est partagé avec des écrivains non fiables. | Faible | S12 |
| F11 | Fichiers temporaires vidéo déchiffrés en clair : suppression dans un `finally`, mais un plantage les laisse sur le disque. | Faible | S8 |
| F12 | Paquets `sqlite3_flutter_libs` et `sqlcipher_flutter_libs` marqués `+eol`, tirés par `drift_flutter` 0.3.1. | Faible | S5 |
| F13 | Niveau de correctif Android : KEV Android Framework CVE-2025-48595 (Android 14 à 16) et CVE-2026-0145 (KeyMint). La confiance dans le Keystore dépend du correctif du système. | Information | S13 |

Rien d'exploitable trouvé non plus dans `image_picker_android` 0.8.13+25 (CVE-2024-54462 corrigée en 0.8.12+18), `pub` (CVE-2026-27704 corrigée en Flutter 3.41) et Skia (CVE-2026-3909, KEV, corrigée avant Flutter 3.47).

## Ordre

Les tâches S1 à S8 ne modifient ni le format des données ni le stockage des clés : elles peuvent être faites avant la sauvegarde. S9 à S11 modifient les clés ou les formats : elles passent **après** la livraison de l'export et de la restauration (`sauvegarde-restauration`, Requirement 16).

| Phase | Tâches | Condition |
|---|---|---|
| A. Préalables sans risque pour les données | S1, S2, S3, S4, S5, S6, S7, S8 | aucune |
| B. Sauvegarde et restauration | tâches de la spec `sauvegarde-restauration` (dont `GestionnaireCles`, fixtures `.ksbak`) | A faite pour S3 |
| C. Migrations de clés et de formats | S9, S10, S11 | B livrée, restauration testée sur installation vierge |
| D. Veille | S12, S13, S14 | continue |

## Phase A — Préalables

- [x] **S1. Mettre à jour Flutter et Dart** (F1, F2) *(fait : Flutter 3.50.1, Dart 3.14.0, AGP 9.3.1, Gradle 9.5.0, Kotlin 2.4.20 ; libpng non vérifié, voir S16)*
  - Flutter ≥ 3.47.8 et Dart ≥ 3.13.7. Mettre `environment: sdk: ^3.13.7` dans `pubspec.yaml`.
  - Vérifier la version de libpng du moteur (≥ 1.6.56) après mise à jour ; sinon suivre l'issue Flutter #190987.
  - `flutter pub get`, `flutter analyze`, `flutter test`, construire Android et Windows.
- [x] **S2. Durcir le manifeste Android** (F6)
  - `android:allowBackup="false"`, `android:fullBackupContent="false"`, `android:dataExtractionRules="@xml/data_extraction_rules"` (exclure `cloud-backup` et `device-transfer`).
  - `FLAG_SECURE` dans `MainActivity` (captures d'écran et aperçu des applications récentes).
  - Vérifier au passage que la release n'a pas `INTERNET` (c'est le cas : seuls debug et profile l'ont).
- [x] **S3. Échouer plutôt que régénérer la clé** (F5)
  - `EncryptionService.getOrCreateDbKey()` : ne créer une clé que si aucun fichier de base n'existe. Sinon lever une erreur dédiée et afficher « Données illisibles » sans rien supprimer.
  - Prérequis de `GestionnaireCles.etat() == absente` (spec `sauvegarde-restauration`, design §14.5).
  - Test : base présente + clé absente → l'app n'écrit aucune clé et ne modifie pas la base.
- [x] **S4. Retirer les dépendances inutilisées** (F8)
  - Vérifier par recherche qu'elles ne sont importées nulle part, puis `flutter pub remove` : `cached_network_image`, `google_fonts`, `open_filex`, `share_plus`, `permission_handler`, `logger`, `video_compress`, `equatable`, `freezed_annotation`, `json_annotation`, `crypto`.
  - `printing` : à garder seulement si la fiche de pass l'exige (voir design de la sauvegarde, §12) ; à confirmer à ce moment.
  - `cupertino_icons` : vérifier l'usage de `CupertinoIcons` avant retrait.
  - Réintroduire `video_compress` quand la capture vidéo (7.4b) sera faite, avec un test par plateforme (non supporté sous Windows).
  - Contrôler que `GeneratedPluginRegistrant` ne référence plus ces plugins et que l'app démarre sur Android et Windows.
- [x] **S5. Mettre à jour `sqlite3` et `drift`** (F9, F12)
  - `sqlite3` 3.9.2 ou plus récent, `drift` 2.35.4, `drift_flutter` récent (pour retirer les paquets `+eol`).
  - Vérifier qu'une base créée avec 3.5.2 s'ouvre sans changement (SQLCipher 4.18 vers 4.20), et que la clé brute `x'…'` fonctionne.
  - Régénérer avec `flutter pub run build_runner build --delete-conflicting-outputs`.
- [x] **S6. Mettre à jour `file_picker`** (F3)
  - Aller à la dernière version (13.x au moment de l'audit) et lire la note de migration (paquets de plateforme séparés).
  - Retester : import de fonds, import de modèles, `saveFile` du PDF de bilan, signature importée.
  - Pour Android, ne conserver aucun fichier du cache du sélecteur après lecture.
- [ ] **S7. Outiller la veille** (aucune CVE ne doit rester inaperçue)
  - Ajouter `osv-scanner --lockfile kapsuivi/pubspec.lock` (CI ou script manuel) et un contrôle mensuel de `flutter pub outdated`.
  - Ajouter un rappel pour consulter le catalogue KEV de la CISA.
- [x] **S8. Nettoyer les fichiers temporaires en clair** (F11)
  - Au démarrage, supprimer les `media_*` du dossier temporaire (en plus des `.tmp` du Requirement 10.6 de la sauvegarde).
  - Test : un fichier `media_*` laissé par un plantage est supprimé au lancement suivant.

## Phase C — Migrations de clés et de formats

> Ces tâches suivent le Requirement 16 de la spec `sauvegarde-restauration` : aucune ne démarre tant qu'une restauration est en attente, chacune est précédée d'une proposition de sauvegarde, non destructive et reprenable.

- [ ] **S9. Migrer `flutter_secure_storage`** (F4)
  - Passage par étapes (9, puis 10, puis 11), jamais directement de 9 à 11 (issue #1235 du dépôt du paquet).
  - À chaque étape : relire la clé de la base avant et après, comparer, ouvrir la base ; en cas d'écart, rester sur l'ancienne version et conserver l'ancienne copie.
  - Tester sur une vraie base et une vraie installation Android, pas seulement en test unitaire.
  - Dépend de : S3, sauvegarde livrée, fixtures `.ksbak` (design §14.6).
- [ ] **S10. Enrouler la clé de la base par le PIN** (F7)
  - Chiffrer la clé de la base avec une clé dérivée du PIN : Argon2id, ou PBKDF2-SHA256 d'au moins 600 000 itérations. Garder le hash de vérification séparé.
  - Proposer une phrase de passe alphanumérique, au moins sous Windows (secure storage DPAPI, lisible par tout processus de la session).
  - Sous Android : clé Keystore liée à la biométrie pour le déverrouillage biométrique.
  - Le changement de PIN réenveloppe la clé sans toucher à la base. La restauration conserve le PIN (Requirement 4.4 de la sauvegarde).
- [ ] **S11. Séparer les clés base et médias** (F7)
  - Dériver deux sous-clés par HKDF-SHA256 depuis la clé maître, via `GestionnaireCles` (`clePourBase`, `clePourMedias`).
  - Nouveau format `.enc` (**version 3**, la version 2 en ChaCha20-Poly1305 existe déjà depuis T6 de la sauvegarde) ; migration des médias selon le design de la sauvegarde, §14.2 et §14.4. La migration tourne déjà dans un isolate et sait lire plusieurs clés.
  - Test d'interruption à chaque étape (sauvegarde, design §14.6).
  - Sauvegarde automatique recommandée avant démarrage.

## Phase D — Veille continue

- [x] **S12. Mettre à jour Kotlin Gradle plugin à ≥ 2.4.20** (F10), et ne pas partager de cache de build Gradle avec des écrivains non fiables (`org.gradle.caching`).
- [ ] **S13. Avertir sur le correctif de sécurité Android trop ancien** (F13)
  - Lire le niveau de correctif (`device_info_plus`, déjà prévu dans la spec de sauvegarde) et afficher un avertissement non bloquant au-delà de 6 mois.
- [ ] **S14. Obfuscation et symboles** : construire la release avec `--obfuscate --split-debug-info=<dossier hors dépôt>`, conserver les symboles hors dépôt.

## Définition de « terminé »

Pour chaque tâche : `flutter analyze` propre, `flutter test` au vert, et pour les phases A à C un essai manuel sur tablette Android et sur Windows. Les tâches S9 à S11 exigent en plus un test de restauration d'un `.ksbak` créé **avant** la migration.

## Suites de la phase A (constatées à l'exécution)

- **S3, reste à faire** : l'écran « Données illisibles » (`DonneesIllisiblesApp`) explique la situation mais ne propose pas encore la restauration d'un `.ksbak` ; elle viendra avec la spec `sauvegarde-restauration` (Requirement 16.7).
- **S5** : `drift_flutter` 0.3.1 est la dernière version et tire toujours `sqlite3_flutter_libs` et `sqlcipher_flutter_libs` (`+eol`). Ces deux paquets ne contiennent que du Dart vide (aucun code natif) : ils restent dans le lockfile sans effet avec `sqlite3` 3.x. Test `test/sqlcipher_actif_test.dart` : SQLCipher actif avec `sqlite3` 3.9.2.
- **S6** : `file_picker` est contraint à `>=11.0.3 <13.3.3`. La version 11.0.2 corrige la traversée de chemin (CVE-2026-38093) ; 13.3.3 et plus exigent `win32` 6, incompatible avec `flutter_secure_storage_windows` 3.1.2 (donc avec S9). `android/build.gradle.kts` contient un contournement (plugin Kotlin appliqué à `file_picker`, cible JVM 17) parce que le projet garde `android.builtInKotlin=false`. À retirer après S9, en passant à `file_picker` 12 ou plus. Tant qu'il existe, Flutter affiche l'avertissement « plugins that apply KGP : file_picker ».
- [x] **S15. Gradle ≥ 9.5.0 et AGP ≥ 9.3.1** : fait (Gradle 9.5.0, AGP 9.3.1). L'APK debug compile sans les avertissements de support de Flutter. Restent l'avertissement KGP de `file_picker` (voir S6) et des avertissements Java « source/target 8 obsolète », émis par le code de plugins tiers.
- [ ] **S16. Vérifier libpng du moteur** (≥ 1.6.56) sur Flutter 3.50.1 et suivre l'issue Flutter #190987 si besoin.
- [ ] **S17. Migrer `material.dart`** vers `material_ui` et `cupertino_ui` : 116 avis de dépréciation avec Flutter 3.50 (aucune erreur). Hors sécurité, noté pour mémoire.
- **Constat de performance (sauvegarde, T6)** : l'AES-GCM de `pointycastle` déchiffre à environ 0,8 Mo/s (JIT). Les médias passent donc en ChaCha20-Poly1305 (`.enc` version 2, 35 Mo/s). Ce n'est pas une faille, mais cela conditionne la durée d'une sauvegarde et d'une restauration. À remesurer sur tablette en release (AOT).
