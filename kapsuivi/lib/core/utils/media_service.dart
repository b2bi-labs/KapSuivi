import 'dart:io';
import 'dart:io' show File, Platform;
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../constants/app_constants.dart';
import '../security/encryption_service.dart';
import '../security/format_enc.dart';
import '../security/gestionnaire_cles.dart';
import 'video_android.dart';

/// Action choisie dans le sélecteur de média.
enum MediaPickerAction { camera, gallery, video, delete, cancelled }

class MediaPickerResult {
  const MediaPickerResult(this.action);
  final MediaPickerAction action;
}

/// Service de gestion des fichiers médias chiffrés (avatars, images/vidéos de
/// bilans, etc.). Tous les fichiers sont chiffrés au repos (ChaCha20-Poly1305, `FormatEnc`) via
/// [EncryptionService], avec l'extension `.enc`.
///
/// Pensé pour être générique : [saveEncrypted] / [readDecrypted] fonctionnent
/// pour n'importe quel type de média (photo, vidéo courte...).
class MediaService {
  MediaService(EncryptionService encryption, {GestionnaireCles? cles})
      : _cles = cles ?? GestionnaireCles(encryption);

  final GestionnaireCles _cles;
  static final _picker = ImagePicker();

  // ── Primitives génériques (chiffrement ChaCha20-Poly1305, voir FormatEnc) ───────────────────────

  // ── Chemins stockés en base ───────────────────────────────────────────────
  //
  // Les chemins de médias enregistrés en base sont **relatifs**, avec `/` comme
  // séparateur, quelle que soit la plateforme (spec sauvegarde-restauration,
  // R15.2) : une sauvegarde restaurée sur un autre appareil les retrouve.
  //  - média chiffré : relatif à `<Application Support>/media/`
  //    (ex. `avatars/<uuid>.enc`) ;
  //  - fichier non chiffré : relatif à `<Application Support>/`
  //    (ex. `body_charts/<uuid>.png`).
  // Un chemin absolu est refusé : il ne peut venir que d'une base polluée.

  /// Vrai pour un chemin absolu (Unix, `C:\…`, `C:/…` ou UNC).
  static bool estCheminAbsolu(String chemin) =>
      RegExp(r'^([A-Za-z]:[\\/]|[\\/])').hasMatch(chemin);

  /// Chemin normalisé pour la base : séparateurs `/`.
  static String versCheminStocke(String chemin) => chemin.replaceAll('\\', '/');

  /// Vrai si [chemin] est un chemin **relatif sûr** : non vide, sans segment
  /// vide, `.` ou `..`, sans `\`, `:` ni caractère nul, non absolu. Garde contre
  /// la traversée de dossier (`../`) ou les flux alternatifs NTFS (`:`) quand une
  /// partie du chemin vient d'une entrée non fiable (fichier d'échange
  /// `.ksmodele`, base restaurée).
  static bool cheminRelatifSur(String chemin) {
    if (chemin.isEmpty || chemin.length > 1024) return false;
    if (chemin.contains('\\') ||
        chemin.contains(':') ||
        chemin.contains('\u0000') ||
        chemin.startsWith('/')) {
      return false;
    }
    return !chemin.split('/').any((s) => s.isEmpty || s == '.' || s == '..');
  }

  static void _exigerCheminSur(String chemin) {
    if (!cheminRelatifSur(chemin)) {
      throw ArgumentError.value(chemin, 'chemin', 'Chemin de média refusé.');
    }
  }

  Future<File> _fichierChiffre(String chemin) => _mediaFile(chemin);

  Future<File> _fichierClair(String chemin) async {
    _exigerCheminSur(chemin);
    final base = await getApplicationSupportDirectory();
    return File(p.join(base.path, chemin));
  }

  /// Chiffre [bytes] et les écrit dans `media/<relativePath>.enc`.
  /// Retourne le chemin **relatif** à stocker en base (`<relativePath>.enc`).
  Future<String> saveEncrypted(Uint8List bytes, String relativePath) async {
    final key = await _cles.clePourMedias();
    final encrypted = FormatEnc.chiffrer(bytes, key);
    final stocke = versCheminStocke('$relativePath.enc');
    final dest = await _mediaFile(stocke);
    await dest.parent.create(recursive: true);
    // Écriture atomique : un arrêt en cours d'écriture ne laisse jamais un
    // fichier .enc tronqué à la place de l'ancien.
    final tmp = File('${dest.path}.tmp');
    await tmp.writeAsBytes(encrypted, flush: true);
    await tmp.rename(dest.path);
    return stocke;
  }

