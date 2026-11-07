import 'package:flutter/material.dart';

/// Barre de recherche des listes de l'application (même style que la liste des
/// patients) : icône loupe, champ dense, bouton d'effacement quand une requête
/// est saisie. Le filtrage est à la charge de l'appelant ([onChanged]), en
/// général via `TextUtils.correspond` (insensible à la casse et aux accents).
class AppSearchField extends StatefulWidget {
  const AppSearchField({
    super.key,
    required this.hint,
    required this.onChanged,
    this.initialValue = '',
  });

  final String hint;
  final ValueChanged<String> onChanged;

  /// Requête initiale (ex. conservée par l'appelant quand le champ est
  /// reconstruit après un changement de page).
  final String initialValue;

  @override
  State<AppSearchField> createState() => _AppSearchFieldState();
}

class _AppSearchFieldState extends State<AppSearchField> {
  late final _controller = TextEditingController(text: widget.initialValue);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _effacer() {
    _controller.clear();
    widget.onChanged('');
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: TextField(
        controller: _controller,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: widget.hint,
          prefixIcon: const Icon(Icons.search),
          isDense: true,
          suffixIcon: _controller.text.isEmpty
              ? null
              : IconButton(
                  tooltip: 'Effacer',
                  icon: const Icon(Icons.close),
                  onPressed: _effacer,
                ),
        ),
        onChanged: (v) {
          widget.onChanged(v);
          setState(() {});
        },
      ),
    );
  }
}

/// Message affiché quand la recherche ne donne aucun résultat.
class AucunResultat extends StatelessWidget {
  const AucunResultat({super.key, required this.requete});

  final String requete;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          'Aucun résultat pour « ${requete.trim()} »',
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.grey),
        ),
      ),
    );
  }
}
