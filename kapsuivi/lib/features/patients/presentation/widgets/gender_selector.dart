import 'package:flutter/material.dart';

/// Sélecteur de genre : Homme (M) / Femme (F) / Non déterminé (ND).
///
/// [value] peut être null (jamais renseigné) ; dans ce cas aucune option
/// n'est sélectionnée visuellement.
class GenderSelector extends StatelessWidget {
  const GenderSelector({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final String? value;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: SegmentedButton<String>(
        segments: const [
          ButtonSegment(value: 'M', label: Text('Homme')),
          ButtonSegment(value: 'F', label: Text('Femme')),
          ButtonSegment(value: 'ND', label: Text('ND')),
        ],
        selected: value != null ? {value!} : {},
        emptySelectionAllowed: true,
        showSelectedIcon: false,
        onSelectionChanged: (s) => onChanged(s.isEmpty ? null : s.first),
      ),
    );
  }
}
