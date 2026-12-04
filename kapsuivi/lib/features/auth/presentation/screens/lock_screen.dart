import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/pin_keyboard_listener.dart';
import '../providers/auth_provider.dart';
import '../widgets/pin_pad.dart';

/// Écran de verrouillage — saisie du PIN ou biométrie.
class LockScreen extends ConsumerStatefulWidget {
  const LockScreen({super.key, this.enSuperposition = false});

  /// Affiché par-dessus l'application déjà ouverte (hors routeur) : le
  /// déverrouillage retire simplement l'écran, sans navigation, pour retrouver
  /// l'activité en cours.
  final bool enSuperposition;

  @override
  ConsumerState<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends ConsumerState<LockScreen> {
  /// PIN saisi : codes ASCII des chiffres, effacés après chaque vérification
  /// (jamais gardé dans une String).
  final List<int> _pin = [];
  String? _errorMessage;
  bool _verifying = false;

  /// Rafraîchit le décompte du blocage temporaire et débloque l'écran à
  /// l'échéance, sans attendre une action de l'utilisateur.
  Timer? _minuteurBlocage;
  bool _etaitBloque = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _tryBiometric());
    _minuteurBlocage = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted) return;
      final bloque =
          ref.read(authNotifierProvider).blocageRestant != null;
      if (bloque || _etaitBloque) {
        setState(() {
          // Fin du blocage : l'ancien message ne s'applique plus.
          if (_etaitBloque && !bloque) _errorMessage = null;
          _etaitBloque = bloque;
        });
      }
    });
  }

  void _effacerPin() {
    _pin.fillRange(0, _pin.length, 0);
    _pin.clear();
  }

  @override
  void dispose() {
    _effacerPin();
    _minuteurBlocage?.cancel();
    super.dispose();
  }

  /// Message de blocage temporaire avec la durée restante (arrondie à la
  /// minute supérieure).
  static String _messageBlocage(Duration reste) {
    final minutes = (reste.inSeconds / 60).ceil().clamp(1, 999);
    return 'Trop d\'essais. Réessayez dans $minutes '
        'minute${minutes > 1 ? 's' : ''}.';
  }

  Future<void> _tryBiometric() async {
    // Biométrie seulement quand la clé est déjà en mémoire (PIN saisi depuis le
    // lancement) : au démarrage à froid, le PIN est obligatoire.
    if (!ref.read(authNotifierProvider).cleEnMemoire) return;
    final biometricEnabled = await ref.read(biometricEnabledProvider.future);
    if (!biometricEnabled) return;
    await ref.read(authNotifierProvider.notifier).loginWithBiometrics();
    if (!widget.enSuperposition &&
        ref.read(authNotifierProvider).isAuthenticated &&
        mounted) {
      context.go('/patients');
    }
  }

  void _onKeyPressed(String key) {
    if (_verifying) return;
    if (_pin.length >= AppConstants.pinLength) return;
    setState(() {
      _errorMessage = null;
      _pin.add(key.codeUnitAt(0));
    });
    if (_pin.length == AppConstants.pinLength) {
      _validatePin();
    }
  }

  void _onDelete() {
    if (_verifying) return;
    setState(() {
      _errorMessage = null;
      if (_pin.isNotEmpty) _pin.removeLast();
    });
  }

  Future<void> _validatePin() async {
    setState(() => _verifying = true);
    final octets = Uint8List.fromList(_pin);
    final bool success;
    try {
      success =
          await ref.read(authNotifierProvider.notifier).loginWithPin(octets);
    } finally {
      octets.fillRange(0, octets.length, 0);
      _effacerPin();
    }
    if (!mounted) return;
    if (success) {
      if (!widget.enSuperposition) context.go('/patients');
    } else {
      setState(() {
        _verifying = false;
        final attempts = ref.read(authNotifierProvider).failedAttempts;
        final remaining = AppConstants.pinMaxAttempts - attempts;
        _errorMessage = remaining > 0
            ? 'PIN incorrect. $remaining tentative(s) restante(s).'
            : _messageBlocage(
                ref.read(authNotifierProvider).blocageRestant ??
                    const Duration(minutes: AppConstants.pinLockoutMinutes),
              );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authNotifierProvider);
    final biometricAsync = ref.watch(biometricEnabledProvider);
    // Pendant un blocage, le message affiché est le décompte à jour (y compris
    // au lancement, quand aucun essai n'a encore eu lieu sur cet écran).
    final blocage = authState.blocageRestant;
    final messageAffiche =
        blocage != null ? _messageBlocage(blocage) : _errorMessage;

    return Scaffold(
      backgroundColor: AppColors.primary,
      body: SafeArea(
        child: PinKeyboardListener(
          enabled: !authState.isLocked && !_verifying,
          onDigit: _onKeyPressed,
          onBackspace: _onDelete,
          child: Center(
            child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'KapSuivi',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Entrez votre code PIN',
                  style: TextStyle(color: Colors.white70, fontSize: 16),
                ),
                const SizedBox(height: 40),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(AppConstants.pinLength, (i) {
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 8),
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: i < _pin.length ? Colors.white : Colors.white24,
                        border: Border.all(color: Colors.white54),
                      ),
                    );
                  }),
                ),
                SizedBox(
                  height: 24,
                  child: _verifying
                      ? const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator.adaptive(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white),
                              ),
                            ),
                            SizedBox(width: 10),
                            Text(
                              'Vérification…',
                              style: TextStyle(
                                  color: Colors.white70, fontSize: 14),
                            ),
                          ],
                        )
                      : (messageAffiche != null
                          ? Text(
                              messageAffiche,
                              style: const TextStyle(
                                  color: Color(0xFFFFB4AB), fontSize: 14),
                              textAlign: TextAlign.center,
                            )
                          : null),
                ),
                const SizedBox(height: 32),
                PinPad(
                  onKeyPressed: (authState.isLocked || _verifying)
                      ? (_) {}
                      : _onKeyPressed,
                  onDelete: _onDelete,
                  disabled: authState.isLocked || _verifying,
                ),
                const SizedBox(height: 24),
                biometricAsync.when(
                  data: (enabled) => enabled && authState.cleEnMemoire
                      ? IconButton(
                          onPressed: _tryBiometric,
                          icon: const Icon(Icons.fingerprint,
                              color: Colors.white70, size: 40),
                          tooltip: 'Déverrouiller avec la biométrie',
                        )
                      : const SizedBox.shrink(),
                  loading: () => const SizedBox.shrink(),
                  error: (_, e) => const SizedBox.shrink(),
                ),
                const SizedBox(height: 32),
              ],
            ),
            ),
          ),
        ),
      ),
    );
  }
}
