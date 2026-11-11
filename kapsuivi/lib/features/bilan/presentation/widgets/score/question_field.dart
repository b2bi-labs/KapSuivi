import 'package:flutter/material.dart';
import '../../../../../core/common/formula/formula.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../data/models/score_definition.dart';
import '../choix_compact.dart';
import '../densite_options.dart';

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
  late final TextEditingController _mesureCtrl = TextEditingController(
      text: widget.valeur is num
          ? formatNombre((widget.valeur! as num).toDouble())
          : '');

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
        padding: const EdgeInsets.only(bottom: 4),
        child: Text(libelle, style: Theme.of(context).textTheme.titleSmall),
      );

  Widget _valeurOption(double v) => Text(
        formatNombre(v),
        style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
      );

  Widget _texte(SousChampScore s) {
    final theme = Theme.of(context).textTheme;
    final titre = s.styleTexte == StyleTexte.titre;
    final style = titre
        ? styleTitreScore(context, s)
        : theme.bodyMedium?.copyWith(
            fontWeight: s.gras ? FontWeight.w700 : null,
            fontStyle: s.italique ? FontStyle.italic : null,
          );
    final texte = Text(s.libelle, style: style);
    if (!titre) return texte;
    return Padding(padding: const EdgeInsets.only(top: 4), child: texte);
  }



  /// Question compacte : libellé + bouton segmenté sur la même ligne
  /// ([ChoixCompact], partagé avec les champs à choix des modèles).
  Widget _compacte(SousChampScore s, Set<int> selection,
          {required bool multiple,
          required ValueChanged<Set<int>> onChanged}) =>
      ChoixCompact(
        libelle: s.libelle,
        options: [for (final o in s.options) o.libelle],
        selection: selection,
        multiple: multiple,
        onChanged: onChanged,
        infobulles: widget.afficherValeurs
            ? [for (final o in s.options) 'Valeur : ${formatNombre(o.valeur)}']
            : null,
      );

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
      return _compacte(s, coches,
          multiple: true, onChanged: (sel) => widget.onChanged?.call(sel));
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _titre(s.libelle),
        for (var i = 0; i < s.options.length; i++)
          LigneCase(
            libelle: s.options[i].libelle,
            coche: coches.contains(i),
            valeur: widget.afficherValeurs
                ? _valeurOption(s.options[i].valeur)
                : null,
            onChanged: (v) {
              final set = {...coches};
              v ? set.add(i) : set.remove(i);
              widget.onChanged?.call(set);
            },
          ),
      ],
    );
  }

  Widget _radio(SousChampScore s) {
    if (s.compact) {
      final choisi = widget.valeur as int?;
      // Re-cliquer l'option choisie la désélectionne (non renseigné).
      return _compacte(s, choisi == null ? const <int>{} : {choisi},
          multiple: false,
          onChanged: (sel) =>
              widget.onChanged?.call(sel.isEmpty ? null : sel.first));
    }
    return RadioGroup<int>(
      groupValue: widget.valeur as int?,
      onChanged: (v) => widget.onChanged?.call(v),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _titre(s.libelle),
          for (var i = 0; i < s.options.length; i++)
            LigneRadio(
              libelle: s.options[i].libelle,
              valeur: i,
              reclicDeselectionne: true,
              valeurDiscrete: widget.afficherValeurs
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

/// Style d'un texte « titre » : celui de l'en-tête d'un bloc titré du bilan
/// (titleMedium, primary, semi-gras — voir `_ContenuBloc`). Partagé avec
/// l'en-tête des groupes repliables du formulaire de réalisation.
TextStyle? styleTitreScore(BuildContext context, SousChampScore s) =>
    Theme.of(context).textTheme.titleMedium?.copyWith(
          color: AppColors.primary,
          fontWeight: s.gras ? FontWeight.w700 : FontWeight.w600,
          fontStyle: s.italique ? FontStyle.italic : null,
        );