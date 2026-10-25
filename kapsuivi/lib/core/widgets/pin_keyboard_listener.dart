import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Capte le clavier physique pour la saisie d'un PIN et relaie les touches
/// pertinentes vers des callbacks.
///
/// - Chiffres 0-9 (pavé principal **et** pavé numérique) → [onDigit]
/// - Backspace / Delete → [onBackspace]
///
/// Le widget prend le focus automatiquement afin de recevoir les événements
/// clavier dès son affichage (utile sur desktop et avec un clavier physique
/// sur mobile/tablette).
class PinKeyboardListener extends StatefulWidget {
  const PinKeyboardListener({
    super.key,
    required this.onDigit,
    required this.onBackspace,
    required this.child,
    this.enabled = true,
  });

  final ValueChanged<String> onDigit;
  final VoidCallback onBackspace;
  final Widget child;
  final bool enabled;

  @override
  State<PinKeyboardListener> createState() => _PinKeyboardListenerState();
}

class _PinKeyboardListenerState extends State<PinKeyboardListener> {
  final _focusNode = FocusNode(debugLabel: 'PinKeyboardListener');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  KeyEventResult _onKeyEvent(FocusNode node, KeyEvent event) {
    if (!widget.enabled) return KeyEventResult.ignored;
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }

    final key = event.logicalKey;

    // Backspace / Delete
    if (key == LogicalKeyboardKey.backspace ||
        key == LogicalKeyboardKey.delete) {
      widget.onBackspace();
      return KeyEventResult.handled;
    }

    // Chiffre saisi (gère pavé principal et pavé numérique via le caractère).
    final char = event.character;
    if (char != null && char.length == 1) {
      final code = char.codeUnitAt(0);
      // '0'..'9'
      if (code >= 0x30 && code <= 0x39) {
        widget.onDigit(char);
        return KeyEventResult.handled;
      }
    }

    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      focusNode: _focusNode,
      autofocus: true,
      onKeyEvent: _onKeyEvent,
      child: widget.child,
    );
  }
}
