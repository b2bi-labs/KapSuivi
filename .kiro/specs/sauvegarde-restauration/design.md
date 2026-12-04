# Sauvegarde et restauration — Design

> Référence : `requirements.md` de cette spec. Chemins de code relatifs à `kapsuivi/`.
> Les prototypes P1 à P7 (section 11) sont bloquants pour les tâches. Ce design les décrit
> comme des hypothèses à vérifier.

## 1. Composants

| Composant | Rôle | Emplacement proposé |
|---|---|---|
| `PassSauvegarde` | Génération, encodage Base32, somme de contrôle, décodage | `lib/features/sauvegarde/data/pass_sauvegarde.dart` |
| `PassRepository` | Lecture et écriture de la ligne unique de `pass_sauvegarde` | `lib/features/sauvegarde/data/pass_repository.dart` |
| `FormatKsbak` | Écriture et lecture du fichier (en-tête, flux chiffré, entrées) | `lib/features/sauvegarde/data/format/` |
| `Recensement` | Périmètre exporté, références de médias, compteurs (une seule implémentation) | `lib/features/sauvegarde/data/recensement.dart` |
| `ExportService` | Instantané, flux, écriture du fichier | `lib/features/sauvegarde/data/export_service.dart` |
| `RestaurationService` | Préparation, bascule, confirmation, annulation, retour arrière | `lib/features/sauvegarde/data/restauration_service.dart` |
| `MarqueurOperation` | Lecture et écriture atomique de `restauration_en_cours.json` | `lib/features/sauvegarde/data/marqueur.dart` |
| `GestionnaireCles` | Point d'accès unique aux clés de l'appareil (`clePourBase`, `clePourMedias`), détection de clé absente, migration des clés (§14) | `lib/core/security/gestionnaire_cles.dart` |
| `OperationSauvegardeController` | Publie l'état d'une opération (étape, progression, résultat) | `lib/features/sauvegarde/presentation/` |
| `NotificationProgression` | Notifications Android et Windows, service de premier plan Android | `lib/features/sauvegarde/presentation/` |
| Écrans | Groupe Paramètres, Clé de sauvegarde, fiche, saisie et scan du pass, confirmation bloquante | `lib/features/sauvegarde/presentation/` |

## 2. Pass

### 2.1 Génération et encodage

- 16 octets aléatoires (`Random.secure()`).
- Encodage Crockford Base32 : 26 caractères.
- Somme de contrôle : 2 caractères, issus des 10 premiers bits de SHA-256 des 16 octets.
- Affichage : 28 caractères en 7 groupes de 4, séparés par `-`.
- Saisie : insensible à la casse, `-` et espaces ignorés, contrôle de la somme avant dérivation de la clé.

### 2.2 Stockage

Table `pass_sauvegarde`, singleton (`id = 1`), sur le modèle de `praticiens` :

| Colonne | Type | Notes |
|---|---|---|
| `id` | int | toujours 1 |
| `uuid` | text unique | change à chaque régénération |
| `secret` | text | 26 caractères normalisés (sans somme de contrôle) |
| `dateCreation`, `dateMiseAJour` | datetime | convention sync-ready |

Une régénération met à jour la ligne unique (nouveau `uuid` et nouveau `secret`). Il n'existe pas de suppression, donc pas de tombstone pour cette table.

### 2.3 État vérifié

Le pass vérifié est une valeur locale, stockée en secure storage sous la clé `pass_verifie_uuid`. Elle contient l'uuid du pass confirmé sur cet appareil. Un pass dont l'uuid ne correspond pas est non vérifié. Une restauration ne modifie pas cette clé : le pass restauré a un uuid différent, donc il est non vérifié sans traitement particulier.

## 3. Fichier `.ksbak`

### 3.1 En-tête (en clair)

```
[ "KSBK" (4) ][ version du format (1) ][ longueur de l'en-tête JSON (4, BE) ][ en-tête JSON ]
```

Contenu de l'en-tête JSON :

```json
{
  "formatVersion": 1,
  "passUuid": "…",
  "sel": "base64 (16 octets)",
  "tailleMessage": 1048576
}
```

Aucun nom, aucune date, aucun compteur n'est en clair.

### 3.2 Corps chiffré

