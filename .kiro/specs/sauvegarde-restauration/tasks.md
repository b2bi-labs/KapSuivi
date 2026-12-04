# Sauvegarde et restauration — Plan de tâches

> Références : `requirements.md` et `design.md` de cette spec ; plan sécurité
> `.kiro/specs/securite/tasks.md`. Chemins de code relatifs à `kapsuivi/`.
> Chaque tâche se termine par `flutter analyze` propre et des tests au vert.

## Constats avant de coder

- **Chemins de médias absolus en base.** `MediaService.saveEncrypted` renvoie un
  chemin **absolu**, stocké tel quel dans `patients.avatarPath`,
  `praticiens.signaturePath` et `fonds_body_chart.imagePath`. Une sauvegarde
  restaurée sur un autre appareil (autre dossier Application Support, autre
  plateforme) ne retrouverait aucun média. La migration en chemins relatifs
  (Requirement 15.2 et 15.3, tâche T5) est un **prérequis** de l'export.
- **Format du flux chiffré (P2) : décidé.** `pointycastle` (construction STREAM,
  ChaCha20-Poly1305, HKDF-SHA256), sans dépendance native. libsodium est 5 fois plus
  rapide mais sa compilation Android depuis Windows exige `bash` Git/MSYS2 et GNU
  `make`, absents ici. Détail et mesures : design §11.

## Ordre

