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
  "enTeteFlux": "base64 (24 octets, sortie de secretstream_init_push)",
  "tailleMessage": 1048576
}
```

Aucun nom, aucune date, aucun compteur n'est en clair.

### 3.2 Corps chiffré

- Chiffrement : `crypto_secretstream_xchacha20poly1305` (libsodium), par messages.
- Données associées de chaque message : l'en-tête complet (`[marque][version][longueur][JSON]`).
- Le dernier message porte le tag `FINAL`. Un flux sans tag final est tronqué.
- Premier message : métadonnées (JSON) :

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

- Messages suivants : le flux en clair (section 3.3), découpé en messages de `tailleMessage` octets.

### 3.3 Flux en clair

Suite d'entrées, chacune précédée de sa longueur de chemin, de sa longueur de contenu et de son chemin :

```
[ longueur du chemin (2, BE) ][ chemin UTF-8 ][ longueur du contenu (8, BE) ][ contenu ]
```

Chemins autorisés : `db/kapsuivi_db.sqlite`, `media/<chemin relatif>`, `body_charts/<fichier>`. À la lecture, un chemin est rejeté s'il est absolu, contient `..`, contient `\`, ou sort de ces préfixes. Une longueur de contenu incohérente avec la taille annoncée rejette le fichier.

Ce format est une structure simple, sans dépendance. Un tar serait une alternative si l'on veut inspecter le contenu avec des outils standards.

### 3.4 Dérivation de la clé

```
clé = crypto_generichash(32, message = sel ‖ "KSBK v1 clé", key = pass16)
```

- `pass16` : les 16 octets décodés du pass, et non la chaîne Base32.
- `sel` : 16 octets aléatoires par fichier.
- La somme de contrôle n'entre pas dans la dérivation.

Ces briques (BLAKE2b keyed, secretstream) sont standard. Elles ne remplacent pas une relecture externe du format avant mise en production.

## 4. Recensement

`Recensement` est la seule implémentation du périmètre. Elle sert à l'export, au calcul des compteurs à l'export, et au recalcul des compteurs à la restauration.

### 4.1 Périmètre

- Inclus : patients (y compris archivés), traitements, bilans, modèles, scores, fonds non masqués, fonds masqués référencés, médias référencés.
- Exclus : fonds masqués non référencés, médias orphelins, lignes orphelines, éléments supprimés.

Les éléments masqués et supprimés sont définis par les colonnes existantes. Le masquage n'existe que pour les fonds de body chart (`FondBodyChart`, masquage logique). Les autres entités sont supprimées physiquement.

### 4.2 Références de médias

Les références sont recensées dans :
- `patients.avatar_path` ;
- `praticiens.signature_path` ;
- `fonds_body_chart.image_path` ;
- les identifiants de médias contenus dans `bilan_valeurs` (champ `valeurData`, JSON) ;
- toute autre colonne ou JSON qui contient un chemin ou un uuid de média, à recenser en tâche préalable.

Un test d'exhaustivité SHALL vérifier que chaque colonne contenant un chemin de média est listée. En cas de doute, le média est conservé.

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
3. Instantané : la base est copiée en clair dans un fichier temporaire, par `ATTACH` avec une clé vide puis `sqlcipher_export` (P1). La copie est faite dans une transaction de lecture pour être cohérente.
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
| P2 | `secretstream` et `crypto_generichash` via les liaisons Dart de libsodium, sur Android, iOS et Windows, sur un fichier de 200 Mo | construction native OK sur les trois plateformes, tag final détecte la troncature, mémoire bornée |
| P3 | `FilePicker.saveFile` avec octets sur Android et iOS, pour une sauvegarde de taille réaliste | pas de dépassement mémoire, fichier complet |
| P4 | `mobile_scanner` sur Android et iOS, avec une fiche imprimée | lecture correcte du QR |
| P5 | Toast Windows avec barre de progression mise à jour, application non empaquetée | toast visible, barre mise à jour, remplacée par le résultat |
| P6 | Service de premier plan `dataSync` sur Android 14 et plus | l'opération continue en arrière-plan, notification visible |
| P7 | Durabilité des renommages après coupure d'alimentation | observation sur appareil, sans garantie : le risque est documenté |

## 12. Dépendances

| Paquet | Usage | Statut |
|---|---|---|
| `libsodium` (liaisons Dart, à choisir) | `secretstream`, `crypto_generichash` | à prototyper (P2) |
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
- **Plaintext transitoire.** L'instantané de l'export et la base préparée existent en clair ou chiffrés selon l'étape. Les fichiers temporaires sont supprimés dans un `finally`. Une coupure brutale peut les laisser : le démarrage les supprime (Requirement 10.6).
- **Durabilité.** Une coupure d'alimentation peut interrompre des renommages non persistés. Le design repose sur la cohérence au lancement, pas sur une garantie de durabilité (P7).
- **Espace.** Le pic est égal à l'espace des données actuelles (mis de côté) plus celui des médias restaurés (préparés). Le contrôle se fait avant toute modification.
- **Pass.** Le secret est synchronisé vers tous les spokes. Un appareil révoqué garde les pass déjà reçus. La fiche imprimée contient le secret en clair.
- **Revalidation du PIN.** Elle est une vérification de l'interface. La clé de base reste accessible à l'app sur l'appareil.
- **Format maison.** Le format est simple mais nouveau. Une relecture externe est nécessaire avant mise en production.
- **Migration de clés pendant une restauration en attente.** Voir §14.3 : `bak_kapsuivi_db.sqlite` reste chiffrée avec l'ancienne clé tant que la décision n'est pas prise.
- **Fichier `.enc` à moitié migré.** Voir §14.4 : sans octet de version et lecture à double clé, un plantage rend l'export partiel.
- **Clé absente.** Générer silencieusement une clé neuve sur une base existante la rend illisible (comportement actuel de `getOrCreateDbKey()`). Voir §14.5.

## 14. Clés de l'appareil, migrations et compatibilité

Ce chapitre implémente le Requirement 16. Le fichier `.ksbak` ne contient aucune clé de l'appareil (§3.4) : seul le code qui lit et écrit les données de l'appareil dépend des clés.

### 14.1 `GestionnaireCles`

| Méthode | Rôle |
|---|---|
| `clePourBase()` | clé SQLCipher courante (32 octets) |
| `clePourMedias()` | clé AES-GCM courante des fichiers `.enc` |
| `ancienneClePourMedias()` | clé précédente, seulement pendant une migration (nulle sinon) |
| `etat()` | `ok`, `absente` (base présente, clé absente), `migrationEnCours` |
| `nouvelleCleEnAttente()` | clé neuve pour une restauration sur base illisible (§6.2) |

Aujourd'hui `clePourBase()` et `clePourMedias()` renvoient la même clé (`EncryptionService.getOrCreateDbKey()`). Introduire l'interface avant d'écrire l'export permet de changer la dérivation plus tard (HKDF, enveloppement par le PIN) sans toucher à l'export ni à la restauration.

### 14.2 Format `.enc`

Nouveau format : `[version (1)][iv (12)][ciphertext+tag]`. Version 0 : format actuel, sans octet de version, détecté par essai de déchiffrement (les fichiers existants n'ont pas d'en-tête). La lecture accepte les deux, l'écriture produit toujours la version courante.

### 14.3 Ordre au lancement

1. Traitement du marqueur de restauration (§7). Il ne dépend d'aucune clé : il ne fait que des renommages et suppressions de fichiers.
2. Si un marqueur ou un `bak_*` subsiste (état `reussie`), l'écran de confirmation est affiché et **aucune migration de clé ou de format ne s'exécute**.
3. Après déverrouillage, `GestionnaireCles.etat()` : `absente` mène à l'écran « Données illisibles » (§14.5).
4. Sinon, migrations éventuelles (§14.4), précédées de la proposition de sauvegarde (Requirement 16.6).

Si la clé de la base est enveloppée par le PIN, la base ne s'ouvre qu'après déverrouillage. L'écran de confirmation (Requirement 9.1) s'affiche donc « après déverrouillage », ce qu'il prévoit déjà.

### 14.4 Migration des médias vers une sous-clé

- Un état de migration est tenu dans un fichier `migration_cles.json`, écrit atomiquement comme le marqueur.
- Pour chaque `.enc` : lecture avec la clé courante, puis l'ancienne ; écriture `.tmp` au nouveau format ; relecture et comparaison de l'empreinte du clair ; renommage. L'ancien fichier n'existe plus qu'après ce renommage (le renommage remplace atomiquement).
- Interrompue, la migration reprend au lancement suivant : un fichier déjà au nouveau format est ignoré.
- L'ancienne clé n'est supprimée du secure storage qu'une fois tous les fichiers relus avec la nouvelle clé, et la base ouverte avec la nouvelle clé.
- Un export lancé pendant la migration lit chaque fichier avec les deux clés (§5, étape 6).

### 14.5 Clé absente

`getOrCreateDbKey()` crée aujourd'hui une clé neuve si la lecture renvoie `null`. Le nouveau comportement : si le fichier de base existe et que la clé est absente, `GestionnaireCles` renvoie l'état `absente`, ne crée rien, et l'application affiche « Données illisibles ». L'écran propose la restauration d'une sauvegarde ou la réessai de la lecture. Il ne supprime ni ne remplace jamais la base. Une clé n'est créée qu'à la première installation (aucun fichier de base).

### 14.6 Tests de compatibilité

- Dossier `test/fixtures/ksbak/` : un `.ksbak` par `formatVersion` publié, avec son pass de test et ses compteurs attendus.
- Un test restaure chaque fixture sur une base vierge et compare les compteurs (`Recensement`).
- Un test restaure une fixture avec une base locale produite par l'ancienne version des clés (avant migration) et avec la nouvelle.
- Un test interrompt la migration des médias à chaque étape et vérifie l'export et la reprise.
