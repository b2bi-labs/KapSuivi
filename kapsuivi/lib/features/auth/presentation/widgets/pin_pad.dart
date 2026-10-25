import 'package:flutter/material.dart';

/// Clavier numérique pour la saisie du PIN.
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
      child: Column(
        children: [
          _buildRow(['1', '2', '3']),
          const SizedBox(height: 16),
          _buildRow(['4', '5', '6']),
          const SizedBox(height: 16),
          _buildRow(['7', '8', '9']),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(width: 80),
              const SizedBox(width: 16),
              _buildKey('0'),
              const SizedBox(width: 16),
              _buildDeleteKey(),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRow(List<String> keys) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: keys
          .expand((k) => [_buildKey(k), const SizedBox(width: 16)])
          .toList()
        ..removeLast(),
    );
  }

  Widget _buildKey(String label) {
    return SizedBox(
      width: 72,
      height: 72,
      child: ElevatedButton(
        onPressed: disabled ? null : () => onKeyPressed(label),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white12,
          foregroundColor: Colors.white,
          shape: const CircleBorder(),
          padding: EdgeInsets.zero,
          elevation: 0,
        ),
        child: Text(
          label,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }

  Widget _buildDeleteKey() {
    return SizedBox(
      width: 72,
      height: 72,
      child: IconButton(
        onPressed: disabled ? null : onDelete,
        icon: const Icon(Icons.backspace_outlined, color: Colors.white70, size: 28),
        tooltip: 'Supprimer',
      ),
    );
  }
}
