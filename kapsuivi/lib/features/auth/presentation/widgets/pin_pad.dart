import 'package:flutter/material.dart';

/// Clavier numérique pour la saisie du PIN.
///
/// Les touches réagissent **dès l'appui** (pas au relâchement) et leur zone
/// tactile couvre tout l'espace entre deux touches : un doigt qui glisse
/// légèrement ou qui tombe entre deux touches ne perd plus la saisie.
class PinPad extends StatelessWidget {
  const PinPad({
    super.key,
    required this.onKeyPressed,
    required this.onDelete,
    this.disabled = false,
  });

  final ValueChanged<String> onKeyPressed;
  final VoidCallback onDelete;
  final bool disabled;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: disabled ? 0.4 : 1.0,
      child: IgnorePointer(
        ignoring: disabled,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildRow(['1', '2', '3']),
            _buildRow(['4', '5', '6']),
            _buildRow(['7', '8', '9']),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(width: _largeurZone, height: _hauteurZone),
                _buildKey('0'),
                _ToucheCercle(
                  semantique: 'Supprimer',
                  onAppui: onDelete,
                  fond: false,
                  child: const Icon(Icons.backspace_outlined,
                      color: Colors.white70, size: 28),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(List<String> keys) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: keys.map(_buildKey).toList(),
    );
  }

  Widget _buildKey(String label) {
    return _ToucheCercle(
      semantique: label,
      onAppui: () => onKeyPressed(label),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w500,
          color: Colors.white,
        ),
      ),
    );
  }
}

// Zone tactile d'une touche (le disque visible fait 72 px au centre).
const double _largeurZone = 88;
const double _hauteurZone = 80;
const double _diametre = 72;

class _ToucheCercle extends StatefulWidget {
  const _ToucheCercle({
    required this.child,
    required this.onAppui,
    required this.semantique,
    this.fond = true,
  });

  final Widget child;
  final VoidCallback onAppui;
  final String semantique;

  /// Disque de fond visible (absent pour la touche Supprimer).
  final bool fond;

  @override
  State<_ToucheCercle> createState() => _ToucheCercleState();
}

class _ToucheCercleState extends State<_ToucheCercle> {
  bool _enfoncee = false;

  void _appui(PointerDownEvent _) {
    setState(() => _enfoncee = true);
    widget.onAppui();
  }

  void _relache([PointerEvent? _]) {
    if (_enfoncee) setState(() => _enfoncee = false);
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: widget.semantique,
      excludeSemantics: true,
      onTap: widget.onAppui,
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: _appui,
        onPointerUp: _relache,
        onPointerCancel: _relache,
        child: SizedBox(
          width: _largeurZone,
          height: _hauteurZone,
          child: Center(
            child: Container(
              width: _diametre,
              height: _diametre,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _enfoncee
                    ? Colors.white30
                    : (widget.fond ? Colors.white12 : Colors.transparent),
              ),
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}