- Chiffrement : flux de messages **ChaCha20-Poly1305** (RFC 8439) selon la construction STREAM du format `age` : nonce de 12 octets = compteur de 11 octets (gros-boutiste) suivi d'un octet « dernier message » (`0x00` ou `0x01`). Implémentation : `lib/features/sauvegarde/data/format/flux_chiffre.dart` (`pointycastle`, sans dépendance native). Décision P2, voir §11.
- Données associées de chaque message : l'en-tête complet (`[marque][version][longueur][JSON]`).
- Le dernier message porte l'octet `0x01` dans son nonce. Un flux sans lui est tronqué : l'authentification du dernier message échoue. Des octets après le dernier message sont refusés. Tous les messages font `tailleMessage` octets de clair, sauf le dernier (1 à `tailleMessage` octets ; un flux vide donne un seul message vide).
- Le flux en clair commence par les métadonnées : `[longueur (4, BE)][JSON]`. Elles tiennent dans le premier message, ce qui permet de vérifier le pass en ne déchiffrant que lui (Requirement 8.4) :

```json
{
  "schemaVersion": 6,  // exemple : version du schéma Drift au moment de l'export (5 aujourd'hui, 6 avec pass_sauvegarde et instance)
  "appVersion": "0.1.0",
  "dateCreation": "…",
  "nomPraticien": "…",
  "nomAppareil": "…",
  "tailleDonnees": 734003200,
  "compteurs": { "patients": 0, "traitements": 0, "bilans": 0, "modeles": 0, "scores": 0, "fonds": 0, "medias": 0 }
}
```

- Après les métadonnées : les entrées (section 3.3). L'ensemble est découpé en messages de `tailleMessage` octets.

### 3.3 Flux en clair

Suite d'entrées. Le contenu d'une entrée est écrit en **morceaux délimités** (au plus 1 Mio chacun), terminés par un morceau de longueur 0 :

```
{ [ longueur du chemin (2, BE) ][ chemin UTF-8 ]
  { [ longueur du morceau (4, BE) > 0 ][ morceau ] }*  [ 0 (4) ] }*
```

Pourquoi pas une longueur de contenu annoncée : la taille d'un média **déchiffré** n'est connue qu'en le déchiffrant. L'annoncer d'avance obligerait à déchiffrer chaque média deux fois (mesure et écriture), ce qui double le temps d'une sauvegarde. `tailleDonnees` (métadonnées) devient un **majorant** : somme des tailles des fichiers sources, qui est au moins égale aux contenus déchiffrés. Il sert au contrôle d'espace avant restauration, et la lecture refuse un fichier dont le contenu cumulé le dépasse.

Chemins autorisés : `db/kapsuivi_db.sqlite`, `media/<chemin relatif>.enc` (le suffixe `.enc` est exigé), `body_charts/<fichier>` (un seul niveau). À la lecture, un chemin est rejeté s'il est absolu, vide, contient `..`, `.`, `\`, `:`, un caractère nul, un segment vide, ou sort de ces racines ; un chemin en double est rejeté. Une entrée dont le terminateur manque, ou dont un morceau dépasse les octets fournis, rejette le fichier (troncature).

Ce format est une structure simple, sans dépendance. Un tar serait une alternative si l'on veut inspecter le contenu avec des outils standards.

### 3.4 Dérivation de la clé

```
clé = HKDF-SHA256(ikm = pass16, sel = sel, info = "KSBK v1 flux", longueur = 32)
```

- `pass16` : les 16 octets décodés du pass, et non la chaîne Base32.
- `sel` : 16 octets aléatoires par fichier.
- La somme de contrôle n'entre pas dans la dérivation.

Le pass a 128 bits d'entropie : une dérivation lente (PBKDF2, Argon2) n'apporte rien, HKDF suffit. La construction (STREAM, ChaCha20-Poly1305, HKDF-SHA256) est publique, et la primitive est vérifiée contre le vecteur de la RFC 8439 §2.8.2 (`test/flux_chiffre_test.dart`). Cela ne remplace pas une relecture externe du format avant mise en production.

## 4. Recensement

`Recensement` est la seule implémentation du périmètre. Elle sert à l'export, au calcul des compteurs à l'export, et au recalcul des compteurs à la restauration.

### 4.1 Périmètre

- Inclus : patients (y compris archivés), traitements, bilans, modèles, scores, fonds non masqués, fonds masqués référencés, médias référencés.
- Exclus : fonds masqués non référencés, médias orphelins, lignes orphelines, éléments supprimés.

Les éléments masqués et supprimés sont définis par les colonnes existantes. Le masquage n'existe que pour les fonds de body chart (`FondBodyChart`, masquage logique). Les autres entités sont supprimées physiquement.

### 4.2 Références de médias