| # | Tâche | Dépend de | Requirements |
|---|---|---|---|
| T1 | `GestionnaireCles` (point d'accès unique aux clés) | S3 | R16.2, design §14.1 |
| T2 | Schéma 6 : `pass_sauvegarde`, `instance` | — | R15.1 |
| T3 | `PassSauvegarde` + `PassRepository` | T2 | R1, R3.3 |
| T4 | Prototype P1 (`sqlcipher_export`) | T2 | design §11 |
| T5 | Chemins de médias relatifs + migration | — | R15.2, R15.3 |
| T6 | Format `.enc` versionné + lecture à double clé | T1 | R16.5, design §14.2 |
| T7 | Prototype P2 + décision crypto du flux | — | design §3, §11 |
| T8 | `Recensement` + test d'exhaustivité | T5 | R6, design §4 |
| T9 | `FormatKsbak` (écriture, lecture, rejets) | T7 | R7, design §3 |
| T10 | `ExportService` | T3, T4, T6, T8, T9 | R5, R7, design §5 |
| T11 | `MarqueurOperation` + `RestaurationService` | T3, T4, T6, T9 | R8, R9, R10, design §6, §7 |
| T12 | Contrôleur d'opération + écrans + revalidation du PIN | T10, T11 | R4, R5, R9, R13 |
| T13 | Fiche de pass (PDF + QR) et scan du pass (P4) | T3 | R2, R12 |
| T14 | Notifications de progression (P5, P6) | T12 | R11 |
| T15 | Fixtures `.ksbak` et tests de compatibilité | T10, T11 | R16.8, design §14.6 |
| T16 | Amender la spec `synchronisation` | — | Dépendances |
| T17 | Mettre à jour les steering (`product`, `structure`, `security`) | tout | — |

## Statut

- [x] **T1. `GestionnaireCles`** — `lib/core/security/gestionnaire_cles.dart`.
  `clePourBase()` (autrefois `clePourBase({baseExistante})`) et `clePourMedias()` ; la base et `MediaService`
  l'utilisent. Aujourd'hui les deux clés sont identiques ; la séparation par HKDF
  (abandonnée en décembre 2026, voir `.kiro/specs/securite-cles/tasks.md`) aurait pu se faire dans cette seule classe.
- [x] **T2. Schéma 6** — tables `PassSauvegardes` (`pass_sauvegarde`, singleton) et
  `Instances` (`instance`, singleton, `instanceId` = identité stable) dans
  `lib/features/sauvegarde/data/models/pass_sauvegarde_table.dart`. `schemaVersion`
  passe à 6 ; la ligne `instance` est créée à la création et à la migration ; aucun
  pass n'est créé (R15.4). Test : `test/schema_v6_sauvegarde_test.dart`.
- [x] **T3. Pass** — `PassSauvegarde` (Dart pur : 16 octets, Crockford Base32,
  somme de contrôle SHA-256, saisie tolérante, forme canonique) et `PassRepository`
  (génération au premier besoin, régénération, remplacement par un pass restauré,
  état « vérifié » local lié à l'`uuid`). Tests : `test/pass_sauvegarde_test.dart`,
  `test/pass_repository_test.dart`.
- [x] **T4. Prototype P1** — `test/p1_sqlcipher_export_test.dart` : copie en clair
  par `ATTACH` à clé vide et `sqlcipher_export`, relue sans clé ; réécriture chiffrée
  avec une autre clé ; réouverture par `AppDatabase` avec `user_version` 6, vue
  `v_valeurs_indicateur`, `integrity_check` et `foreign_key_check` corrects. Validé
  avec `sqlite3` 3.9.2 (SQLCipher 4.20). **À rejouer** à chaque changement de
  version de `sqlite3`.
- [x] **T5. Chemins relatifs** — `MediaService` stocke et résout des chemins
  **relatifs avec `/`** : médias chiffrés relatifs à `media/` (`avatars/<uuid>.enc`,
  `signatures/praticien.enc`), fichiers non chiffrés relatifs à Application Support
  (`body_charts/<fichier>`). Un chemin absolu reste lisible (bases non migrées).
  `MigrationCheminsMedias` (`lib/core/utils/`) convertit `patients.avatarPath`,
  `praticiens.signaturePath` et `fonds_body_chart.imagePath` (fonds importés) à
  chaque lancement, sans déplacer de fichier ni toucher `dateMiseAJour`, et sait
  retrouver la racine même si le dossier de l'application a changé. Les trois
  affichages de fonds (`ImageFondBodyChart`, miniatures, ratio) passent par
  `octetsFondProvider`. Tests : `test/migration_chemins_medias_test.dart`.
  **Reste pour T8** : inventorier les références de médias dans les JSON
  (`bilan_valeurs.valeurData`, `bilans.agencement`) ; les médias de bilan sont déjà
  relatifs (`bilans/<id>`).
- [x] **T6. `.enc` versionné** — `FormatEnc` (`lib/core/security/format_enc.dart`) :
  **version 2 courante** `[2][nonce][ciphertext+tag]` en ChaCha20-Poly1305, octet de
  version authentifié (donnée associée) ; lecture des versions 1 (AES-GCM versionné)
  et 0 (historique) ; double clé via `GestionnaireCles.clesPourLectureMedias()`.
  **Pourquoi ChaCha et non AES-GCM** : l'AES-GCM de `pointycastle` ne déchiffre qu'à
  0,8 Mo/s (JIT), ChaCha20-Poly1305 à 35 Mo/s ; avec des centaines de photos la
  sauvegarde, la restauration et la migration deviendraient interminables. Mesure
  rejouée par `format_enc_test.dart`. `MediaService` écrit en version 2 (écriture
  atomique par `.tmp`) et lit les trois. `MigrationFormatMedias`
  (`lib/core/utils/migration_format_media.dart`) réécrit les anciens fichiers **dans un
  isolate** : non destructive (écriture à côté, relecture, renommage), idempotente,
  reprenable, sans fichier d'état, refusée tant que `restauration_en_cours.json` ou un
  `bak_*` existe. Tests : `test/format_enc_test.dart`,
  `test/migration_format_media_test.dart`. **Limites** : mesures en JIT sur poste de
  bureau, non refaites sur tablette ; tant qu'une photo n'est pas migrée, sa lecture
  reste lente (AES-GCM) ; la sous-clé HKDF, abandonnée (voir `.kiro/specs/securite-cles/tasks.md`), aurait été une version 3.
- [x] **T7. Prototype P2 et décision** — décision : `pointycastle`. `FluxChiffre`
  (`lib/features/sauvegarde/data/format/flux_chiffre.dart`) : STREAM, ChaCha20-Poly1305,
  HKDF-SHA256 ; détecte altération, réordonnancement, duplication, troncature et
  ajout ; primitive vérifiée contre la RFC 8439 §2.8.2. 200 Mo : 38 Mo/s en
  chiffrement et 34 Mo/s en déchiffrement (JIT, Windows), +18 Mo de mémoire.
  libsodium (`sodium` 4.1.5) : 182 Mo/s, mais compilation Android impossible depuis
  ce poste sans `bash` Git/MSYS2 ni GNU `make`. Tests : `test/flux_chiffre_test.dart`,
  benchmark `test/p2_flux_benchmark_test.dart`. **Non mesuré** : débit sur tablette.
- [x] **T8. `Recensement`** — `lib/features/sauvegarde/data/recensement.dart` :
  `calculer()` (médias chiffrés, fonds retenus, fonds hors périmètre, compteurs,
  anomalies) et `elaguer()` (copie de la base seulement). Périmètre : patients
  archivés compris, fonds masqués retenus s'ils sont encore référencés, lignes
  orphelines exclues, un fond masqué ne tient pas à une valeur orpheline. Garde
  d'exhaustivité : `Recensement.colonnesClassees` + `test/recensement_exhaustivite_test.dart`
  (échoue si une colonne texte « suspecte » n'est pas classée). Tests :
  `test/recensement_test.dart`. Détail : design §4.2. **Limites** : l'existence des
  fichiers n'est pas vérifiée (à T10) ; la garde repose sur les noms de colonnes ;
  aucune vidéo n'existe encore (7.4b), mais elles passeraient par `medias` et seraient
  recensées.
- [x] **T9. `FormatKsbak`** — `lib/features/sauvegarde/data/format/format_ksbak.dart`
  et `metadonnees_ksbak.dart`. `FormatKsbak.ecrire` produit en flux l'en-tête puis le
  corps chiffré (`FluxChiffre`, l'en-tête complet comme donnée associée) ;
  `lireEntete`, `lireMetadonnees` (vérifie le pass en ne lisant que le début du
  fichier) et `lireEntrees` (flux d'éléments `DebutEntree` / `Octets` / `FinEntree`,
  mémoire bornée) relisent le fichier par une fonction `ouvrir`, car il est lu
  plusieurs fois. `CheminKsbak` valide les chemins. **Contenu en morceaux délimités**
  (au plus 1 Mio, terminés par un morceau vide) plutôt qu'avec une longueur annoncée :
  la taille d'un média déchiffré n'est connue qu'en le déchiffrant ; `tailleDonnees`
  est un **majorant** (somme des tailles des fichiers sources). Rejets testés : marque
  ou version inconnue, en-tête de taille folle, sel ou taille de message invalides,
  pass incorrect, en-tête modifié, octet altéré, troncature à 8 endroits, octets
  ajoutés ou corps d'un autre fichier, 15 chemins interdits, doublon, contenu cumulé
  au-delà du majorant, morceau tronqué ou démesuré, terminateur absent, métadonnées
  illisibles. Tests : `test/format_ksbak_test.dart`.
  **Règles plus strictes que le design initial** : un chemin `media/…` doit finir par
  `.enc` ; `body_charts/` n'accepte qu'un fichier, sans sous-dossier.
- [x] **T10. `ExportService`** — `lib/features/sauvegarde/data/export_service.dart`.
  Refuse un pass non vérifié (`PassNonVerifieException`). Instantané en clair de la
  base par `ATTACH` + `sqlcipher_export` (P1), élagage et `VACUUM` sur la copie
  seulement, recensement, puis écriture en flux via `FormatKsbak`. La production n'est
  jamais modifiée ; l'instantané est supprimé dans tous les cas, y compris en échec.
  Un média absent est signalé (`manquants`) ; un média illisible est exporté **vide**
  et signalé (`illisibles`) pour ne pas bloquer toute sauvegarde ; la restauration
  ignore les médias vides. `exporter` prend une fonction d'écriture (fichier, ou octets
  en mémoire pour Android, voir P3) ; `exporterVersFichier` écrit un `.partiel` puis
  renomme, et le supprime en cas d'échec. Tests : `test/export_service_test.dart`.
  **Relecture de contrôle** : si `exporter` reçoit `relire`, le fichier écrit est relu en
  entier avant de rendre la main (`exporterVersFichier` le fait toujours, sur le
  `.partiel`, avant le renommage). Le contrôle vérifie l'uuid du pass, authentifie tous
  les messages (donc la fin de flux), compare métadonnées et compteurs, l'ensemble des
  chemins et le SHA-256 de chaque entrée calculé pendant l'écriture. Tout écart lève
  `ExportInvalideException` et le fichier n'est pas conservé ; `ResultatExport.verifie`
  l'indique. Testé : octet altéré, troncature (1, 16, 17, 200 octets), octets ajoutés,
  fichier vide, `.partiel` abîmé. Coût : une lecture complète de plus.
  **Reste** : P3 (`FilePicker.saveFile` exige les octets en mémoire sur mobile : une
  grosse sauvegarde peut dépasser la mémoire), nom de l'appareil et du praticien à
  fournir par l'interface (T12).
- [x] **T11. Restauration** — `restauration_service.dart` et `marqueur.dart`.
  `examiner` (pass, schéma plus récent refusé, espace libre si la plateforme le donne),
  `preparer` (tout dans `in_*`, base rechiffrée avec la clé de l'appareil puis ouverte
  par `AppDatabase` pour appliquer les migrations, nouvel `instance_id`, médias
  rechiffrés en version courante), `basculer` (production en `bak_*`, base remplacée en
  dernier, refus si un `bak_*` préexiste, retour arrière automatique), `verifier`
  (compteurs, `integrity_check`, `foreign_key_check`), `confirmer`, `annuler`
  (idempotente), `reprendreAuLancement` (machine d'états du design §7, nettoyage des
  `.tmp`). Marqueur et résultat écrits atomiquement. `main.dart` appelle
  `reprendreAuLancement` **avant** d'ouvrir la base et avant les migrations. Cas
  « clé neuve » (Requirement 8.14) : callback `installerCleNeuve` appelé avant la base.
  Tests : `test/restauration_service_test.dart` (restauration A vers B de clé
  différente, annulation, échec de bascule, 4 reprises après coupure, refus).
  **Reste pour T12** : l'écran de confirmation bloquant (`confirmationRequise` est
  seulement détecté), la revalidation du PIN, l'affichage du résultat, l'espace libre
  réel (aucun plugin ne le donne aujourd'hui, le contrôle est ignoré sans lui), la
  révocation des appairages (la synchronisation n'existe pas encore).
- [x] **T12. Contrôleur et écrans** — `OperationSauvegardeController`, groupe
  Paramètres « Sauvegarde et restauration » (export, import, clé de sauvegarde),
  saisie du pass, récapitulatif, progression, confirmation bloquante
  (`ConfirmationRestaurationSuperposee`, sous `VerrouillageSuperpose`), revalidation du
  PIN (compteur partagé, `AuthService.revaliderPin`), tuile de résultat.
  Tests : `pin_revalidation_test`, `operation_sauvegarde_test`,
  `confirmation_regles_test`. **Limites** : widgets sans test (Drift + E/S réelles
  bloquent dans `testWidgets`), espace libre non contrôlé, cas « base illisible » non
  branché dans `DonneesIllisiblesApp`, révocation des appairages absente (T16).
- [x] **T13. Fiche de pass et scan** — PDF avec QR (paquet `barcode`, pas `qr_flutter`),
  QR à l'écran (CustomPainter), scan par `mobile_scanner` sur Android et iOS.
  Test : `fiche_pass_test`. **Non vérifié sur appareil** : P4 (scan).
- [x] **T14. Notifications** — `NotificateurLocal` (`flutter_local_notifications`),
  service de premier plan `dataSync` déclaré dans le manifeste (Android), toast sur
  Windows, branché sur le contrôleur. **Non vérifié sur appareil** : P5, P6.
  Build : `compileSdk` 37 (exigé par `flutter_local_notifications` 23 et
  `androidx.core` 1.19), `targetSdk` 36, desugaring activé ; APK debug compilé.
- [x] **T15. Fixtures et compatibilité** — `test/fixtures/ksbak/v1.ksbak` (182 Ko) et
  `v1.pass`, générés avec le code de la version 1. `test/ksbak_compatibilite_test.dart` :
  une fixture existe pour chaque `FormatKsbak.versionFormat`, restauration complète de
  chaque fixture avec son pass (données, médias, compteurs, intégrité), refus d'un
  mauvais pass. Une fixture existante ne se réécrit jamais ; pour une nouvelle version,
  `$env:GENERER_FIXTURE='2'; flutter test test/ksbak_compatibilite_test.dart` puis
  l'ajouter à `versionsConnues`.
- [x] **T16. Spec `synchronisation`** — déjà amendée : Requirement 1.10 (régénération du
  pass à la révocation), Requirement 6 (`instance_id`, refus de fusion, écran de décision,
  réinitialisation choisie, adoption de l'identifiant, refus pendant une restauration en
  attente, métadonnées de synchronisation vidées). Conforme au design §10.
- [x] **T17. Steering** — `product.md` (fonctionnalité), `structure.md` (arborescence,
  `schemaVersion` 6, tables `pass_sauvegarde` et `instance`), `security.md` (section
  `.ksbak`), `tech.md` (dépendances, `compileSdk` 37).
