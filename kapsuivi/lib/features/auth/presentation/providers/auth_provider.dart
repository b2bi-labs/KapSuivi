import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/database/ouverture_session.dart';
import '../../../../core/security/auth_service.dart';
import '../../../../core/security/encryption_service.dart';

// ── Providers de services ────────────────────────────────────────────────────

final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService(ref.watch(encryptionServiceProvider));
});

/// Les données ne peuvent pas être ouvertes : clé inutilisable (`baseIllisible`
/// faux) ou base qui refuse de s'ouvrir avec une clé pourtant déchiffrée
/// (`baseIllisible` vrai). Aucun de ces cas ne compte comme un essai de PIN.
class ErreurDemarrage {
  const ErreurDemarrage({
    required this.baseIllisible,
    this.detail,
    this.dossierDonnees,
  });

  final bool baseIllisible;
  final String? detail;
  final String? dossierDonnees;
}

/// Renseigné quand le déverrouillage aboutit à l'écran « Données illisibles »
/// ou « Base endommagée » (l'application bascule alors sur cet écran).
final erreurDemarrageProvider = StateProvider<ErreurDemarrage?>((_) => null);

Future<String?> _dossierDonnees() async {
  try {
    return (await getApplicationSupportDirectory()).path;
  } catch (_) {
    return null;
  }
}

// ──'Etat d'authentification ──────────────────────────────────────────────────

class AuthNotifier extends ChangeNotifier with WidgetsBindingObserver {
  AuthNotifier(
    this._authService, {
    Future<void> Function()? ouvrirBase,
    void Function(ErreurDemarrage erreur)? surErreur,
  })  : _ouvrirBase = ouvrirBase,
        _surErreur = surErreur {
    WidgetsBinding.instance.addObserver(this);
    HardwareKeyboard.instance.addHandler(_surTouche);
    // Verrouillage différé (arrière-plan) arrivé à échéance alors que la
    // fenêtre est encore affichée : l'interface doit se verrouiller aussitôt.
    _authService.onVerrouillageAutomatique = _surVerrouillageAutomatique;
    unawaited(_authService.initialize());
  }

  final AuthService _authService;

  /// Ouvre la base une fois le PIN accepté (la clé n'existe pas avant).
  final Future<void> Function()? _ouvrirBase;
  final void Function(ErreurDemarrage erreur)? _surErreur;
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

  /// Durée restante du blocage temporaire du PIN (`null` si aucun).
  Duration? get blocageRestant => _authService.blocageRestant;
  int get failedAttempts => _authService.failedAttempts;

  /// Vrai quand la clé est en mémoire : la biométrie n'est alors acceptée.
  bool get cleEnMemoire => _authService.cleEnMemoire;

  /// Vérifie le PIN (octets : l'appelant les efface ensuite). Au démarrage à
  /// froid, ouvre aussi la base. Faux si le PIN est refusé **ou** si les
  /// données sont illisibles (l'application bascule alors sur son écran
  /// d'erreur, voir [erreurDemarrageProvider]).
  Future<bool> loginWithPin(Uint8List pin) async {
    final resultat = await _authService.authenticateWithPin(pin);
    if (resultat == ResultatConnexion.cleInutilisable) {
      _surErreur?.call(ErreurDemarrage(
        baseIllisible: false,
        dossierDonnees: await _dossierDonnees(),
      ));
      notifyListeners();
      return false;
    }
    final success = resultat == ResultatConnexion.ok && await _ouvrirSession();
    _definirAuthentifie(success);
    notifyListeners();
    return success;
  }

  /// Ouvre la base si besoin. Faux (et écran d'erreur) si elle est illisible.
  Future<bool> _ouvrirSession() async {
    try {
      await _ouvrirBase?.call();
      return true;
    } on BaseIllisibleException catch (e) {
      _surErreur?.call(ErreurDemarrage(
        baseIllisible: true,
        detail: e.detail,
        dossierDonnees: await _dossierDonnees(),
      ));
      return false;
    }
  }

  /// Revalide le PIN pour une opération sensible, sans toucher à la session.
  Future<bool> revaliderPin(Uint8List pin) async {
    final ok = await _authService.revaliderPin(pin);
    notifyListeners();
    return ok;
  }

  /// Change le PIN sans toucher à la session (voir `AuthService.changerPin`).
  Future<ResultatConnexion> changerPin({
    required Uint8List ancien,
    required Uint8List nouveau,
  }) async {
    try {
      return await _authService.changerPin(ancien: ancien, nouveau: nouveau);
    } finally {
      notifyListeners();
    }
  }

  int get tentativesRestantes => _authService.tentativesRestantes;
  bool get pinBloque => _authService.pinBloque;

  /// Configure le PIN au premier lancement puis authentifie immédiatement la
  /// session (l'utilisateur vient de saisir et confirmer son PIN).
  Future<bool> setupPin(Uint8List pin) async {
    await _authService.setupPin(pin);
    final resultat = await _authService.authenticateWithPin(pin);
    final success = resultat == ResultatConnexion.ok && await _ouvrirSession();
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
  return AuthNotifier(
    ref.watch(authServiceProvider),
    ouvrirBase: () async {
      if (ref.read(baseOuverteProvider) != null) return;
      final db = await ouvrirBaseEtMigrer(ref.read(encryptionServiceProvider));
      ref.read(baseOuverteProvider.notifier).state = db;
    },
    surErreur: (e) => ref.read(erreurDemarrageProvider.notifier).state = e,
  );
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