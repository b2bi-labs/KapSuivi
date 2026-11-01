import 'package:flutter/material.dart';
import '../../../../../core/common/formula/formula.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../data/models/score_definition.dart';

/// Rendu d'un élément du formulaire de score : question, texte ou résultat.
///
/// Partagé entre l'**éditeur** (aperçu WYSIWYG, lecture seule : [onChanged]
/// null) et le **testeur** (saisie interactive). La [valeur] suit le format de
/// [ScoreDefinition.valeursQuestions] : `double` (mesure), `Set<int>` (cases),
/// `int` (radio). Pour un résultat, [resultat] porte la valeur calculée ; null
/// dans l'éditeur, où la formule est affichée.
class QuestionField extends StatefulWidget {
  const QuestionField({
    super.key,
    required this.element,
    this.valeur,
    this.onChanged,
    this.resultat,
    this.afficherValeurs = true,
  });

  final SousChampScore element;
  final Object? valeur;

  /// Null = aperçu en lecture seule.
  final ValueChanged<Object?>? onChanged;

  /// Valeur calculée d'un résultat de score (testeur).
  final FormulaResult? resultat;

  /// Affiche la valeur de chaque option (utile pour concevoir et tester).
  final bool afficherValeurs;

  @override
  State<QuestionField> createState() => _QuestionFieldState();
}

class _QuestionFieldState extends State<QuestionField> {
  final _mesureCtrl = TextEditingController();

  @override
  void dispose() {
    _mesureCtrl.dispose();
    super.dispose();
  }

  bool get _lectureSeule => widget.onChanged == null;

  @override
  Widget build(BuildContext context) {
    final s = widget.element;
    final contenu = switch (s.type) {
      TypeSousChamp.texte => _texte(s),
      TypeSousChamp.mesure => _mesure(s),
      TypeSousChamp.cases => _cases(s),
      TypeSousChamp.radio => _radio(s),
      TypeSousChamp.resultat => _resultat(s),
    };
    // En aperçu, le rendu est fidèle mais ne capte aucune interaction.
    return _lectureSeule ? IgnorePointer(child: contenu) : contenu;
  }

