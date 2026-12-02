import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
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
    HardwareKeyboard.instance.addHandler(_surTouche);
    // Verrouillage différé (arrière-plan) arrivé à échéance alors que la
    // fenêtre est encore affichée : l'interface doit se verrouiller aussitôt.
    _authService.onVerrouillageAutomatique = _surVerrouillageAutomatique;
    unawaited(_authService.initialize());
  }

  final AuthService _authService;
  bool _isAuthenticated = false;
  bool _sessionOuverte = false;

  /// Minuteur d'inactivité (15 min) : verrouille **activement** l'écran, sans
  /// attendre le prochain toucher (la vérification à la demande ne suffit pas :
  /// un écran laissé ouvert resterait lisible indéfiniment).
  Timer? _inactiviteTimer;
  DateTime? _derniereActivite;

  /// Les événements d'activité (très fréquents) ne sont pris en compte qu'une
  /// fois par intervalle.
  static const Duration _intervalleActivite = Duration(seconds: 5);

  bool get isAuthenticated => _isAuthenticated;

  /// Vrai dès que l'utilisateur s'est authentifié au moins une fois depuis le
  /// lancement. Un verrouillage ultérieur est alors affiché **par-dessus**
  /// l'écran courant (sans navigation) pour ne perdre aucune saisie en cours.
  bool get sessionOuverte => _sessionOuverte;

  void _definirAuthentifie(bool valeur) {
    _isAuthenticated = valeur;
    if (valeur) {
      _sessionOuverte = true;
      _derniereActivite = DateTime.now();
      _armerInactivite();
    } else {
      _inactiviteTimer?.cancel();
      _inactiviteTimer = null;
    }
  }

  void _armerInactivite() {
    _inactiviteTimer?.cancel();
    _inactiviteTimer = Timer(
      const Duration(minutes: AppConstants.sessionTimeoutMinutes),
      _surInactivite,
    );
  }

  void _surInactivite() {
    if (!_isAuthenticated) return;
    _authService.lockSession();
    _definirAuthentifie(false);
    notifyListeners();
  }

  void _surVerrouillageAutomatique() {
    if (!_isAuthenticated) return;
    _definirAuthentifie(false);
    notifyListeners();
  }

  /// Toute touche physique est une activité (saisie au clavier sans toucher
  /// l'écran). Ne consomme jamais l'événement.
  bool _surTouche(KeyEvent event) {
    unawaited(updateActivity());
    return false;
  }

  bool get isLocked => _authService.isLocked;
  int get failedAttempts => _authService.failedAttempts;

  Future<bool> loginWithPin(String pin) async {
    final success = await _authService.authenticateWithPin(pin);
    _definirAuthentifie(success);
    notifyListeners();
    return success;
  }

  /// Revalide le PIN pour une opération sensible, sans toucher à la session.
  Future<bool> revaliderPin(String pin) async {
    final ok = await _authService.revaliderPin(pin);
    notifyListeners();
    return ok;
  }

  int get tentativesRestantes => _authService.tentativesRestantes;
  bool get pinBloque => _authService.pinBloque;

  /// Configure le PIN au premier lancement puis authentifie immédiatement la
  /// session (l'utilisateur vient de saisir et confirmer son PIN).
  Future<bool> setupPin(String pin) async {
    await _authService.setupPin(pin);
    final success = await _authService.authenticateWithPin(pin);
    _definirAuthentifie(success);
    notifyListeners();
    return success;
  }

  Future<bool> loginWithBiometrics() async {
    final success = await _authService.authenticateWithBiometrics();
    _definirAuthentifie(success);
    notifyListeners();
    return success;
  }

  void logout() {
    _authService.logout();
    _definirAuthentifie(false);
    notifyListeners();
  }

  /// Signale une activité de l'utilisateur (toucher, molette, survol, touche) :
  /// repousse le verrouillage d'inactivité. Vérifie d'abord que la session n'a
  /// pas expiré entre-temps.
  Future<void> updateActivity() async {
    if (!_isAuthenticated) return;
    final maintenant = DateTime.now();
    final derniere = _derniereActivite;
    if (derniere != null && maintenant.difference(derniere) < _intervalleActivite) {
      return;
    }
    _derniereActivite = maintenant;
    await _authService.updateActivity();
    if (!_authService.isAuthenticated) {
      if (_isAuthenticated) {
        _definirAuthentifie(false);
        notifyListeners();
      }
    } else if (_isAuthenticated) {
      _armerInactivite();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden) {
      // Mise en arrière-plan (capture ou non) : verrouillage différé de 10 min.
      // L'app n'est jamais verrouillée immédiatement en arrière-plan, ce qui
      // laisse la caméra/galerie fonctionner et évite les verrouillages
      // intempestifs lors de courtes interruptions.
      _authService.entrerArrierePlan();
    } else if (state == AppLifecycleState.resumed) {
      unawaited(_refreshSessionOnResume());
    } else if (state == AppLifecycleState.detached) {
      // Fermeture réelle de l'app : verrouillage immédiat.
      _authService.cancelDelayedLock();
      _authService.lockSession();
      _definirAuthentifie(false);
      notifyListeners();
    }
  }

  Future<void> _refreshSessionOnResume() async {
    // Retour au premier plan : verrouille d'après l'HORLOGE si l'app est restée
    // 10 min ou plus en arrière-plan (le minuteur a pu ne jamais s'exécuter si
    // le système a suspendu le processus).
    _authService.revenirPremierPlan();
    // Puis le timeout de session classique (15 min d'inactivité).
    await _authService.checkSessionTimeout();
    // Synchronise toujours l'état local sur l'état réel du service : le
    // verrouillage différé (10 min) a pu passer la session en non authentifiée
    // pendant l'arrière-plan sans que le notifier en soit informé.
    if (_isAuthenticated != _authService.isAuthenticated) {
      _definirAuthentifie(_authService.isAuthenticated);
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _inactiviteTimer?.cancel();
    _authService.onVerrouillageAutomatique = null;
    HardwareKeyboard.instance.removeHandler(_surTouche);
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