  /// Lit et déchiffre le média chiffré désigné par [chemin] (relatif à
  /// `media/`).
  /// Retourne null si le fichier n'existe pas.
  Future<Uint8List?> readDecrypted(String chemin) async {
    final file = await _fichierChiffre(chemin);
    if (!await file.exists()) return null;
    final encrypted = await file.readAsBytes();
    if (encrypted.length < FormatEnc.tailleMin) {
      throw const FormatException('Fichier média chiffré invalide.');
    }
    return FormatEnc.dechiffrer(encrypted, await _cles.clePourMedias());
  }

  /// Déchiffre un média vers un fichier temporaire en clair (utile pour la
  /// lecture vidéo qui exige un chemin de fichier). L'appelant DOIT supprimer
  /// ce fichier après usage.
  Future<File?> _decryptToTempFile(String chemin,
      {required String extension}) async {
    final bytes = await readDecrypted(chemin);
    if (bytes == null) return null;
    final tmpDir = await getTemporaryDirectory();
    final tmp = File(p.join(
      tmpDir.path,
      'media_${DateTime.now().microsecondsSinceEpoch}.$extension',
    ));
    await tmp.writeAsBytes(bytes, flush: true);
    return tmp;
  }

  /// Exécute [action] avec un fichier temporaire déchiffré, puis le supprime
  /// systématiquement, même si la lecture vidéo échoue.
  Future<T?> withDecryptedTempFile<T>(
    String chemin, {
    required String extension,
    required Future<T> Function(File file) action,
  }) async {
    final temp = await _decryptToTempFile(
      chemin,
      extension: extension,
    );
    if (temp == null) return null;
    try {
      return await action(temp);
    } finally {
      try {
        await temp.delete();
      } catch (_) {
        // Le nettoyage sera repris par le système au prochain cycle temporaire.
      }
    }
  }

  /// Supprime les médias déchiffrés (`media_<n>.<ext>`) restés dans le dossier
  /// temporaire après un arrêt brutal. À appeler au démarrage, avant tout
  /// affichage de média. Sans effet, et sans erreur, si rien n'est trouvé.
  static Future<int> nettoyerTemporairesDechiffres() async {
    var supprimes = 0;
    try {
      final tmp = await getTemporaryDirectory();
      if (!await tmp.exists()) return 0;
      final motif = RegExp(r'^media_\d+\.[A-Za-z0-9]+$');
      await for (final e in tmp.list(followLinks: false)) {
        if (e is! File || !motif.hasMatch(p.basename(e.path))) continue;
        try {
          await e.delete();
          supprimes++;
        } catch (_) {
          // Fichier en cours d'utilisation : repris au prochain lancement.
        }
      }
    } catch (_) {
      // Le nettoyage ne doit jamais empêcher le démarrage.
    }
    return supprimes;
  }

  /// Supprime un média chiffré (chemin relatif à `media/`, ou absolu).
  Future<void> deleteMedia(String chemin) async {
    final file = await _fichierChiffre(chemin);
    if (await file.exists()) await file.delete();
  }

  // ── Médias adressés par chemin relatif (médias de bilan) ──────────────────

  /// Lit et déchiffre `media/<relativePath>.enc`. Null si absent.
  Future<Uint8List?> readRelative(String relativePath) =>
      readDecrypted('$relativePath.enc');

  /// Supprime `media/<relativePath>.enc` s'il existe.
  Future<void> deleteRelative(String relativePath) async {
    final file = await _mediaFile('$relativePath.enc');
    if (await file.exists()) await file.delete();
  }

  /// Image choisie : octets (déjà redimensionnés par le sélecteur sur mobile)
  /// et extension en minuscules, sans point.
  static const _extImages = {'jpg', 'jpeg', 'png', 'webp', 'gif'};

