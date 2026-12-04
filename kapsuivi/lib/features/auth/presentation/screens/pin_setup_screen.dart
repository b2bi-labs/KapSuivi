import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/pin_keyboard_listener.dart';
import '../providers/auth_provider.dart';
import '../widgets/pin_pad.dart';

/// Écran de configuration du PIN lors du premier lancement.
class PinSetupScreen extends ConsumerStatefulWidget {
  const PinSetupScreen({super.key});

  @override
  ConsumerState<PinSetupScreen> createState() => _PinSetupScreenState();
}

class _PinSetupScreenState extends ConsumerState<PinSetupScreen> {
  /// Codes ASCII des chiffres, effacés après usage (jamais dans une String).
  final List<int> _pin = [];
  final List<int> _confirmPin = [];
  bool _confirming = false;
  String? _errorMessage;

  void _onKeyPressed(String key) {
    setState(() {
      _errorMessage = null;
      if (!_confirming) {
        if (_pin.length < AppConstants.pinLength) {
          _pin.add(key.codeUnitAt(0));
          if (_pin.length == AppConstants.pinLength) {
            _confirming = true;
          }
        }
      } else {
        if (_confirmPin.length < AppConstants.pinLength) {
          _confirmPin.add(key.codeUnitAt(0));
        }
      }
    });
    // Déclenché hors du setState pour éviter le conflit async
    if (_confirming && _confirmPin.length == AppConstants.pinLength) {
      _validatePin();
    }
  }

  void _onDelete() {
    setState(() {
      _errorMessage = null;
      if (_confirming) {
        if (_confirmPin.isNotEmpty) _confirmPin.removeLast();
      } else {
        if (_pin.isNotEmpty) _pin.removeLast();
      }
    });
  }

  void _effacer() {
    _pin.fillRange(0, _pin.length, 0);
    _pin.clear();
    _confirmPin.fillRange(0, _confirmPin.length, 0);
    _confirmPin.clear();
  }

  @override
  void dispose() {
    _effacer();
    super.dispose();
  }

  Future<void> _validatePin() async {
    var identiques = _pin.length == _confirmPin.length;
    for (var i = 0; identiques && i < _pin.length; i++) {
      identiques = _pin[i] == _confirmPin[i];
    }
    if (!identiques) {
      setState(() {
        _errorMessage = 'Les codes PIN ne correspondent pas. Recommencez.';
        _effacer();
        _confirming = false;
      });
      return;
    }
    final octets = Uint8List.fromList(_pin);
    try {
      await ref.read(authNotifierProvider.notifier).setupPin(octets);
    } finally {
      octets.fillRange(0, octets.length, 0);
      _effacer();
    }
    if (!mounted) return;
    // Le PIN existe désormais : invalide le cache du guard de navigation
    // (sinon le redirect continue de croire qu'aucun PIN n'est configuré).
    ref.invalidate(hasPinSetProvider);
    context.go('/patients');
  }

  @override
  Widget build(BuildContext context) {
    final currentPin = _confirming ? _confirmPin : _pin;

    return Scaffold(
      backgroundColor: AppColors.primary,
      body: SafeArea(
        child: PinKeyboardListener(
          onDigit: _onKeyPressed,
          onBackspace: _onDelete,
          child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 32),
                // Logo / titre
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
                Text(
                  _confirming
                      ? 'Confirmez votre code PIN'
                      : 'Créez votre code PIN à ${AppConstants.pinLength} chiffres',
                  style: const TextStyle(color: Colors.white70, fontSize: 16),
                  textAlign: TextAlign.center,
                ),
                if (!_confirming) ...[
                  const SizedBox(height: 8),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24),
                    child: Text(
                      'Ce code protège vos données de santé : évitez une date '
                      'de naissance (la vôtre ou celle d\'un proche) et le code '
                      'PIN d\'une carte bancaire.',
                      style: TextStyle(color: Colors.white54, fontSize: 13),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
                const SizedBox(height: 40),
                // Indicateurs PIN
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(AppConstants.pinLength, (i) {
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 8),
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: i < currentPin.length
                            ? Colors.white
                            : Colors.white24,
                        border: Border.all(color: Colors.white54),
                      ),
                    );
                  }),
                ),
                if (_errorMessage != null) ...[
                  const SizedBox(height: 16),
                  Text(
                    _errorMessage!,
                    style: const TextStyle(color: Color(0xFFFFB4AB), fontSize: 14),
                    textAlign: TextAlign.center,
                  ),
                ],
                const SizedBox(height: 40),
                PinPad(
                  onKeyPressed: _onKeyPressed,
                  onDelete: _onDelete,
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
