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
| F4 | `flutter_secure_storage` 9.2.4 repose sur `EncryptedSharedPreferences` (androidx security-crypto, déprécié) ; la v11 supprime la migration depuis la v9 (perte silencieuse). Il stocke la clé de la base. | Élevé | S3, spec `securite-cles` |
| F5 | `getOrCreateDbKey()` génère une clé neuve quand la lecture renvoie `null`, même si une base chiffrée existe. | Élevé | S3 |
| F6 | Android : `allowBackup` non défini (actif par défaut), pas de `FLAG_SECURE`. | Élevé | S2 |
| F7 | Clé de la base non protégée par le PIN ; hash du PIN en PBKDF2 100 000 itérations ; même clé pour la base et les médias. | Moyen | spec `securite-cles` (la séparation des clés est abandonnée) |
| F8 | 14 dépendances directes jamais importées (surface native et réseau inutile). | Moyen | S4 |
| F9 | `sqlite3` 3.5.2 (SQLCipher 4.18.0) : CVE-2026-11824 / 11822 (FTS5, corrigées en SQLite 3.53.2), CVE-2026-51936 (`sqlcipher_export`, corrigée en SQLCipher 4.15.0) : probablement non exploitables ici ; mise à jour recommandée. | Faible | S5 |
| F10 | Kotlin Gradle plugin 2.4.0 : CVE-2026-53914 (désérialisation du cache de build), corrigée en 2.4.20. N'agit que si le cache de build Gradle est partagé avec des écrivains non fiables. | Faible | S12 |
| F11 | Fichiers temporaires vidéo déchiffrés en clair : suppression dans un `finally`, mais un plantage les laisse sur le disque. | Faible | S8 |
| F12 | Paquets `sqlite3_flutter_libs` et `sqlcipher_flutter_libs` marqués `+eol`, tirés par `drift_flutter` 0.3.1. | Faible | S5 |
| F13 | Niveau de correctif Android : KEV Android Framework CVE-2025-48595 (Android 14 à 16) et CVE-2026-0145 (KeyMint). La confiance dans le Keystore dépend du correctif du système. | Information | S13 |

Rien d'exploitable trouvé non plus dans `image_picker_android` 0.8.13+25 (CVE-2024-54462 corrigée en 0.8.12+18), `pub` (CVE-2026-27704 corrigée en Flutter 3.41) et Skia (CVE-2026-3909, KEV, corrigée avant Flutter 3.47).

## Ordre

Les tâches S1 à S8 ne modifient ni le format des données ni le stockage des clés : elles peuvent être faites avant la sauvegarde. La phase C (spec `securite-cles`) modifie le stockage des clés : elle passe **après** la livraison de l'export et de la restauration (`sauvegarde-restauration`, Requirement 16), sans migration sur place (voir la phase C).

| Phase | Tâches | Condition |
|---|---|---|
| A. Préalables sans risque pour les données | S1, S2, S3, S4, S5, S6, S7, S8 | aucune |
| B. Sauvegarde et restauration | tâches de la spec `sauvegarde-restauration` (dont `GestionnaireCles`, fixtures `.ksbak`) | A faite pour S3 |
| C. Nouvelle version des clés (sans migration sur place) | spec `securite-cles` (étapes 1 à 5) | B livrée ; mesure sur la tablette avant la livraison ; export et restauration essayés sur l'appareil avant le passage |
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

## Phase C — Nouvelle version des clés

> **Transférée dans `.kiro/specs/securite-cles/tasks.md`** (revue critique de décembre 2026). Cette phase remplace les anciennes tâches S9 (migration de `flutter_secure_storage`), S10 (enveloppement de la clé par le PIN) et S11 (séparation des clés base et médias).
>
> Principe retenu : **aucune migration sur place**. Une sauvegarde `.ksbak` est restaurée sur installation propre, ce qui génère de nouvelles clés (rituel manuel unique, l'application n'étant exploitée que sur un seul appareil). PIN de 8 chiffres, clé maître enveloppée par le PIN (PBKDF2 natif, 250 000 itérations fixes), plus de hash du PIN, biométrie seulement à chaud, PIN obligatoire au démarrage à froid. Les tâches S7 et S16 restent dans cette spec et sont reprises dans l'étape 1 de la nouvelle.
>
> **Abandonnée** : S11 (sous-clés HKDF, `.enc` version 3).

## Phase D — Veille continue