  /// Capture ou sélectionne des images pour un bilan : côté max [maxCote] px,
  /// qualité [qualite] %. La galerie accepte la sélection multiple, tronquée à
  /// [max] images. Les fichiers temporaires du sélecteur (mobile) sont
  /// supprimés après lecture, même en cas d'erreur ; sur desktop le fichier
  /// choisi est l'original de l'utilisateur et n'est jamais supprimé.
  ///
  /// [tronque] est vrai si la sélection dépassait [max].
  Future<({List<({Uint8List octets, String ext})> images, bool tronque})>
      choisirImages(
    ImageSource source, {
    required int max,
    int maxCote = 1600,
    int qualite = 85,
  }) async {
    if (max <= 0) {
      return (
        images: const <({Uint8List octets, String ext})>[],
        tronque: false
      );
    }
    final effective = isDesktop ? ImageSource.gallery : source;
    final List<XFile> fichiers;
    var tronque = false;
    if (effective == ImageSource.camera) {
      final f = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: maxCote.toDouble(),
        maxHeight: maxCote.toDouble(),
        imageQuality: qualite,
      );
      fichiers = f == null ? const [] : [f];
    } else {
      final l = await _picker.pickMultiImage(
        maxWidth: maxCote.toDouble(),
        maxHeight: maxCote.toDouble(),
        imageQuality: qualite,
      );
      // `limit` n'est pas fiable sur Android : on tronque nous-mêmes.
      fichiers = l.take(max).toList();
      tronque = l.length > max;
      if (!isDesktop) {
        for (final f in l.skip(max)) {
          try {
            await File(f.path).delete();
          } catch (_) {}
        }
      }
    }
    final resultat = <({Uint8List octets, String ext})>[];
    for (final f in fichiers) {
      try {
        final octets = await File(f.path).readAsBytes();
        final ext = p.extension(f.path).replaceFirst('.', '').toLowerCase();
        resultat.add((
          octets: octets,
          ext: _extImages.contains(ext) ? ext : 'jpg',
        ));
      } finally {
        if (!isDesktop) {
          try {
            await File(f.path).delete();
          } catch (_) {
            // Cache du sélecteur : nettoyé par le système au besoin.
          }
        }
      }
    }
    return (images: resultat, tronque: tronque);
  }

  // ── Fichiers NON chiffrés (fonds de body chart — schémas génériques) ──────

  /// Copie [source] **sans chiffrement** dans `<Application Support>/<subDir>/`
  /// sous le nom `<fileBaseName><ext>` (extension dérivée de [source]).
  /// Réservé aux fichiers **sans donnée patient** (fonds de body chart) : voir
  /// `.kiro/steering/security.md` et le design §9.3. Retourne le chemin
  /// **relatif** à `<Application Support>` (`<subDir>/<fileBaseName><ext>`).
  Future<String> saveUnencrypted(
    File source, {
    required String subDir,
    required String fileBaseName,
  }) async {
    final ext = p.extension(source.path);
    final stocke = versCheminStocke('$subDir/$fileBaseName$ext');
    final dest = await _fichierClair(stocke);
    await dest.parent.create(recursive: true);
    await source.copy(dest.path);
    return stocke;
  }

  /// Écrit [bytes] **sans chiffrement** dans `<Application Support>/<subDir>/`
  /// sous le nom `<fileBaseName><ext>`. Variante de [saveUnencrypted] pour des
  /// octets déjà en mémoire (ex. image d'un fond de body chart décodée depuis
  /// un fichier d'échange base64). Retourne le chemin **relatif** à
  /// `<Application Support>`.
  Future<String> saveUnencryptedBytes(
    Uint8List bytes, {
    required String subDir,
    required String fileBaseName,
    required String ext,
  }) async {
    final stocke = versCheminStocke('$subDir/$fileBaseName$ext');
    final dest = await _fichierClair(stocke);
    await dest.parent.create(recursive: true);
    await dest.writeAsBytes(bytes, flush: true);
    return stocke;
  }

  /// Lit les octets d'un fichier non chiffré (ex. image d'un fond importé pour
  /// l'embarquer en base64 dans un fichier d'échange). [chemin] est relatif à
  /// `<Application Support>` (ou absolu pour une base non encore migrée).
  /// Null si absent.
  Future<Uint8List?> readUnencrypted(String chemin) async {
    final file = await _fichierClair(chemin);
    if (!await file.exists()) return null;
    return file.readAsBytes();
  }

  /// Supprime un fichier non chiffré (ex. fond de body chart importé).
  Future<void> deleteUnencrypted(String chemin) async {
    // Un chemin relatif douteux (hérité d'une base polluée) n'est jamais
    // supprimé : on ne touche à aucun fichier hors du dossier de l'application.
    if (!cheminRelatifSur(chemin)) return;
    final file = await _fichierClair(chemin);
    if (await file.exists()) await file.delete();
  }

  // ── Avatars ──────────────────────────────────────────────────────────────

  /// Capture/sélectionne une image, la chiffre et la sauvegarde.
  /// Retourne le chemin du fichier chiffré, ou null si annulé.
  Future<String?> pickAndSaveAvatar({
    required String patientUuid,
    required ImageSource source,
  }) async {
    final bytes = await choisirImageAvatar(source);
    if (bytes == null) return null;
    return saveAvatarBytes(patientUuid, bytes);
  }

  /// Capture ou sélectionne l'image d'un avatar (512 px au plus) sans la
  /// enregistrer, pour pouvoir la recadrer avant. Null si annulé.
  Future<Uint8List?> choisirImageAvatar(ImageSource source) async {
    // Sur desktop, la caméra n'existe pas : on retombe toujours sur le
    // sélecteur de fichiers (galerie).
    final effectiveSource = isDesktop ? ImageSource.gallery : source;
    final picked = await _picker.pickImage(
      source: effectiveSource,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 85,
    );
    if (picked == null) return null;
    return File(picked.path).readAsBytes();
  }

  /// Chiffre et enregistre [octets] comme avatar du patient. Retourne le
  /// chemin du fichier chiffré.
  Future<String> saveAvatarBytes(String patientUuid, Uint8List octets) =>
      saveEncrypted(octets, 'avatars/$patientUuid');

  /// Charge et déchiffre l'avatar d'un patient pour affichage.
  Future<Uint8List?> loadAvatar(String? avatarPath) async {
    if (avatarPath == null) return null;
    return readDecrypted(avatarPath);
  }

  // ── Signature praticien ───────────────────────────────────────────────────

  /// Enregistre une image de signature (bytes PNG, p. ex. issue d'un dessin)
  /// chiffrée. Retourne le chemin du fichier chiffré.
  Future<String> saveSignatureBytes(Uint8List bytes) {
    return saveEncrypted(bytes, 'signatures/praticien');
  }

  /// Sélectionne une image de signature via le sélecteur de fichiers, la
  /// chiffre et la sauvegarde. Retourne le chemin chiffré, ou null si annulé.
  Future<String?> pickAndSaveSignature() async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 90,
    );
    if (picked == null) return null;
    final bytes = await File(picked.path).readAsBytes();
    return saveSignatureBytes(bytes);
  }

  /// Charge et déchiffre l'image de signature pour affichage.
  Future<Uint8List?> loadSignature(String? signaturePath) async {
    if (signaturePath == null) return null;
    return readDecrypted(signaturePath);
  }

  // ── Internes ───────────────────────────────────────────────────────────

  Future<File> _mediaFile(String relativePath) async {
    _exigerCheminSur(relativePath);
    // Dossier de support de l'application (non visible/synchronisé),
    // cohérent avec l'emplacement de la base de données.
    final base = await getApplicationSupportDirectory();
    return File(p.join(base.path, AppConstants.mediaDir, relativePath));
  }

  // ── Sélecteur de source (UI) ─────────────────────────────────────────────

  /// Affiche un bottom sheet pour choisir caméra, galerie, **vidéo** (Android
  /// seulement : images extraites d'une vidéo de l'appareil) ou suppression.
  /// L'annulation et la suppression sont volontairement distinctes.
  static Future<MediaPickerResult> showSourcePicker(
      BuildContext context, {bool avecSuppression = true}) async {
    final result = await showModalBottomSheet<MediaPickerAction>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 12),
            // Sur desktop (Windows/macOS/Linux), image_picker n'offre pas de
            // caméra : « prendre une photo » ouvrirait juste un sélecteur de
            // fichiers. On ne propose donc qu'une entrée « Choisir une image ».
            if (isDesktop)
              ListTile(
                leading: const Icon(Icons.image_outlined),
                title: const Text('Choisir une image'),
                onTap: () =>
                    Navigator.pop(sheetContext, MediaPickerAction.gallery),
              )
            else ...[
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined),
                title: const Text('Prendre une photo'),
                onTap: () =>
                    Navigator.pop(sheetContext, MediaPickerAction.camera),
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text('Choisir depuis la galerie'),
                onTap: () =>
                    Navigator.pop(sheetContext, MediaPickerAction.gallery),
              ),
            ],
            if (VideoAndroid.disponible)
              ListTile(
                leading: const Icon(Icons.movie_outlined),
                title: const Text('Depuis une vidéo'),
                onTap: () =>
                    Navigator.pop(sheetContext, MediaPickerAction.video),
              ),
            if (avecSuppression)
              ListTile(
                leading: const Icon(Icons.delete_outline, color: Colors.red),
                title: const Text('Supprimer la photo',
                    style: TextStyle(color: Colors.red)),
                onTap: () => Navigator.pop(
                    sheetContext, MediaPickerAction.delete),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    return MediaPickerResult(result ?? MediaPickerAction.cancelled);
  }

  /// True sur les plateformes desktop, où image_picker n'a pas de caméra
  /// native et où `ImageSource.camera` se comporte comme un sélecteur de
  /// fichiers.
  static bool get isDesktop =>
      !kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS);
}

// ── Providers ────────────────────────────────────────────────────────────────

final mediaServiceProvider = Provider<MediaService>((ref) {
  return MediaService(ref.watch(encryptionServiceProvider));
});

/// Charge et déchiffre un avatar à partir de son chemin chiffré.
final avatarBytesProvider =
    FutureProvider.family<Uint8List?, String?>((ref, avatarPath) {
  return ref.watch(mediaServiceProvider).loadAvatar(avatarPath);
});

/// Octets d'un fond de body chart importé (fichier non chiffré), résolus par
/// [MediaService] (chemin relatif à Application Support, ou absolu hérité).
final octetsFondProvider =
    FutureProvider.family<Uint8List?, String>((ref, chemin) {
  return ref.watch(mediaServiceProvider).readUnencrypted(chemin);
});
