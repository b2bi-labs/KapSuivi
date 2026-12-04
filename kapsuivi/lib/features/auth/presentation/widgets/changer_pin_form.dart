import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/security/auth_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_form_modal.dart';
import '../../../../core/widgets/pin_keyboard_listener.dart';
import '../providers/auth_provider.dart';
import 'pin_pad.dart';

/// Ouvre le formulaire de changement de PIN. Retourne vrai si le PIN a été
/// changé.
Future<bool> changerPinModal(BuildContext context) async {
  final ok = await showAppFormModal<bool>(
    context: context,
    title: 'Changer le code PIN',
    maxWidth: 360,
    body: (_) => const ChangerPinForm(),
  );
  return ok ?? false;
}

enum _Etape { actuel, nouveau, confirmation }

/// Trois saisies successives : PIN actuel, nouveau PIN, confirmation. L'ancien
/// PIN est vérifié à la fin (une seule dérivation) ; ses échecs comptent dans
/// le même compteur que le déverrouillage. Les PIN restent en octets effaçables.
class ChangerPinForm extends ConsumerStatefulWidget {
  const ChangerPinForm({super.key});

  @override
  ConsumerState<ChangerPinForm> createState() => _ChangerPinFormState();
}

class _ChangerPinFormState extends ConsumerState<ChangerPinForm> {
  final List<int> _actuel = [];
  final List<int> _nouveau = [];
  final List<int> _confirmation = [];
  _Etape _etape = _Etape.actuel;
  String? _erreur;
  bool _verification = false;

  List<int> get _courant => switch (_etape) {
        _Etape.actuel => _actuel,
        _Etape.nouveau => _nouveau,
        _Etape.confirmation => _confirmation,
      };

  static void _vider(List<int> l) {
    l.fillRange(0, l.length, 0);
    l.clear();
  }

  void _toutEffacer() {
    _vider(_actuel);
    _vider(_nouveau);
    _vider(_confirmation);
  }

  @override
  void dispose() {
    _toutEffacer();
    super.dispose();
  }

  void _chiffre(String c) {
    if (_verification || _courant.length >= AppConstants.pinLength) return;
    setState(() {
      _courant.add(c.codeUnitAt(0));
      _erreur = null;
    });
    if (_courant.length == AppConstants.pinLength) _etapeSuivante();
  }

  void _effacer() {
    if (_verification || _courant.isEmpty) return;
    setState(_courant.removeLast);
  }

  Future<void> _etapeSuivante() async {
    switch (_etape) {
      case _Etape.actuel:
        setState(() => _etape = _Etape.nouveau);
      case _Etape.nouveau:
        if (_egaux(_nouveau, _actuel)) {
          setState(() {
            _vider(_nouveau);
            _erreur = 'Le nouveau code doit être différent de l\'actuel.';
          });
          return;
        }
        setState(() => _etape = _Etape.confirmation);
      case _Etape.confirmation:
        if (!_egaux(_nouveau, _confirmation)) {
          setState(() {
            _vider(_nouveau);
            _vider(_confirmation);
            _etape = _Etape.nouveau;
            _erreur = 'Les codes ne correspondent pas. Recommencez.';
          });
          return;
        }
        await _valider();
    }
  }

  static bool _egaux(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a[i] ^ b[i];
    }
    return diff == 0;
  }

  Future<void> _valider() async {
    setState(() => _verification = true);
    final ancien = Uint8List.fromList(_actuel);
    final nouveau = Uint8List.fromList(_nouveau);
    final ResultatConnexion resultat;
    try {
      resultat = await ref
          .read(authNotifierProvider.notifier)
          .changerPin(ancien: ancien, nouveau: nouveau);
    } catch (e) {
      ancien.fillRange(0, ancien.length, 0);
      nouveau.fillRange(0, nouveau.length, 0);
      _toutEffacer();
      if (!mounted) return;
      setState(() {
        _verification = false;
        _etape = _Etape.actuel;
        _erreur = 'Le code n\'a pas pu être changé. Votre code actuel reste valable.';
      });
      return;
    }
    ancien.fillRange(0, ancien.length, 0);
    nouveau.fillRange(0, nouveau.length, 0);
    _toutEffacer();
    if (!mounted) return;
    if (resultat == ResultatConnexion.ok) {
      Navigator.of(context).pop(true);
      return;
    }
    final auth = ref.read(authNotifierProvider);
    setState(() {
      _verification = false;
      _etape = _Etape.actuel;
      _erreur = switch (resultat) {
        ResultatConnexion.bloque =>
          'Trop d\'essais. Réessayez dans ${AppConstants.pinLockoutMinutes} minutes.',
        ResultatConnexion.cleInutilisable =>
          'La clé de l\'appareil est illisible. Redémarrez l\'application.',
        _ => auth.pinBloque
            ? 'Trop d\'essais. Réessayez dans ${AppConstants.pinLockoutMinutes} minutes.'
            : 'Code actuel incorrect. ${auth.tentativesRestantes} tentative(s) restante(s).',
      };
    });
  }

  String get _consigne => switch (_etape) {
        _Etape.actuel => 'Saisissez votre code actuel.',
        _Etape.nouveau =>
          'Choisissez un nouveau code à ${AppConstants.pinLength} chiffres. '
              'Évitez une date de naissance et le code d\'une carte bancaire.',
        _Etape.confirmation => 'Confirmez le nouveau code.',
      };

  @override
  Widget build(BuildContext context) {
    final bloque = ref.watch(authNotifierProvider).pinBloque;
    final saisie = _courant;
    return PinKeyboardListener(
      enabled: !_verification && !bloque,
      onDigit: _chiffre,
      onBackspace: _effacer,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            _consigne,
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
                          child:
                              CircularProgressIndicator.adaptive(strokeWidth: 2),
                        ),
                        SizedBox(width: 8),
                        Text('Vérification…',
                            style: TextStyle(color: Colors.white)),
                      ],
                    ),
                  )
                else
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      AppConstants.pinLength,
                      (i) => Container(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 12),
                        width: 16,
                        height: 16,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color:
                              i < saisie.length ? Colors.white : Colors.white24,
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
