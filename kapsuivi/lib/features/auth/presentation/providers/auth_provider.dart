import 'dart:async';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/security/auth_service.dart';
import '../../../../core/security/encryption_service.dart';

// ── Providers de services ────────────────────────────────────────────────────

final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService(ref.watch(encryptionServiceProvider));
});

// ──'Etat d'authentification ──────────────────────────────────────────────────

class AuthNotifier extends ChangeNotifier with WidgetsBindingObserver {
  AuthNotifier(this._authService) {
    WidgetsBinding.instance.addObserver(this);
    unawaited(_authService.initialize());
  }

  final AuthService _authService;
  bool _isAuthenticated = false;

  bool get isAuthenticated => _isAuthenticated;
  bool get isLocked => _authService.isLocked;
  int get failedAttempts => _authService.failedAttempts;

  Future<bool> loginWithPin(String pin) async {
    final success = await _authService.authenticateWithPin(pin);
    _isAuthenticated = success;
    notifyListeners();
    return success;
  }

  /// Configure le PIN au premier lancement puis authentifie immédiatement la
  /// session (l'utilisateur vient de saisir et confirmer son PIN).
  Future<bool> setupPin(String pin) async {
    await _authService.setupPin(pin);
    final success = await _authService.authenticateWithPin(pin);
    _isAuthenticated = success;
    notifyListeners();
    return success;
  }

  Future<bool> loginWithBiometrics() async {
    final success = await _authService.authenticateWithBiometrics();
    _isAuthenticated = success;
    notifyListeners();
    return success;
  }

  void logout() {
    _authService.logout();
    _isAuthenticated = false;
    notifyListeners();
  }

  Future<void> updateActivity() async {
    await _authService.updateActivity();
    if (!_authService.isAuthenticated && _isAuthenticated) {
      _isAuthenticated = false;
      notifyListeners();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      // Mise en arrière-plan (capture ou non) : verrouillage différé de 10 min.
      // L'app n'est jamais verrouillée immédiatement en arrière-plan, ce qui
      // laisse la caméra/galerie fonctionner et évite les verrouillages
      // intempestifs lors de courtes interruptions.
      _authService.scheduleDelayedLock();
    } else if (state == AppLifecycleState.resumed) {
      // Retour au premier plan : on annule le verrouillage différé.
      _authService.cancelDelayedLock();
      unawaited(_refreshSessionOnResume());
    } else if (state == AppLifecycleState.detached) {
      // Fermeture réelle de l'app : verrouillage immédiat.
      _authService.cancelDelayedLock();
      _authService.lockSession();
      _isAuthenticated = false;
      notifyListeners();
    }
  }

  Future<void> _refreshSessionOnResume() async {
    // Vérifie d'abord le timeout de session classique (15 min d'inactivité).
    await _authService.checkSessionTimeout();
    // Synchronise toujours l'état local sur l'état réel du service : le
    // verrouillage différé (10 min) a pu passer la session en non authentifiée
    // pendant l'arrière-plan sans que le notifier en soit informé.
    if (_isAuthenticated != _authService.isAuthenticated) {
      _isAuthenticated = _authService.isAuthenticated;
    }
    notifyListeners();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
}

final authNotifierProvider = ChangeNotifierProvider<AuthNotifier>((ref) {
  return AuthNotifier(ref.watch(authServiceProvider));
});

// ── Helpers ──────────────────────────────────────────────────────────────────

final hasPinSetProvider = FutureProvider<bool>((ref) {
  return ref.watch(authServiceProvider).hasPinConfigured;
});

final biometricAvailableProvider = FutureProvider<bool>((ref) {
  return ref.watch(authServiceProvider).isBiometricAvailable;
});

final biometricEnabledProvider = FutureProvider<bool>((ref) {
  return ref.watch(authServiceProvider).isBiometricEnabled;
});