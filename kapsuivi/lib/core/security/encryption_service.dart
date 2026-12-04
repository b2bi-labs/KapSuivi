import 'dart:math';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pointycastle/export.dart';
import '../constants/app_constants.dart';
import 'derivation_pin.dart';
import 'enveloppe_cle.dart';

final encryptionServiceProvider = Provider<EncryptionService>(
  (_) => EncryptionService(),
);

/// La base chiffrée existe mais l'enveloppe de sa clé est introuvable dans le
/// coffre de l'appareil. Aucune clé n'est créée et rien n'est supprimé : la base
/// reste intacte.
class CleDonneesAbsenteException implements Exception {
  const CleDonneesAbsenteException();

  @override
  String toString() =>
      'Clé de chiffrement introuvable alors que la base de données existe.';
}

/// La clé maître est demandée alors que le PIN n'a pas encore été saisi
/// (démarrage à froid) : la base et les médias ne s'ouvrent qu'après le
/// déverrouillage.
class CleVerrouilleeException implements Exception {
  const CleVerrouilleeException();

  @override
  String toString() => 'La clé n\'est disponible qu\'après la saisie du PIN.';
}

/// Résultat d'un déverrouillage par le PIN. Seul [pinIncorrect] compte comme un
/// essai ; [cleInutilisable] mène à l'écran « Données illisibles ».
enum ResultatDeverrouillage { ok, pinIncorrect, cleInutilisable }

/// Étapes d'un changement de PIN (pour simuler une interruption en test).
enum EtapeChangementPin {
  apresVerificationAncien,
  apresEcritureSuivante,
  apresRelectureSuivante,
  apresRemplacement,
}

/// Clé maître de l'appareil et chiffrement.
///
/// La clé maître (256 bits, aléatoire) n'est jamais rangée en clair : le coffre
/// de l'appareil (Keystore Android / DPAPI Windows / Keychain iOS, via
/// `flutter_secure_storage`) ne garde que son **enveloppe**, chiffrée par une clé
/// dérivée du PIN ([EnveloppeCle]). Au démarrage à froid, seul le PIN la rend
/// disponible ([deverrouiller]) ; elle reste ensuite en mémoire, en **un seul
/// exemplaire** ([cleMaitre]).
class EncryptionService {
  EncryptionService({
    DerivationPin? derivation,
    int iterations = EnveloppeCle.iterationsParDefaut,
    int iterationsMin = EnveloppeCle.iterationsParDefaut,
  })  : _derivation = derivation ?? derivationPinParDefaut,
        _iterations = iterations,
        _iterationsMin = iterationsMin;

  final DerivationPin _derivation;
  final int _iterations;
  final int _iterationsMin;

