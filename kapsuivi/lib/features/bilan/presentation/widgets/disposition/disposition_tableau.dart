import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../data/models/repartition_colonnes.dart';
import '../../../data/models/template_definition.dart';
import '../modele/mesure_colonnes_tableau.dart';

/// **Mise en page** d'un tableau, partagée par l'éditeur de modèle et la
/// réalisation (design §10.7) : titre, puis grille sans en-têtes dont les
/// cellules sont fournies par [cellule].
///
/// **Largeur des colonnes dynamique** (R2.42–R2.42f, design §9.6.2) : la
/// mesure `(min, pref)` de chaque colonne vient de la **définition** du tableau
/// ([MesureColonnes], mise en cache par définition et échelle de texte), puis
/// [repartirColonnes] répartit la largeur offerte en continu. Trop étroit
/// (Σmin > largeur) : le tableau mesure Σmin et défile horizontalement, de
/// façon locale ; il ne s'empile jamais. Les largeurs sont donc identiques en
/// édition et en réalisation (R2.42c).
class DispositionTableau extends StatefulWidget {
  const DispositionTableau({
    super.key,
    required this.tableau,
    required this.cellule,
    this.suffixe,
  });

  final TableauModele tableau;

  /// Contenu de la case ([ligne], [colonne]).
  final Widget Function(BuildContext context, int ligne, int colonne) cellule;

  /// Widget placé à la suite du titre (rappel des attributs, boutons…). Sa
  /// présence affiche la ligne de titre même quand le titre est vide (R2.35).
  final Widget? suffixe;

  @override
  State<DispositionTableau> createState() => _DispositionTableauState();
}

class _DispositionTableauState extends State<DispositionTableau> {
  /// Défilement horizontal local au tableau. `keepScrollOffset: false` : la
  /// position revient à zéro quand le tableau quitte le régime de défilement
  /// (R2.42f), au lieu d'être restaurée par le `PageStorage`.
  final _defilement = ScrollController(keepScrollOffset: false);

  // Cache de la mesure : ne dépend que de la définition, du thème de texte et
  // de l'échelle de texte (R2.42d) — jamais du focus ni des valeurs.
  TableauModele? _mesureTableau;
  TextScaler? _mesureEchelle;
  TextTheme? _mesureTheme;
  List<LargeurColonne> _mesures = const [];

  TableauModele get tableau => widget.tableau;

  @override
  void dispose() {
    _defilement.dispose();
    super.dispose();
  }

  List<LargeurColonne> _mesurer(BuildContext context) {
    final echelle = MediaQuery.textScalerOf(context);
    final theme = Theme.of(context).textTheme;
    if (!identical(_mesureTableau, tableau) ||
        _mesureEchelle != echelle ||
        !identical(_mesureTheme, theme)) {
      _mesures = MesureColonnes.mesurer(tableau,
          textTheme: theme, textScaler: echelle);
      _mesureTableau = tableau;
      _mesureEchelle = echelle;
      _mesureTheme = theme;
    }
    return _mesures;
  }

  @override
  Widget build(BuildContext context) {
    final t = tableau;
    final mesures = _mesurer(context);
    final suffixe = widget.suffixe;
    final titre = Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          if (t.titre.isNotEmpty)
            Flexible(
              child: Text(t.titre,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: AppColors.primary, fontWeight: FontWeight.w600)),
            ),
          if (suffixe != null) ...[
            if (t.titre.isNotEmpty) const SizedBox(width: 8),
            suffixe,
          ],
        ],
      ),
    );

    // Seule la répartition est recalculée quand la largeur change (rotation,
    // redimensionnement, bascule de la palette — R2.42f) : coût négligeable.
    final grille = LayoutBuilder(builder: (context, constraints) {
      final r = repartirColonnes(mesures, constraints.maxWidth);
      final table = Table(
        border: TableBorder.all(color: Colors.grey.shade300),
        columnWidths: {
          for (var c = 0; c < r.largeurs.length; c++)
            c: FixedColumnWidth(r.largeurs[c]),
        },
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        children: [
          for (var l = 0; l < t.nbLignes; l++)
            TableRow(children: [
              for (var c = 0; c < t.nbColonnes; c++)
                widget.cellule(context, l, c),
            ]),
        ],
      );
      if (!r.defilement) return table;
      // Σmin > largeur : le tableau garde sa largeur Σmin et défile
      // horizontalement, sans que la page ni les autres éléments ne bougent.
      return Scrollbar(
        controller: _defilement,
        thumbVisibility: true,
        child: SingleChildScrollView(
          controller: _defilement,
          scrollDirection: Axis.horizontal,
          // Marge basse : la barre ne masque pas la dernière ligne.
          child: Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: table,
          ),
        ),
      );
    });

    final afficherTitre = t.titre.isNotEmpty || suffixe != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [if (afficherTitre) titre, grille],
    );
  }
}