Implémenté dans `lib/features/sauvegarde/data/recensement.dart`. Les références sont recensées dans :
- `patients.avatar_path` (chemin chiffré, `avatars/<uuid>.enc`) ;
- `praticiens.signature_path` (chemin chiffré, `signatures/praticien.enc`) ;
- `fonds_body_chart.image_path` (fichier non chiffré `body_charts/…`, fonds importés seulement ; un fond prédéfini est un asset, sans fichier) ;
- `bilan_valeurs.valeur_data` et `suivi_valeurs.valeur_data` : `{"medias":[{"id","ext"}]}`, chemin `bilans/<id>.enc`, sans sous-dossier par bilan ; une copie de bilan cite les mêmes ids (dédupliqués) ;
- les références de fonds (`fondUuid`) dans `templates.structure`, `traitement_champs_bilan.params_rendu`, `bilan_valeurs.valeur_data`, `suivi_valeurs.valeur_data`. Les annotations de body chart sont dans le JSON de la base, aucun fichier.

Ne référencent aucun média : `bilans.agencement_snapshot`, `scores.definition`, `traitement_champs_bilan.definition_score_figee`.

Les chemins sont normalisés (séparateur `/`) ; un ancien chemin absolu est converti par `MigrationCheminsMedias.versRelatif`. Un chemin inutilisable (absolu non résoluble, `..`, identifiant avec séparateur) est ignoré et remonté dans `anomalies`. L'existence des fichiers n'est **pas** vérifiée par le recensement : l'export signale les fichiers manquants. Une valeur ou un bilan dont un parent manque (ligne orpheline) n'est pas pris en compte, y compris pour décider si un fond masqué est encore référencé.

**Garde d'exhaustivité** (Requirement 6.4) : `Recensement.colonnesClassees` classe chaque colonne pouvant porter une référence. `test/recensement_exhaustivite_test.dart` parcourt le schéma et échoue si une colonne texte dont le nom évoque un chemin, un média ou un JSON n'y figure pas. Limite : la garde repose sur le nom de la colonne ; une colonne JSON au nom neutre doit être classée à la main. En cas de doute, le média est conservé.

**Élagage.** `Recensement.elaguer()` retire d'une **copie** de la base (jamais de la production) les lignes orphelines et les fonds masqués non référencés ; les compteurs recalculés après élagage sont identiques à ceux d'avant (testé).

`FondBodyChartRepository.nombreReferences` (suppression d'un fond dans l'interface) garde sa propre requête : en production les clés étrangères interdisent les lignes orphelines, donc les deux définitions coïncident.

### 4.3 Compteurs

| Compteur | Définition |
|---|---|
| `patients` | nombre de lignes de `patients` (archivés inclus) |
| `traitements` | nombre de lignes de `traitements` |
| `bilans` | nombre de lignes de `bilans` |
| `modeles` | nombre de lignes de `templates` |
| `scores` | nombre de lignes de `scores` |
| `fonds` | fonds non masqués + fonds masqués référencés |
| `medias` | nombre de médias distincts référencés |

Les compteurs sont calculés dans l'instantané à l'export, et sur la base restaurée à la restauration. Les requêtes sont identiques.

## 5. Export