  static const _storage = FlutterSecureStorage(
    // resetOnError à false : une erreur du Keystore ne doit JAMAIS effacer les
    // secrets en silence (la clé de la base serait perdue).
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
      resetOnError: false,
    ),
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
  );

  // ── Clé en mémoire ───────────────────────────────────────────────────────

  Uint8List? _cleMaitre;

  /// Vérificateur éphémère du PIN (déverrouillage à chaud, revalidation) :
  /// HMAC-SHA256 du PIN avec une clé aléatoire de la session. Jamais écrit.
  Uint8List? _cleVerificateur;
  Uint8List? _verificateur;

  /// Vrai quand la clé maître est en mémoire (PIN saisi depuis le lancement).
  bool get deverrouille => _cleMaitre != null;

  /// La clé maître, **sans copie** (ne pas la modifier ni la conserver
  /// ailleurs). Lève [CleVerrouilleeException] avant la saisie du PIN.
  Uint8List get cleMaitre {
    final cle = _cleMaitre;
    if (cle == null) throw const CleVerrouilleeException();
    return cle;
  }

  /// Installe directement une clé maître en mémoire, sans PIN ni coffre.
  @visibleForTesting
  void definirCleMaitre(Uint8List cle) => _installer(cle, null);

  // ── Enveloppe ────────────────────────────────────────────────────────────

  /// Vrai si une enveloppe est rangée (PIN déjà créé). Lève si le coffre est en
  /// erreur.
  Future<bool> hasEnveloppe() async =>
      (await _storage.read(key: AppConstants.keyCleEnveloppe)) != null;

  /// Indique si un PIN a déjà été défini.
  Future<bool> hasPinSet() => hasEnveloppe();

  /// Première installation : crée la clé maître, l'enveloppe avec [pin], la
  /// range, la relit pour la vérifier, puis garde la clé en mémoire. Refuse de
  /// remplacer une enveloppe existante.
  Future<void> creerCle(Uint8List pin) async {
    if (await hasEnveloppe()) {
      throw StateError('Une clé existe déjà : elle ne peut pas être recréée.');
    }
    final cle = _aleatoire(EnveloppeCle.tailleCle);
    try {
      final enveloppe = await EnveloppeCle.sceller(
        cleMaitre: cle,
        pin: pin,
        derivation: _derivation,
        iterations: _iterations,
      );
      await _storage.write(
        key: AppConstants.keyCleEnveloppe,
        value: EnveloppeCle.versValeurStockee(enveloppe),
      );
      final relue = await _lire(AppConstants.keyCleEnveloppe);
      if (!_egaux(relue, enveloppe)) {
        await _storage.delete(key: AppConstants.keyCleEnveloppe);
        throw StateError('Le coffre de l\'appareil n\'a pas conservé la clé.');
      }
    } catch (_) {
      cle.fillRange(0, cle.length, 0);
      rethrow;
    }
    _installer(cle, pin);
  }

  /// Démarrage à froid : dérive la clé du PIN et ouvre l'enveloppe.
  Future<ResultatDeverrouillage> deverrouiller(Uint8List pin) async {
    Uint8List? principale;
    try {
      principale = await _lire(AppConstants.keyCleEnveloppe);
    } catch (_) {
      // Absente, abîmée, coffre vide ou en erreur : on regarde quand même s'il
      // reste une enveloppe de changement de PIN exploitable.
      principale = null;
    }

    final r = principale == null
        ? (cle: null, inutilisable: true)
        : await _essayer(principale, pin);
    if (r.cle != null) {
      _installer(r.cle!, pin);
      // Un changement de PIN interrompu avait laissé une enveloppe suivante :
      // l'ancien PIN est bon, la tentative de changement est abandonnée.
      await _supprimerSuivante();
      return ResultatDeverrouillage.ok;
    }

    // Changement de PIN interrompu après l'écriture de la nouvelle enveloppe
    // mais avant le remplacement de l'ancienne : le nouveau PIN est valable.
    final suivante = await _lireSuivanteOuNull();
    if (suivante != null) {
      final s = await _essayer(suivante, pin);
      if (s.cle != null) {
        try {
          await _storage.write(
            key: AppConstants.keyCleEnveloppe,
            value: EnveloppeCle.versValeurStockee(suivante),
          );
          await _supprimerSuivante();
        } catch (_) {
          // Sera repris au prochain démarrage.
        }
        _installer(s.cle!, pin);
        return ResultatDeverrouillage.ok;
      }
    }
    return r.inutilisable
        ? ResultatDeverrouillage.cleInutilisable
        : ResultatDeverrouillage.pinIncorrect;
  }

  /// Vérifie [pin] **sans dériver** : comparaison en temps constant avec le
  /// vérificateur de la session (déverrouillage à chaud, revalidation). Faux si
  /// la clé n'est pas en mémoire.
  bool verifierPinAChaud(Uint8List pin) {
    final cle = _cleVerificateur;
    final attendu = _verificateur;
    if (cle == null || attendu == null) return false;
    return _egaux(_hmac(cle, pin), attendu);
  }

  /// Change le PIN. L'ancien est vérifié par une **dérivation complète**.
  ///
  /// Ordre (aucune étape ne laisse un état inutilisable) : écrire la nouvelle
  /// enveloppe à côté de l'ancienne, la relire et l'ouvrir avec le nouveau PIN,
  /// **puis** remplacer l'ancienne, enfin supprimer la copie. Un arrêt à
  /// n'importe quel moment laisse un PIN valable (l'ancien ou le nouveau).
  Future<ResultatDeverrouillage> changerPin({
    required Uint8List ancien,
    required Uint8List nouveau,
  }) async {
    final cle = cleMaitre;
    final Uint8List courante;
    try {
      courante = await _lire(AppConstants.keyCleEnveloppe);
    } catch (_) {
      return ResultatDeverrouillage.cleInutilisable;
    }
    final r = await _essayer(courante, ancien);
    if (r.cle == null) {
      return r.inutilisable
          ? ResultatDeverrouillage.cleInutilisable
          : ResultatDeverrouillage.pinIncorrect;
    }
    r.cle!.fillRange(0, r.cle!.length, 0);
    await _interrompre(EtapeChangementPin.apresVerificationAncien);

    final nouvelle = await EnveloppeCle.sceller(
      cleMaitre: cle,
      pin: nouveau,
      derivation: _derivation,
      iterations: _iterations,
    );
    await _storage.write(
      key: AppConstants.keyCleEnveloppeSuivante,
      value: EnveloppeCle.versValeurStockee(nouvelle),
    );
    await _interrompre(EtapeChangementPin.apresEcritureSuivante);

    final relue = await _lire(AppConstants.keyCleEnveloppeSuivante);
    final verifiee = await _essayer(relue, nouveau);
    if (verifiee.cle == null || !_egaux(verifiee.cle!, cle)) {
      await _supprimerSuivante();
      throw StateError('La nouvelle enveloppe n\'a pas pu être vérifiée.');
    }
    verifiee.cle!.fillRange(0, verifiee.cle!.length, 0);
    await _interrompre(EtapeChangementPin.apresRelectureSuivante);

    await _storage.write(
      key: AppConstants.keyCleEnveloppe,
      value: EnveloppeCle.versValeurStockee(relue),
    );
    await _interrompre(EtapeChangementPin.apresRemplacement);
    await _supprimerSuivante();
    _installerVerificateur(nouveau);
    return ResultatDeverrouillage.ok;
  }

  /// Simule un arrêt à une étape du changement de PIN (tests).
  @visibleForTesting
  Future<void> Function(EtapeChangementPin etape)? interruption;

  Future<void> _interrompre(EtapeChangementPin etape) async =>
      interruption?.call(etape);

  // ── Internes enveloppe ───────────────────────────────────────────────────

  Future<Uint8List> _lire(String cle) async {
    final valeur = await _storage.read(key: cle);
    if (valeur == null) {
      throw const EnveloppeInutilisableException('absente');
    }
    return EnveloppeCle.depuisValeurStockee(valeur);
  }

  Future<Uint8List?> _lireSuivanteOuNull() async {
    try {
      return await _lire(AppConstants.keyCleEnveloppeSuivante);
    } catch (_) {
      return null;
    }
  }

  Future<void> _supprimerSuivante() async {
    try {
      await _storage.delete(key: AppConstants.keyCleEnveloppeSuivante);
    } catch (_) {}
  }

  Future<({Uint8List? cle, bool inutilisable})> _essayer(
    Uint8List enveloppe,
    Uint8List pin,
  ) async {
    try {
      final cle = await EnveloppeCle.ouvrir(
        enveloppe: enveloppe,
        pin: pin,
        derivation: _derivation,
        iterationsMin: _iterationsMin,
      );
      return (cle: cle, inutilisable: false);
    } on PinIncorrectException {
      return (cle: null, inutilisable: false);
    } on EnveloppeInutilisableException {
      return (cle: null, inutilisable: true);
    }
  }

  void _installer(Uint8List cle, Uint8List? pin) {
    final ancienne = _cleMaitre;
    if (ancienne != null && !identical(ancienne, cle)) {
      ancienne.fillRange(0, ancienne.length, 0);
    }
    _cleMaitre = cle;
    if (pin == null) {
      _cleVerificateur = null;
      _verificateur = null;
    } else {
      _installerVerificateur(pin);
    }
  }

  void _installerVerificateur(Uint8List pin) {
    final cle = _aleatoire(32);
    _cleVerificateur = cle;
    _verificateur = _hmac(cle, pin);
  }

  static Uint8List _hmac(Uint8List cle, Uint8List donnees) {
    final mac = HMac(SHA256Digest(), 64)..init(KeyParameter(cle));
    return mac.process(donnees);
  }

  // ── Chiffrement fichiers (anciens formats AES-GCM) ───────────────────────

  /// Chiffre des données en AES-256-GCM. Retourne [iv (12) + ciphertext + tag (16)].
  ///
  /// [aad] : données associées authentifiées sans être chiffrées (vide par
  /// défaut, comme dans l'ancien format des fichiers .enc).
  Uint8List encryptBytes(Uint8List plaintext, Uint8List key, {Uint8List? aad}) {
    final iv = _aleatoire(12);
    final cipher = GCMBlockCipher(AESEngine())
      ..init(
        true,
        AEADParameters(KeyParameter(key), 128, iv, aad ?? Uint8List(0)),
      );
    final ciphertext = cipher.process(plaintext);
    // Format : iv (12) + ciphertext+tag (n+16)
    return Uint8List.fromList([...iv, ...ciphertext]);
  }

  /// Déchiffre des données AES-256-GCM (format iv+tag+ciphertext).
  Uint8List decryptBytes(Uint8List encrypted, Uint8List key, {Uint8List? aad}) {
    final iv = encrypted.sublist(0, 12);
    final ciphertext = encrypted.sublist(12);
    final cipher = GCMBlockCipher(AESEngine())
      ..init(
        false,
        AEADParameters(KeyParameter(key), 128, iv, aad ?? Uint8List(0)),
      );
    return cipher.process(ciphertext);
  }

  // ── Utilitaires privés ───────────────────────────────────────────────────

  static Uint8List _aleatoire(int longueur) {
    final rng = Random.secure();
    return Uint8List.fromList(List.generate(longueur, (_) => rng.nextInt(256)));
  }

  /// Comparaison en temps constant.
  static bool _egaux(Uint8List a, Uint8List b) {
    if (a.length != b.length) return false;
    var resultat = 0;
    for (var i = 0; i < a.length; i++) {
      resultat |= a[i] ^ b[i];
    }
    return resultat == 0;
  }
}