  Widget _titre(String libelle) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(libelle, style: Theme.of(context).textTheme.titleSmall),
      );

  Widget _valeurOption(double v) => Text(
        formatNombre(v),
        style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
      );

  Widget _texte(SousChampScore s) {
    final theme = Theme.of(context).textTheme;
    final titre = s.styleTexte == StyleTexte.titre;
    final base = titre
        ? theme.titleLarge?.copyWith(color: AppColors.primary)
        : theme.bodyMedium;
    final style = base?.copyWith(
      fontWeight: s.gras ? FontWeight.w700 : null,
      fontStyle: s.italique ? FontStyle.italic : null,
    );
    final texte = Text(s.libelle, style: style);
    if (!titre) return texte;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Divider(height: 20, thickness: 1.5, color: AppColors.secondary),
        texte,
      ],
    );
  }

  /// Ligne compacte : libellé à gauche, bouton segmenté aligné à droite (réduit
  /// si la place manque, pour rester sur la même ligne).
  Widget _ligneCompacte(String libelle, Widget segmente) {
    return LayoutBuilder(
      builder: (context, constraints) => Row(
        children: [
          Expanded(
            child: Text(libelle, style: Theme.of(context).textTheme.titleSmall),
          ),
          const SizedBox(width: 12),
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: constraints.maxWidth * 0.7),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: segmente,
            ),
          ),
        ],
      ),
    );
  }

  /// Taille de la coche de sélection d'un segment, et espace coche → libellé.
  static const double _tailleCoche = 18;
  static const double _espaceCoche = 6;

  /// Segments d'une question compacte, avec un emplacement de coche **toujours
  /// réservé** : la largeur du bouton ne varie pas à la sélection.
  ///
  /// - non sélectionné : libellé **centré**, l'espace de la coche réparti de
  ///   part et d'autre ;
  /// - sélectionné : coche + libellé, l'ensemble centré (comportement
  ///   Material 3 : le libellé se décale d'une demi-coche).
  List<ButtonSegment<int>> _segments(SousChampScore s, Set<int> selection) => [
        for (var i = 0; i < s.options.length; i++)
          ButtonSegment(
            value: i,
            label: selection.contains(i)
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.check, size: _tailleCoche),
                      const SizedBox(width: _espaceCoche),
                      Text(s.options[i].libelle),
                    ],
                  )
                : Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: (_tailleCoche + _espaceCoche) / 2),
                    child: Text(s.options[i].libelle),
                  ),
            tooltip: widget.afficherValeurs
                ? 'Valeur : ${formatNombre(s.options[i].valeur)}'
                : null,
          ),
      ];

  Widget _mesure(SousChampScore s) {
    final bornes = (s.min != null || s.max != null)
        ? 'Entre ${s.min != null ? formatNombre(s.min!) : '…'} et '
            '${s.max != null ? formatNombre(s.max!) : '…'}'
        : null;
    final unite = s.unite;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _titre(s.libelle),
        TextField(
          controller: _mesureCtrl,
          readOnly: _lectureSeule,
          keyboardType: const TextInputType.numberWithOptions(
              decimal: true, signed: true),
          decoration: InputDecoration(
            isDense: true,
            helperText: bornes,
            // suffixIcon (et non suffixText) : l'unité reste toujours visible.
            suffixIcon: (unite != null && unite.isNotEmpty)
                ? Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(unite,
                        style: TextStyle(color: Colors.grey.shade700)),
                  )
                : null,
            suffixIconConstraints:
                const BoxConstraints(minWidth: 0, minHeight: 0),
          ),
          onChanged: (v) => widget.onChanged?.call(parseNombre(v)),
        ),
      ],
    );
  }

  Widget _cases(SousChampScore s) {
    final coches = (widget.valeur as Set<int>?) ?? const <int>{};
    if (s.compact) {
      return _ligneCompacte(
        s.libelle,
        SegmentedButton<int>(
          segments: _segments(s, coches),
          selected: coches,
          multiSelectionEnabled: true,
          emptySelectionAllowed: true,
          // Coche gérée par _segments (emplacement réservé, largeur stable).
          showSelectedIcon: false,
          onSelectionChanged: (sel) => widget.onChanged?.call(sel),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _titre(s.libelle),
        for (var i = 0; i < s.options.length; i++)
          CheckboxListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            value: coches.contains(i),
            title: Text(s.options[i].libelle),
            secondary: widget.afficherValeurs
                ? _valeurOption(s.options[i].valeur)
                : null,
            onChanged: (v) {
              final set = {...coches};
              v == true ? set.add(i) : set.remove(i);
              widget.onChanged?.call(set);
            },
          ),
      ],
    );
  }

  Widget _radio(SousChampScore s) {
    if (s.compact) {
      final choisi = widget.valeur as int?;
      return _ligneCompacte(
        s.libelle,
        SegmentedButton<int>(
          segments:
              _segments(s, choisi == null ? const <int>{} : {choisi}),
          selected: choisi == null ? const <int>{} : {choisi},
          // Re-cliquer l'option choisie la désélectionne (non renseigné).
          emptySelectionAllowed: true,
          // Coche gérée par _segments (emplacement réservé, largeur stable).
          showSelectedIcon: false,
          onSelectionChanged: (sel) =>
              widget.onChanged?.call(sel.isEmpty ? null : sel.first),
        ),
      );
    }
    return RadioGroup<int>(
      groupValue: widget.valeur as int?,
      onChanged: (v) => widget.onChanged?.call(v),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _titre(s.libelle),
          for (var i = 0; i < s.options.length; i++)
            RadioListTile<int>(
              dense: true,
              contentPadding: EdgeInsets.zero,
              toggleable: true,
              value: i,
              title: Text(s.options[i].libelle),
              secondary: widget.afficherValeurs
                  ? _valeurOption(s.options[i].valeur)
                  : null,
            ),
        ],
      ),
    );
  }

  Widget _resultat(SousChampScore s) {
    final r = widget.resultat;
    final Widget valeur;
    if (r == null) {
      // Éditeur : on montre la formule.
      final formule = (s.formule ?? '').trim();
      valeur = Text(
        formule.isEmpty ? 'Formule à définir' : '= $formule',
        style: TextStyle(
          fontFamily: 'monospace',
          color: formule.isEmpty ? Colors.grey.shade500 : AppColors.primaryDark,
        ),
      );
    } else if (r.isSuccess) {
      valeur = Text(
        s.formater(r.value!),
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: AppColors.primary, fontWeight: FontWeight.w700),
      );
    } else {
      valeur = Text('Calcul impossible : ${r.error!.message}',
          style: const TextStyle(color: AppColors.error));
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _titre(s.libelle),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.secondaryLight.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(10),
          ),
          child: valeur,
        ),
      ],
    );
  }
}