1. Revalidation du PIN, avertissements, confirmation (Requirements 4 et 5).
2. Vérification du pass : s'il n'existe pas, il est généré. S'il n'est pas vérifié, l'export est bloqué et l'écran de confirmation du pass est proposé (Requirement 3).
3. Instantané : la base est copiée en clair par `ATTACH` avec une clé vide puis `sqlcipher_export` (P1). **Depuis décembre 2026, la copie vit uniquement en mémoire** (système de fichiers virtuel `InMemoryFileSystem` de `sqlite3`, désigné par une URI `vfs=` ; `PRAGMA temp_store = MEMORY`) : aucun fichier en clair n'est écrit sur le disque. Une base de plus de 256 Mio (`ExportService.seuilMemoireDefaut`) passe par un fichier temporaire (repli), nettoyé au lancement. Voir `.kiro/specs/securite-cles/tasks.md`, tâche 1.8.
4. Sur l'instantané seulement : suppression des éléments hors périmètre (fonds masqués non référencés, lignes orphelines, éléments supprimés), et calcul de la liste des médias à exporter avec `Recensement`.
5. Calcul des compteurs et de `tailleDonnees`.
6. Écriture de l'en-tête, puis du premier message (métadonnées), puis des entrées : base de l'instantané, puis médias (chaque `.enc` est lu et déchiffré avec `GestionnaireCles.clePourMedias()`, y compris l'ancienne clé pendant une migration, §14.4, puis écrit dans le flux), puis fonds.
7. Dernier message avec tag `FINAL`.
8. Écriture du fichier au chemin choisi par le sélecteur. Sur mobile, `FilePicker.saveFile` exige les octets en mémoire (P3).
9. Suppression de l'instantané temporaire dans un bloc `finally`.

Pas de copie de sécurité pour l'export. La base de production n'est pas modifiée.

## 6. Restauration

### 6.1 Déroulé avant modification

1. Revalidation du PIN, avertissements, confirmation (Requirements 4, 5 et 8.1).
2. Sélection du fichier. Lecture de l'en-tête.
3. Pass : le pass local dont l'uuid coïncide est essayé en premier. Si aucun ne convient, ou si le déchiffrement échoue, le pass est demandé (clavier, ou QR sur Android et iOS).
4. Déchiffrement du premier message. Échec : « Pass incorrect ou fichier altéré ». Rien n'est modifié.
5. Contrôle de version du schéma (refus si plus récent).
6. Écran de confirmation : date, praticien, appareil, version, compteurs de la sauvegarde.
7. Contrôle d'espace : libre ≥ `tailleDonnees`, sinon refus.

### 6.2 Préparation (production intacte)

1. Écriture atomique du marqueur à l'état `preparation`.
2. Création de `in_kapsuivi_db.sqlite` : le flux de la base est écrit par `ATTACH` et `sqlcipher_export` vers un fichier chiffré avec `GestionnaireCles.clePourBase()` (P1). Si la base locale est illisible (Requirement 16.7), `GestionnaireCles` crée une clé neuve, conservée en attente et rendue définitive seulement à la bascule. Le nom de l'alias de `sqlcipher_export` est une constante du code, jamais une valeur venant d'un fichier ou de l'utilisateur.
3. Ouverture de `in_kapsuivi_db.sqlite` avec le même code que la production, sur ce chemin. Drift applique les migrations si le schéma est antérieur.
4. Dans cette base : remplacement de la ligne `pass_sauvegarde` par celle de la sauvegarde, nouvel `instance_id`, réinitialisation des métadonnées de synchronisation, révocation des appairages.
5. Écriture des médias dans `in_media/`, un par un : chaque entrée du flux est rechiffrée avec `GestionnaireCles.clePourMedias()` au format `.enc` courant (avec octet de version), écrite en `.tmp`, puis renommée.
6. Copie des fonds dans `in_body_charts/`.
7. Erreur à une étape : suppression des `in_*`, suppression du marqueur, résultat `échec`. La production n'a pas été touchée.

### 6.3 Bascule

Marqueur passé à `bascule`, avec la liste des éléments et leur existence avant. Puis :

1. Fermeture de la base de production.
2. Renommage des éléments existants vers `bak_*` : `media/` → `bak_media/`, `body_charts/` → `bak_body_charts/`, `kapsuivi_db.sqlite` → `bak_kapsuivi_db.sqlite`, avec `-wal`, `-shm` et `-journal` s'ils existent.
3. Renommage `in_media/` → `media/`, `in_body_charts/` → `body_charts/`.
4. Renommage `in_kapsuivi_db.sqlite` → `kapsuivi_db.sqlite`. C'est le dernier renommage.
5. Marqueur passé à `reussie`. Le marqueur reste en place jusqu'à la confirmation (6.4), ce qui rend la décision bloquante même après fermeture. Résultat `réussie` écrit, puis fermeture de l'application.

Chaque renommage vérifie d'abord que la cible n'existe pas. Un renommage qui échoue (fichier ouvert, antivirus sous Windows) déclenche le retour arrière.

### 6.4 Confirmation

Au lancement suivant, l'app affiche l'écran « Restauration à confirmer » (Requirement 9).

- Recalcul des compteurs sur la base de production, avec `Recensement`.
- `integrity_check` et `foreign_key_check` sur la base de production.
- Confirmer (Requirement 9.3 à 9.6) : recalcul des compteurs, suppression des `bak_*`, puis suppression du marqueur. Dans cet ordre : une coupure entre les deux laisse le marqueur `reussie`, et l'écran reste en place.
- Annuler (Requirement 9.7) : marqueur passé à `annulation`, puis :
  1. renommage des éléments restaurés vers `in_*` ;
  2. renommage des `bak_*` vers les noms de production ;
  3. suppression des `in_*`, du marqueur, puis écriture du résultat `annulée`.
  Chaque étape vérifie l'existence avant renommage, donc elle est rejouable.

## 7. Machine d'états

| État du marqueur | Situation | Action au lancement |
|---|---|---|
| `preparation` | coupure pendant la préparation | suppression des `in_*`, marqueur, résultat `échec` |
| `bascule` | coupure ou erreur pendant la bascule | retour arrière (Requirement 10.3), marqueur, résultat `échec` |
| `reussie` | bascule terminée, décision en attente | écran de confirmation bloquant |
| `annulation` | annulation demandée | reprise de l'annulation, résultat `annulée` |
| aucun marqueur, `bak_*` présent | impossible par construction (la confirmation supprime `bak_*` avant le marqueur) | anomalie journalisée, `bak_*` conservé |

Un `in_*` présent sans marqueur est un reste de préparation : il est supprimé au lancement.

Ce tableau s'exécute **avant** toute migration de clé ou de format (§14.3).

## 8. Notifications

Périmètre V1 : Android et Windows.

- **Android** : canal dédié, notification de progression (`showProgress`), non supprimable pendant l'opération, remplacée par le résultat. Permission `POST_NOTIFICATIONS` demandée à l'exécution. Service de premier plan `dataSync` pendant l'opération en arrière-plan, avec la permission `FOREGROUND_SERVICE_DATA_SYNC` (exigée depuis Android 14). Le service n'est pas lancé pendant le sélecteur de fichiers, où l'app est au premier plan.
- **Windows** : toast avec barre de progression, mise à jour après affichage. L'application doit être identifiée (AUMID). Sans cela, les toasts peuvent ne pas s'afficher pour une application desktop non empaquetée.
- **iOS** : pas de notification de progression. La progression est affichée dans l'application.
- Contenu générique dans tous les cas (Requirement 11.2).

Le service de notification s'abonne à `OperationSauvegardeController`. Il n'a aucune logique métier.

## 9. Scan du pass et verrouillage

- Scan QR (`mobile_scanner`) sur Android et iOS. Le QR encode la chaîne affichée en texte, sans séparateur ajouté.
- Saisie au clavier partout. Sur Windows, c'est la seule méthode.
- Le verrouillage (`VerrouillageSuperpose`) reste une surcouche. Il ne suspend ni n'annule l'opération. `OperationSauvegardeController` exécute le travail indépendamment de l'écran et publie son état (`EtatOperation` : type, étape, progression, message, date de début). Au déverrouillage, l'écran lit l'état courant.
- Le compteur de PIN est partagé avec l'écran de déverrouillage (Requirement 4.3). Un mauvais PIN pendant une restauration peut donc verrouiller l'application 15 minutes.

## 10. Synchronisation

La synchronisation n'est pas implémentée. Les règles suivantes doivent figurer dans la spec `synchronisation`.

- **Identité d'instance.** Chaque instance a un `instance_id` (table `instance`). Il est recréé à chaque restauration, et jamais repris de la sauvegarde.
- **Pas de fusion entre instances différentes.** Lors de l'appairage, si les `instance_id` diffèrent, aucune fusion n'a lieu.
- **Réinitialisation choisie.** L'utilisateur choisit l'appareil à réinitialiser, à partir d'un écran qui présente les deux côtés (nom de l'appareil, date de dernière modification, compteurs calculés en direct). L'appareil choisi est réinitialisé à partir de l'autre. Il n'y a aucune autorité du hub.
- **Réinitialisation = restauration depuis un pair.** Elle réutilise la bascule (`bak_*`), le blocage et la confirmation. Le compte rendu est le même.
- **Adoption de l'identifiant.** Après réinitialisation, l'appareil réinitialisé adopte l'`instance_id` de la source, pour que les synchronisations suivantes soient incrémentales.
- **Pendant une restauration en attente**, l'appareil refuse toute connexion de synchronisation.
- **Révocation** : elle régénère le pass (Requirement 1.5).

