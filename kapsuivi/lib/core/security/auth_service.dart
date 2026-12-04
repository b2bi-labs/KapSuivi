import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';
import '../constants/app_constants.dart';
import 'encryption_service.dart';

enum AuthState { unauthenticated, authenticated, locked }

/// Issue d'une tentative de connexion par PIN.
enum ResultatConnexion {
  ok,

  /// PIN erroné : compte comme un essai.
  pinIncorrect,

  /// Blocage temporaire en cours : le PIN n'est pas examiné.
  bloque,

  /// Clé introuvable ou abîmée : ne compte pas comme un essai (écran
  /// « Données illisibles »).
  cleInutilisable,
}

/// Authentification locale : PIN, biométrie, verrouillage persistant et session.
class AuthService {
  AuthService(this._encryption);

  final EncryptionService _encryption;
  final _storage = const FlutterSecureStorage(
    // resetOnError à false : voir EncryptionService.
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
      resetOnError: false,
    ),
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
  );
  final _localAuth = LocalAuthentication();

  AuthState _state = AuthState.unauthenticated;
  int _failedAttempts = 0;
  DateTime? _lockoutUntil;
  Future<void>? _initializationFuture;

  // Délai avant verrouillage différé (après une capture)
  static const int delayedLockMinutes = 10;
  Timer? _delayedLockTimer;

  AuthState get state => _state;
  bool get isAuthenticated => _state == AuthState.authenticated;
  int get failedAttempts => _failedAttempts;
  /// Vrai tant que le blocage temporaire après trop d'échecs est en cours. Le
  /// blocage prend fin de lui-même à l'échéance (sans attendre une nouvelle
  /// tentative), pour que l'interface se débloque seule.
  bool get isLocked =>
      _state == AuthState.locked &&
      (_lockoutUntil == null || blocageRestant != null);

  /// Durée restante du blocage temporaire, ou `null` s'il n'y en a pas.
  Duration? get blocageRestant {
    final until = _lockoutUntil;
    if (until == null) return null;
    final reste = until.difference(DateTime.now());
    return reste.isNegative || reste == Duration.zero ? null : reste;
  }

  /// Charge l'état de sécurité persistant une seule fois par instance.
  Future<void> initialize() {
    return _initializationFuture ??= _loadPersistedSecurityState();
  }

  // ── PIN ─────────────────────────────────────────────────────────────────

  Future<bool> get hasPinConfigured => _encryption.hasPinSet();

  /// Vrai quand la clé est en mémoire (PIN saisi depuis le lancement) : seul
  /// cas où la biométrie est acceptée.
  bool get cleEnMemoire => _encryption.deverrouille;

  /// Crée la clé maître et son enveloppe avec [pin] (premier lancement). Le PIN
  /// est passé en octets : l'appelant l'efface après l'appel.
  Future<void> setupPin(Uint8List pin) async {
    if (!pinValide(pin)) {
      throw FormatException(
          'Le PIN doit contenir ${AppConstants.pinLength} chiffres.');
    }
    await _encryption.creerCle(pin);
    await _clearFailedAttempts();
  }

  /// Vrai si [pin] est composé d'exactement [AppConstants.pinLength] chiffres.
  static bool pinValide(Uint8List pin) =>
      pin.length == AppConstants.pinLength &&
      pin.every((c) => c >= 0x30 && c <= 0x39);

  /// Vérifie le PIN. **Démarrage à froid** (clé pas encore en mémoire) :
  /// dérivation complète et ouverture de l'enveloppe ; **ensuite** : vérificateur
  /// éphémère, sans dérivation. Seul un PIN erroné compte comme un essai.
  Future<ResultatConnexion> authenticateWithPin(Uint8List pin) async {
    await initialize();
    if (await _isLockoutActive()) return ResultatConnexion.bloque;

    final resultat = await _verifier(pin);
    if (resultat == ResultatDeverrouillage.cleInutilisable) {
      // Pas un essai : le PIN n'est pas en cause.
      return ResultatConnexion.cleInutilisable;
    }
    if (resultat == ResultatDeverrouillage.ok) {
      await _clearFailedAttempts();
      _state = AuthState.authenticated;
      await _updateLastActivity();
      return ResultatConnexion.ok;
    }

    _failedAttempts++;
    if (_failedAttempts >= AppConstants.pinMaxAttempts) {
      _lockoutUntil = DateTime.now().add(
        const Duration(minutes: AppConstants.pinLockoutMinutes),
      );
      _state = AuthState.locked;
    }
    await _persistFailedAttempts();
    return ResultatConnexion.pinIncorrect;
  }

  Future<ResultatDeverrouillage> _verifier(Uint8List pin) async {
    if (_encryption.deverrouille) {
      return _encryption.verifierPinAChaud(pin)
          ? ResultatDeverrouillage.ok
          : ResultatDeverrouillage.pinIncorrect;
    }
    return _encryption.deverrouiller(pin);
  }

  /// Change le PIN **sans changer la session**. L'ancien PIN compte dans le même
  /// compteur d'échecs et le même blocage que la connexion. Le nouveau doit
  /// avoir [AppConstants.pinLength] chiffres et différer de l'ancien
  /// ([FormatException] sinon). Écriture atomique : voir
  /// `EncryptionService.changerPin`.
  Future<ResultatConnexion> changerPin({
    required Uint8List ancien,
    required Uint8List nouveau,
  }) async {
    if (!pinValide(nouveau)) {
      throw FormatException(
          'Le PIN doit contenir ${AppConstants.pinLength} chiffres.');
    }
    if (ancien.length == nouveau.length &&
        List.generate(ancien.length, (i) => ancien[i] ^ nouveau[i])
            .every((x) => x == 0)) {
      throw const FormatException(
          'Le nouveau PIN doit être différent de l\'ancien.');
    }
    await initialize();
    final etatAvant = _state;
    try {
      if (await _isLockoutActive()) return ResultatConnexion.bloque;
      // Vérification à chaud d'abord : un mauvais PIN est refusé sans dériver.
      if (_encryption.deverrouille && !_encryption.verifierPinAChaud(ancien)) {
        return await _compterEchec();
      }
      final r = await _encryption.changerPin(ancien: ancien, nouveau: nouveau);
      switch (r) {
        case ResultatDeverrouillage.ok:
          await _clearFailedAttempts();
          return ResultatConnexion.ok;
        case ResultatDeverrouillage.cleInutilisable:
          return ResultatConnexion.cleInutilisable;
        case ResultatDeverrouillage.pinIncorrect:
          return await _compterEchec();
      }
    } finally {
      _state = etatAvant;
    }
  }

  Future<ResultatConnexion> _compterEchec() async {
    _failedAttempts++;
    if (_failedAttempts >= AppConstants.pinMaxAttempts) {
      _lockoutUntil = DateTime.now().add(
        const Duration(minutes: AppConstants.pinLockoutMinutes),
      );
    }
    await _persistFailedAttempts();
    return ResultatConnexion.pinIncorrect;
  }

  /// Revalide le PIN pour une opération sensible (sauvegarde, restauration,
  /// clé de sauvegarde) **sans changer la session** : mêmes compteur d'échecs et
  /// même blocage que la connexion (Requirement 4.3 de la spec sauvegarde).
  Future<bool> revaliderPin(Uint8List pin) async {
    await initialize();
    final etatAvant = _state;
    try {
      if (await _isLockoutActive()) return false;
      final resultat = await _verifier(pin);
      if (resultat == ResultatDeverrouillage.cleInutilisable) return false;
      if (resultat == ResultatDeverrouillage.ok) {
        await _clearFailedAttempts();
        return true;
      }
      _failedAttempts++;
      if (_failedAttempts >= AppConstants.pinMaxAttempts) {
        _lockoutUntil = DateTime.now().add(
          const Duration(minutes: AppConstants.pinLockoutMinutes),
        );
      }
      await _persistFailedAttempts();
      return false;
    } finally {
      // _isLockoutActive et _clearFailedAttempts modifient l'état : la
      // session en cours ne doit pas en être affectée.
      _state = etatAvant;
    }
  }

  /// Essais restants avant le blocage temporaire.
  int get tentativesRestantes =>
      (AppConstants.pinMaxAttempts - _failedAttempts).clamp(0, AppConstants.pinMaxAttempts);

  /// Vrai si le blocage temporaire est en cours.
  bool get pinBloque =>
      _failedAttempts >= AppConstants.pinMaxAttempts ||
      (_lockoutUntil?.isAfter(DateTime.now()) ?? false);

  // ── Biométrie ────────────────────────────────────────────────────────────

  Future<bool> get isBiometricAvailable async {
    final canCheck = await _localAuth.canCheckBiometrics;
    final isDeviceSupported = await _localAuth.isDeviceSupported();
    return canCheck && isDeviceSupported;
  }

  Future<bool> get isBiometricEnabled async {
    final val = await _storage.read(key: AppConstants.keyBiometricEnabled);
    return val == 'true';
  }

  Future<void> setBiometricEnabled(bool enabled) async {
    await _storage.write(
      key: AppConstants.keyBiometricEnabled,
      value: enabled.toString(),
    );
  }

  /// Biométrie acceptée **uniquement** quand la clé est déjà en mémoire (après
  /// un PIN au démarrage à froid) : elle ne peut pas ouvrir l'enveloppe.
  Future<bool> authenticateWithBiometrics() async {
    await initialize();
    if (!_encryption.deverrouille) return false;
    if (await _isLockoutActive()) return false;
    try {
      final success = await _localAuth.authenticate(
        localizedReason: 'Déverrouillez KapSuivi',
        options: const AuthenticationOptions(
          // Biométrie seule : pas de repli sur le code de l'appareil, sinon
          // quiconque connaît le code de l'appareil ouvrirait les données.
          biometricOnly: true,
          stickyAuth: true,
        ),
      );
      if (success) {
        await _clearFailedAttempts();
        _state = AuthState.authenticated;
        await _updateLastActivity();
      }
      return success;
    } catch (_) {
      return false;
    }
  }

  // ── Session ──────────────────────────────────────────────────────────────

  /// Retourne true lorsque la session est absente ou expirée.
  Future<bool> checkSessionTimeout() async {
    await initialize();
    final lastStr = await _storage.read(key: AppConstants.keyLastActivity);
    if (lastStr == null) {
      _state = AuthState.unauthenticated;
      return true;
    }
    final last = DateTime.tryParse(lastStr);
    if (last == null ||
        DateTime.now().difference(last).inMinutes >=
            AppConstants.sessionTimeoutMinutes) {
      lockSession();
      return true;
    }
    return false;
  }

  Future<void> updateActivity() async {
    if (!isAuthenticated) return;
    final expired = await checkSessionTimeout();
    if (!expired) await _updateLastActivity();
  }

  /// Verrouille immédiatement la session lorsque l'application quitte le
  /// premier plan. Les données restent protégées même avant le timeout.
  void lockSession() {
    cancelDelayedLock();
    _state = AuthState.unauthenticated;
  }

  /// Programme un verrouillage différé après 10 minutes.
  /// Appelé à chaque passage en arrière-plan (paused/inactive) : la session
  /// n'est pas verrouillée immédiatement, ce qui laisse les captures
  /// caméra/galerie se dérouler et évite les verrouillages intempestifs lors
  /// de courtes interruptions. Si l'utilisateur revient avant le délai, le
  /// verrouillage est annulé.
  void scheduleDelayedLock() {
    cancelDelayedLock();
    _delayedLockTimer = Timer(
      const Duration(minutes: delayedLockMinutes),
      () {
        if (!isAuthenticated) return;
        lockSession();
        // Prévient l'interface : fenêtre encore visible mais sans le focus.
        onVerrouillageAutomatique?.call();
      },
    );
  }

  /// Appelé quand un verrouillage automatique (minuteur) vient d'avoir lieu.
  void Function()? onVerrouillageAutomatique;

  /// Début de la mise en arrière-plan en cours (null = au premier plan).
  /// Sert à décider du verrouillage au retour **d'après l'horloge**, car le
  /// `Timer` n'est pas fiable : le système peut suspendre le processus, et le
  /// minuteur ne s'exécute alors jamais avant le retour.
  DateTime? _arrierePlanDepuis;

  /// L'application quitte le premier plan (paused / inactive / hidden).
  void entrerArrierePlan() {
    _arrierePlanDepuis ??= DateTime.now();
    scheduleDelayedLock();
  }

  /// L'application revient au premier plan. Verrouille la session si elle est
  /// restée en arrière-plan au moins [delayedLockMinutes] minutes, que le
  /// minuteur ait pu s'exécuter ou non. Retourne true si elle a été verrouillée.
  bool revenirPremierPlan({DateTime? maintenant}) {
    final depuis = _arrierePlanDepuis;
    _arrierePlanDepuis = null;
    cancelDelayedLock();
    if (depuis == null) return false;
    final ecoule = (maintenant ?? DateTime.now()).difference(depuis);
    if (ecoule < const Duration(minutes: delayedLockMinutes)) return false;
    if (isAuthenticated) lockSession();
    return true;
  }

  /// Annule le verrouillage différé s'il est programmé.
  void cancelDelayedLock() {
    _delayedLockTimer?.cancel();
    _delayedLockTimer = null;
  }

  /// Retourne true si un verrouillage différé est programmé.
  bool get hasScheduledDelayedLock => _delayedLockTimer?.isActive ?? false;

  void logout() {
    lockSession();
  }

  // ── État persistant des tentatives ────────────────────────────────────────

  Future<void> _loadPersistedSecurityState() async {
    final attempts = await _storage.read(
      key: AppConstants.keyFailedPinAttempts,
    );
    _failedAttempts = int.tryParse(attempts ?? '') ?? 0;

    final lockout = await _storage.read(key: AppConstants.keyPinLockoutUntil);
    _lockoutUntil = lockout == null ? null : DateTime.tryParse(lockout);
    await _isLockoutActive();
  }

  Future<bool> _isLockoutActive() async {
    final until = _lockoutUntil;
    if (until == null) {
      if (_failedAttempts >= AppConstants.pinMaxAttempts) {
        _state = AuthState.locked;
        return true;
      }
      return false;
    }
    if (DateTime.now().isBefore(until)) {
      _state = AuthState.locked;
      return true;
    }
    _lockoutUntil = null;
    _failedAttempts = 0;
    _state = AuthState.unauthenticated;
    await _clearFailedAttempts();
    return false;
  }

  Future<void> _persistFailedAttempts() async {
    await _storage.write(
      key: AppConstants.keyFailedPinAttempts,
      value: _failedAttempts.toString(),
    );
    final until = _lockoutUntil;
    if (until != null) {
      await _storage.write(
        key: AppConstants.keyPinLockoutUntil,
        value: until.toIso8601String(),
      );
    }
  }

  Future<void> _clearFailedAttempts() async {
    _failedAttempts = 0;
    _lockoutUntil = null;
    _state = AuthState.unauthenticated;
    await _storage.delete(key: AppConstants.keyFailedPinAttempts);
    await _storage.delete(key: AppConstants.keyPinLockoutUntil);
  }

  Future<void> _updateLastActivity() async {
    await _storage.write(
      key: AppConstants.keyLastActivity,
      value: DateTime.now().toIso8601String(),
    );
  }
}