- [x] **S12. Mettre à jour Kotlin Gradle plugin à ≥ 2.4.20** (F10), et ne pas partager de cache de build Gradle avec des écrivains non fiables (`org.gradle.caching`).
- [ ] **S13. Informer sur le correctif de sécurité Android** (F13) *(allégée : simple information dans les Paramètres, sans alerte ; l'utilisateur ne peut pas corriger un système en fin de vie. La Galaxy Tab S5e SM-T720 a reçu Android 11 comme dernière version ; la date de son dernier correctif n'est pas vérifiée)*
  - Lire le niveau de correctif (`device_info_plus`, déjà prévu dans la spec de sauvegarde) et afficher un avertissement non bloquant au-delà de 6 mois.
- [ ] **S14. Obfuscation et symboles** *(hygiène de release, à ranger dans la checklist de build ; ce n'est pas un contrôle de sécurité)* : construire la release avec `--obfuscate --split-debug-info=<dossier hors dépôt>`, conserver les symboles hors dépôt.

## Définition de « terminé »

Pour chaque tâche : `flutter analyze` propre, `flutter test` au vert, et pour les phases A à C un essai manuel sur tablette Android et sur Windows. La spec `securite-cles` exige en plus un test de restauration d'un `.ksbak` créé **avant** le passage à la nouvelle version des clés, d'abord sur un autre appareil (essai à blanc), puis sur l'appareil réel.

## Suites de la phase A (constatées à l'exécution)

- **S3, reste à faire** : l'écran « Données illisibles » (`DonneesIllisiblesApp`) explique la situation mais ne propose pas encore la restauration d'un `.ksbak` ; le branchement direct de la restauration n'est plus prévu (la réinstallation suivie d'un import donne le même résultat) ; seul le texte de l'écran est à corriger, voir l'étape 1 de `securite-cles`.
- **S5** : `drift_flutter` 0.3.1 est la dernière version et tire toujours `sqlite3_flutter_libs` et `sqlcipher_flutter_libs` (`+eol`). Ces deux paquets ne contiennent que du Dart vide (aucun code natif) : ils restent dans le lockfile sans effet avec `sqlite3` 3.x. Test `test/sqlcipher_actif_test.dart` : SQLCipher actif avec `sqlite3` 3.9.2.
- **S6** : `file_picker` est contraint à `>=11.0.3 <13.3.3`. La version 11.0.2 corrige la traversée de chemin (CVE-2026-38093) ; 13.3.3 et plus exigent `win32` 6, incompatible avec `flutter_secure_storage_windows` 3.1.2 (donc avec la nouvelle version des clés, spec `securite-cles`). `android/build.gradle.kts` contient un contournement (plugin Kotlin appliqué à `file_picker`, cible JVM 17) parce que le projet garde `android.builtInKotlin=false`. À retirer avec la nouvelle version des clés (`securite-cles`), en passant à `file_picker` 12 ou plus. Tant qu'il existe, Flutter affiche l'avertissement « plugins that apply KGP : file_picker ».
- [x] **S15. Gradle ≥ 9.5.0 et AGP ≥ 9.3.1** : fait (Gradle 9.5.0, AGP 9.3.1). L'APK debug compile sans les avertissements de support de Flutter. Restent l'avertissement KGP de `file_picker` (voir S6) et des avertissements Java « source/target 8 obsolète », émis par le code de plugins tiers.
- [x] **S16. Vérifier libpng du moteur** (≥ 1.6.56) sur Flutter 3.50.1 et suivre l'issue Flutter #190987 si besoin. *Fait (étape 1 de `securite-cles`, tâche 1.2) : le moteur de Flutter 3.50.1 embarque libpng 1.6.58, d'après le `DEPS` du tag et le `png.h` du commit épinglé.*
- [ ] **S17. Migrer `material.dart`** vers `material_ui` et `cupertino_ui` : 116 avis de dépréciation avec Flutter 3.50 (aucune erreur). Hors sécurité, noté pour mémoire.
- **Constat de performance (sauvegarde, T6)** : l'AES-GCM de `pointycastle` déchiffre à environ 0,8 Mo/s (JIT). Les médias passent donc en ChaCha20-Poly1305 (`.enc` version 2, 35 Mo/s). Ce n'est pas une faille, mais cela conditionne la durée d'une sauvegarde et d'une restauration. À remesurer sur tablette en release (AOT).