Les métadonnées de synchronisation (horodatages, tombstones, état des pairs) ne sont pas exportées. Elles sont vidées à la restauration.

## 11. Prototypes bloquants

| Id | Question | Critère |
|---|---|---|
| P1 | `ATTACH` avec clé vide, `sqlcipher_export`, `VACUUM INTO`, et écriture chiffrée vers un nouveau chemin, avec le paquet `sqlite3` SQLCipher du projet. **À exécuter sur la version de `sqlite3` retenue après mise à jour (≥ 3.9.2), et à rejouer à chaque changement de version majeure de SQLCipher** | copie lisible sans clé, réouverture avec la clé de l'appareil, comptes identiques ; une base créée par l'ancienne version (3.5.2, SQLCipher 4.18) s'ouvre avec la nouvelle |
| P2 | Flux chiffré par messages sur un fichier de 200 Mo : `pointycastle` (STREAM / ChaCha20-Poly1305) comparé à libsodium (`secretstream`, paquet `sodium` 4.1.5) | troncature détectée, mémoire bornée, construction sur les plateformes cibles. **Fait, voir ci-dessous** |

**Résultat P2 (décembre 2026).**

| | `pointycastle` (retenu) | libsodium (`sodium` 4.1.5) |
|---|---|---|
| Débit, Windows, 200 Mo | 38 Mo/s (chiffrer), 34 Mo/s (déchiffrer), JIT | 182 Mo/s dans les deux sens |
| Mémoire supplémentaire | +18 Mo | +12 Mo |
| Troncature, altération, réordonnancement, ajout | détectés (tests) | troncature détectée |
| Dépendance native | aucune | libsodium compilé depuis les sources par les build hooks, sur chaque plateforme |
| Construction sur ce poste | immédiate | Windows : réussie (MSVC). Android depuis Windows : **échec**, il faut un `bash` Git/MSYS2 dans le PATH (devant le `bash` de WSL) **et** GNU `make`, absent ici |

