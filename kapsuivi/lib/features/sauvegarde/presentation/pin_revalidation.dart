import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_form_modal.dart';
import '../../../core/widgets/pin_keyboard_listener.dart';
import '../../auth/presentation/providers/auth_provider.dart';
import '../../auth/presentation/widgets/pin_pad.dart';

/// Demande le PIN de l'appareil avant une opération sensible (sauvegarde,
/// restauration, clé de sauvegarde). Jamais mis en cache : à chaque opération.
/// Les échecs comptent dans le même compteur que le déverrouillage ; après 5
/// échecs le blocage de 15 minutes s'applique aussi ici (Requirement 4).
Future<bool> demanderPin(
  BuildContext context, {
  String titre = 'Confirmez avec votre PIN',
}) async {
  final ok = await showAppFormModal<bool>(
    context: context,
    title: titre,
    maxWidth: 360,
    body: (_) => const PinRevalidationForm(),
  );
  return ok ?? false;
}

class PinRevalidationForm extends ConsumerStatefulWidget {
  const PinRevalidationForm({super.key});

  @override
  ConsumerState<PinRevalidationForm> createState() => _PinRevalidationFormState();
}

class _PinRevalidationFormState extends ConsumerState<PinRevalidationForm> {
  /// Codes ASCII des chiffres, effacés après usage (jamais dans une String).
  final List<int> _pin = [];
  String? _erreur;
  bool _verification = false;

  void _chiffre(String c) {
    if (_verification || _pin.length >= AppConstants.pinLength) return;
    setState(() {
      _pin.add(c.codeUnitAt(0));
      _erreur = null;
    });
    if (_pin.length == AppConstants.pinLength) _valider();
  }

  void _effacer() {
    if (_verification || _pin.isEmpty) return;
    setState(_pin.removeLast);
  }

  Future<void> _valider() async {
    setState(() => _verification = true);
    final auth = ref.read(authNotifierProvider);
    final octets = Uint8List.fromList(_pin);
    final bool ok;
    try {
      ok = await auth.revaliderPin(octets);
    } finally {
      octets.fillRange(0, octets.length, 0);
      _effacerPin();
    }
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(true);
      return;
    }
    setState(() {
      _verification = false;
      _erreur = auth.pinBloque
          ? 'Trop d\'échecs : réessayez dans ${AppConstants.pinLockoutMinutes} minutes.'
          : 'PIN incorrect. ${auth.tentativesRestantes} tentative(s) restante(s).';
    });
  }

  void _effacerPin() {
    _pin.fillRange(0, _pin.length, 0);
    _pin.clear();
  }

  @override
  void dispose() {
    _effacerPin();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bloque = ref.watch(authNotifierProvider).pinBloque;
    return PinKeyboardListener(
      enabled: !_verification && !bloque,
      onDigit: _chiffre,
      onBackspace: _effacer,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Cette opération concerne des données de santé.',
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_verification)
                  const Padding(
                    padding: EdgeInsets.all(8),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator.adaptive(strokeWidth: 2),
                        ),
                        SizedBox(width: 8),
                        Text('Vérification…', style: TextStyle(color: Colors.white)),
                      ],
                    ),
                  )
                else
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      AppConstants.pinLength,
                      (i) => Container(
                        margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
                        width: 16,
                        height: 16,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: i < _pin.length ? Colors.white : Colors.white24,
                        ),
                      ),
                    ),
                  ),
                PinPad(
                  onKeyPressed: _chiffre,
                  onDelete: _effacer,
                  disabled: _verification || bloque,
                ),
              ],
            ),
          ),
          if (_erreur != null) ...[
            const SizedBox(height: 12),
            Text(
              _erreur!,
              textAlign: TextAlign.center,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
        ],
      ),
    );
  }
}