Décision : `pointycastle`. Un fichier de 200 Mo se traite en 5 à 6 s sur un poste de bureau, ce qui convient à une opération manuelle avec progression. Le gain de libsodium (5 fois plus rapide, construction plus éprouvée) ne justifie pas une chaîne de compilation native supplémentaire sur Android, iOS et Windows. Le `formatVersion` du fichier permet de passer plus tard à libsodium sans casser la lecture des anciens fichiers. Non mesuré : débit sur tablette Android (la release AOT est plus rapide que ce JIT) et sur iOS. Benchmark rejouable : `KS_P2_MO=200 flutter test test/p2_flux_benchmark_test.dart`.
| P3 | `FilePicker.saveFile` avec octets sur Android et iOS, pour une sauvegarde de taille réaliste | pas de dépassement mémoire, fichier complet |
| P4 | `mobile_scanner` sur Android et iOS, avec une fiche imprimée | lecture correcte du QR |
| P5 | Toast Windows avec barre de progression mise à jour, application non empaquetée | toast visible, barre mise à jour, remplacée par le résultat |
| P6 | Service de premier plan `dataSync` sur Android 14 et plus | l'opération continue en arrière-plan, notification visible |
| P7 | Durabilité des renommages après coupure d'alimentation | observation sur appareil, sans garantie : le risque est documenté |

## 12. Dépendances

| Paquet | Usage | Statut |
|---|---|---|
| `pointycastle` (ChaCha20-Poly1305, HKDF, SHA-256) | flux chiffré `.ksbak` (`flux_chiffre.dart`) | retenu après P2 ; aucune dépendance nouvelle. libsodium écarté (voir §11) |
| `pointycastle` | chiffrement des médias existants | déjà présent, inchangé |
| `pdf`, `printing` | fiche de pass | `pdf` est utilisé. `printing` n'est importé nulle part aujourd'hui : il ne reste dans le projet que pour la fiche (Requirement 2.4). Sous Windows il peut embarquer PDFium, dont les CVE sont fréquentes : vérifier ce besoin au moment de la tâche, sinon écrire la fiche en PDF et l'imprimer par le système |
| `file_picker` | sélection et écriture de fichiers | à mettre à jour (CVE-2026-38093, `.kiro/specs/securite/tasks.md`) ; retester `saveFile` après la mise à jour |
| `flutter_secure_storage` | état vérifié | déjà présent |
| `qr_flutter` | QR code à l'écran | à confirmer |
| `mobile_scanner` | scan du QR | à confirmer |
| `device_info_plus` | nom de l'appareil | à confirmer |
| `package_info_plus` | version de l'app | à confirmer (`AppConstants.appVersion` est codé en dur à `0.1.0`) |
| `flutter_local_notifications` | notifications de progression | à confirmer, Flutter 3.44 minimum à vérifier |

## 13. Risques

- **Périmètre du recensement.** Un média oublié dans le recensement est exclu à tort. Le test d'exhaustivité est la protection principale.
- **Plaintext transitoire.** L'instantané de l'export et la copie en clair reçue du flux à la restauration (`BaseEnClair`) sont désormais **en mémoire** (fichier temporaire — `instantane_*.sqlite.tmp` ou `in_clair.sqlite.tmp` — seulement pour une base de plus de 256 Mio, supprimé dans tous les cas et nettoyé au lancement). Voir `.kiro/specs/securite-cles/tasks.md`, tâches 1.8 et 1.9. Les fichiers temporaires sont supprimés dans un `finally`. Une coupure brutale peut les laisser : le démarrage les supprime (Requirement 10.6).
- **Durabilité.** Une coupure d'alimentation peut interrompre des renommages non persistés. Le design repose sur la cohérence au lancement, pas sur une garantie de durabilité (P7).
- **Espace.** Le pic est égal à l'espace des données actuelles (mis de côté) plus celui des médias restaurés (préparés). Le contrôle se fait avant toute modification.
- **Pass.** Le secret est synchronisé vers tous les spokes. Un appareil révoqué garde les pass déjà reçus. La fiche imprimée contient le secret en clair.
- **Revalidation du PIN.** Elle est une vérification de l'interface. La clé de base reste accessible à l'app sur l'appareil.
- **Format maison.** Le format est simple mais nouveau. Une relecture externe est nécessaire avant mise en production.
- **Migration de clés pendant une restauration en attente.** Voir §14.3 : `bak_kapsuivi_db.sqlite` reste chiffrée avec l'ancienne clé tant que la décision n'est pas prise.
- **Fichier `.enc` à moitié migré.** Voir §14.4 : sans octet de version et lecture à double clé, un plantage rend l'export partiel.
- **Clé absente.** Générer silencieusement une clé neuve sur une base existante la rend illisible (comportement de l'ancien `getOrCreateDbKey()`, supprimé). Voir §14.5.

## 14. Clés de l'appareil, migrations et compatibilité

Ce chapitre implémente le Requirement 16. Le fichier `.ksbak` ne contient aucune clé de l'appareil (§3.4) : seul le code qui lit et écrit les données de l'appareil dépend des clés.

> **Mise à jour de décembre 2026 (implémentée ; reste le rituel de passage)** : le plan `.kiro/specs/securite-cles/tasks.md` retient une **clé maître unique** enveloppée par le PIN, et un passage à la nouvelle version **par restauration sur installation propre**, sans migration sur place. Conséquences pour ce chapitre : la séparation des clés base et médias par HKDF (§14.1) et la migration des médias vers une sous-clé (§14.4) sont **abandonnées** ; `GestionnaireCles` obtient la clé maître **après le déverrouillage** (`EncryptionService.cleMaitre`) (la base ne s'ouvre plus avant la saisie du PIN, voir §14.3) ; le code de lecture des `.enc` versions 0 et 1 et de migration (`MigrationFormatMedias`, `anciennesClesMedias`) sera retiré une fois le passage fait. Le reste du chapitre (ordre au lancement, clé absente, tests de compatibilité) reste valable.

### 14.1 `GestionnaireCles`

| Méthode | Rôle |
|---|---|
| `clePourBase()` | clé SQLCipher courante (32 octets, même exemplaire que la mémoire, sans copie) ; lève `CleVerrouilleeException` tant que le PIN n'a pas été saisi |
| `clePourMedias()` | clé AES-GCM courante des fichiers `.enc` (écriture) |
| `clesPourLectureMedias()` | clé courante (rang 0) puis clés précédentes fournies par `anciennesClesMedias`, seulement pendant une migration |
| `etat()` | à venir : `ok`, `absente` (base présente, clé absente), `migrationEnCours` |
| `nouvelleCleEnAttente()` | clé neuve pour une restauration sur base illisible (§6.2) |

Aujourd'hui `clePourBase()` et `clePourMedias()` renvoient la même clé maître (`EncryptionService.cleMaitre`). Introduire l'interface avant d'écrire l'export permet de changer la dérivation plus tard (HKDF, enveloppement par le PIN) sans toucher à l'export ni à la restauration.

### 14.2 Format `.enc`

Implémenté dans `lib/core/security/format_enc.dart` (`FormatEnc`).

- **Version 2** (courante) : `[2][nonce (12)][ciphertext+tag]`, **ChaCha20-Poly1305** (RFC 8439), avec l'octet de version comme donnée associée.
- **Version 1** : `[1][iv (12)][ciphertext+tag]`, AES-256-GCM, avec l'octet de version comme donnée associée.
- **Version 0** (historique) : `[iv (12)][ciphertext+tag]`, AES-256-GCM sans donnée associée. Les fichiers existants n'ont pas d'en-tête.
- **Pourquoi la version 2.** L'AES-GCM de `pointycastle` (Dart pur) ne déchiffre qu'à environ **0,8 Mo/s** (mesuré en JIT) contre environ **35 Mo/s** pour ChaCha20-Poly1305 dans les mêmes conditions. Avec des centaines de photos, une sauvegarde, une restauration ou une migration en AES-GCM prendrait de plusieurs minutes à plusieurs dizaines de minutes. Le test `format_enc_test.dart` garde ce rapport (au moins 3 fois).
- La lecture accepte les trois versions, l'écriture produit toujours la version courante. Si le premier octet vaut 1 ou 2, la version correspondante est tentée d'abord, puis la version 0 : un ancien fichier dont l'IV commence par 1 ou 2 est relu correctement, au prix d'un déchiffrement raté.
- `MediaService.saveEncrypted` écrit dans un fichier `.tmp` puis le renomme : un arrêt en cours d'écriture ne laisse pas un `.enc` tronqué.
- Pour un fichier de la version courante, la taille du clair se déduit de celle du fichier (`FormatEnc.tailleClairCourante`, fichier moins 29 octets) sans déchiffrer.
- La sous-clé média par HKDF, abandonnée (voir la note au début de §14), aurait été une **version 3**, sur le même principe ; `ResultatEnc.version` et `indexCle` disent à la migration ce qu'il reste à réécrire.

### 14.3 Ordre au lancement

1. Traitement du marqueur de restauration (§7). Il ne dépend d'aucune clé : il ne fait que des renommages et suppressions de fichiers.
2. Si un marqueur ou un `bak_*` subsiste (état `reussie`), l'écran de confirmation est affiché et **aucune migration de clé ou de format ne s'exécute**.
3. Après déverrouillage, `GestionnaireCles.etat()` : `absente` mène à l'écran « Données illisibles » (§14.5).
4. Sinon, migrations éventuelles (§14.4), précédées de la proposition de sauvegarde (Requirement 16.6).

Si la clé de la base est enveloppée par le PIN, la base ne s'ouvre qu'après déverrouillage. L'écran de confirmation (Requirement 9.1) s'affiche donc « après déverrouillage », ce qu'il prévoit déjà.

### 14.4 Migration des médias vers une sous-clé

Implémenté dans `lib/core/utils/migration_format_media.dart` (`MigrationFormatMedias`), lancé à chaque démarrage depuis `main.dart`. Le travail s'exécute dans un **isolate** (`Isolate.run`) : le déchiffrement des anciens fichiers en AES-GCM est lent (près d'une demi-seconde par photo de 300 Kio en JIT) et bloquerait l'interface. Seules les clés (octets) et le chemin du dossier lui sont transmis.

- **Pas de fichier d'état** : l'état se déduit des fichiers eux-mêmes (version lue et rang de la clé qui les déchiffre). C'est plus simple et ne peut pas diverger des fichiers.
- Pour chaque `.enc` : lecture avec la clé courante, puis les précédentes ; si le fichier est déjà en version courante avec la clé courante, il est ignoré. Sinon : écriture à côté (`.migr`), relecture et comparaison avec le clair d'origine, puis renommage par-dessus l'ancien (remplacement atomique). L'ancien fichier n'est jamais supprimé avant cette vérification.
- Si l'application a réécrit le même média pendant la passe (date ou taille changées), il n'est pas écrasé et sera repris à la passe suivante.
- Un fichier illisible ou dont la réécriture échoue est laissé intact et signalé dans le rapport (`echecs`).
- Interrompue, la migration reprend au lancement suivant ; un reste `.migr` est jeté (l'original est intact).
- **Refus pendant une restauration** : si `restauration_en_cours.json` ou un `bak_*` existe dans Application Support, la passe ne fait rien (Requirement 16.4).
- `RapportMigrationMedias.terminee` n'est vrai que si tous les fichiers sont à jour, sans échec ni fichier modifié en cours de passe. C'est la seule condition pour supprimer une ancienne clé du secure storage (cas abandonné, voir la note au début de §14), après avoir vérifié que la base s'ouvre avec la nouvelle.
- Un export lancé pendant la migration lit chaque fichier avec les deux clés (`GestionnaireCles.clesPourLectureMedias()`, §5 étape 6).

### 14.5 Clé absente

L'ancien `getOrCreateDbKey()` créait une clé neuve si la lecture renvoyait `null`. Comportement actuel : si le fichier de base existe et que l'enveloppe de la clé est absente (`main.dart`, avant tout PIN) ou inutilisable (au déverrouillage), rien n'est créé et l'application affiche « Données illisibles ». L'écran propose la restauration d'une sauvegarde ou la réessai de la lecture. Il ne supprime ni ne remplace jamais la base. Une clé n'est créée qu'à la première installation (aucun fichier de base).

### 14.6 Tests de compatibilité

- Dossier `test/fixtures/ksbak/` : un `.ksbak` par `formatVersion` publié, avec son pass de test et ses compteurs attendus.
- Un test restaure chaque fixture sur une base vierge et compare les compteurs (`Recensement`).
- Un test restaure une fixture avec une base locale produite par l'ancienne version des clés (avant migration) et avec la nouvelle.
- Un test interrompt la migration des médias à chaque étape et vérifie l'export et la reprise.
