import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../data/models/template_definition.dart';
import 'champ_apercu.dart';
import 'element_form_commun.dart';

/// Actions et état de l'éditeur partagés par les éléments (portés par
/// l'écran, qui tient le brouillon et la sélection).
class ActionsElement {
  const ActionsElement({
    required this.selection,
    required this.onSelectionner,
    required this.onModifier,
    required this.onDupliquer,
    required this.onAttribut,
    required this.estReplie,
    required this.onBasculerRepli,
  });

  /// Élément qui a le **focus** (null = aucun).
  final String? selection;
  final ValueChanged<String> onSelectionner;
  final ValueChanged<ElementModele> onModifier;

  /// Bascule d'un attribut par défaut depuis l'en-tête (écrit au brouillon).
  final void Function(ElementModele element, Attribut attribut, bool valeur)
      onAttribut;
  final ValueChanged<ElementModele> onDupliquer;
  final bool Function(String uuid) estReplie;
  final ValueChanged<String> onBasculerRepli;
}

/// Élément de l'éditeur de modèle, au principe du **focus** :
///
/// - **sans focus** : seul le **rendu réel** de l'élément est affiché, sans
///   cadre ni en-tête (léger contour au survol à la souris) ;
/// - **avec focus** (clic / tap) : contour `primary` et **en-tête d'actions**
///   (type, attributs actifs, Modifier / Dupliquer).
///
/// Un **bloc titré** affiche toujours son titre (avec le chevron de repli,
/// R2.11) et ses enfants, indentés derrière un filet `secondary` ; chaque
/// enfant prend le focus indépendamment. La poignée de glisser-déposer arrive
/// avec l'étape 6.5.
class ElementCard extends StatefulWidget {
  const ElementCard({
    super.key,
    required this.element,
    required this.actions,
  });

  final ElementModele element;
  final ActionsElement actions;

  @override
  State<ElementCard> createState() => _ElementCardState();
}

class _ElementCardState extends State<ElementCard> {
  bool _survol = false;

  @override
  Widget build(BuildContext context) {
    final e = widget.element;
    final actions = widget.actions;
    final focus = actions.selection == e.uuid;
    final desactive = e.attributs.desactive;

    final couleurBord = focus
        ? AppColors.primary
        : _survol
            ? Colors.grey.shade300
            : Colors.transparent;

    return MouseRegion(
      onEnter: (_) => setState(() => _survol = true),
      onExit: (_) => setState(() => _survol = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => actions.onSelectionner(e.uuid),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          margin: const EdgeInsets.symmetric(vertical: 3),
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            // Bordure toujours présente (transparente) : pas de saut de
            // mise en page au focus / survol.
            border: Border.all(color: couleurBord, width: 1.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (focus) _EnTete(element: e, actions: actions),
              // Désactivé par défaut : aperçu grisé, comme à la réalisation.
              Opacity(
                opacity: desactive ? 0.45 : 1,
                child: _contenu(e),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _contenu(ElementModele e) {
    const p = EdgeInsets.fromLTRB(12, 10, 12, 10);
    return switch (e) {
      ChampModele c => Padding(padding: p, child: ChampApercu(champ: c)),
      TexteModele t => Padding(padding: p, child: TexteApercu(texte: t)),
      BlocModele b => _ContenuBloc(bloc: b, actions: widget.actions),
      TableauModele t => Padding(padding: p, child: _ApercuTableau(tableau: t)),
    };
  }
}

/// En-tête d'actions, affiché seulement sur l'élément qui a le focus : type à
/// gauche ; à droite, les **attributs** applicables en boutons bascule, un
/// séparateur, puis Modifier / Dupliquer.
class _EnTete extends StatelessWidget {
  const _EnTete({required this.element, required this.actions});

  final ElementModele element;
  final ActionsElement actions;

  @override
  Widget build(BuildContext context) {
    final e = element;
    final (IconData icone, String type) = switch (e) {
      ChampModele c => (iconeChamp(c.type), c.type.libelle),
      TexteModele() => (Icons.notes, 'Texte'),
      BlocModele() => (Icons.view_agenda_outlined, 'Bloc titré'),
      TableauModele() => (Icons.table_chart_outlined, 'Tableau'),
    };

    return Container(
      color: AppColors.secondaryLight.withValues(alpha: 0.35),
      padding: const EdgeInsets.fromLTRB(12, 0, 4, 0),
      child: Row(
        children: [
          Icon(icone, size: 16, color: AppColors.primaryDark),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              type,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: AppColors.primaryDark,
                fontSize: 12,
              ),
            ),
          ),
          for (final a in e.attributsApplicables)
            _BasculeAttribut(
              attribut: a,
              actif: e.attributs.valeur(a),
              bloc: e is BlocModele || e is TableauModele,
              onChanged: (v) => actions.onAttribut(e, a, v),
            ),
          Container(
            width: 1,
            height: 20,
            margin: const EdgeInsets.symmetric(horizontal: 6),
            color: AppColors.primaryDark.withValues(alpha: 0.25),
          ),
          IconButton(
            tooltip: 'Modifier',
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.edit_outlined, size: 18),
            onPressed: () => actions.onModifier(e),
          ),
          IconButton(
            tooltip: 'Dupliquer',
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.copy_outlined, size: 18),
            onPressed: () => actions.onDupliquer(e),
          ),
        ],
      ),
    );
  }

}

/// Bouton bascule d'un attribut par défaut : icône outline (inactif) /
/// pleine sur pastille `secondary` (actif).
class _BasculeAttribut extends StatelessWidget {
  const _BasculeAttribut({
    required this.attribut,
    required this.actif,
    required this.bloc,
    required this.onChanged,
  });

  final Attribut attribut;
  final bool actif;
  final bool bloc;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: attribut.aide(bloc: bloc),
      isSelected: actif,
      visualDensity: VisualDensity.compact,
      iconSize: 18,
      icon: Icon(attribut.icone, color: Colors.grey.shade600),
      selectedIcon: Icon(attribut.iconeActive, color: AppColors.primaryDark),
      style: IconButton.styleFrom(
          backgroundColor: actif ? AppColors.secondary : null),
      onPressed: () => onChanged(!actif),
    );
  }
}

/// Icône d'un type de champ (en-tête, palette).
IconData iconeChamp(TypeChamp t) => switch (t) {
      TypeChamp.texteCourt => Icons.short_text,
      TypeChamp.texteLong => Icons.subject,
      TypeChamp.mesure => Icons.straighten,
      TypeChamp.echelle => Icons.linear_scale,
      TypeChamp.choixMultiple => Icons.check_box_outlined,
      TypeChamp.choixUnique => Icons.radio_button_checked,
      TypeChamp.listeDeroulante => Icons.arrow_drop_down_circle_outlined,
      TypeChamp.photo => Icons.photo_camera_outlined,
      TypeChamp.video => Icons.videocam_outlined,
      TypeChamp.bodyChart => Icons.accessibility_new,
      TypeChamp.score => Icons.calculate_outlined,
    };

/// Bloc titré : titre (toujours visible, avec chevron de repli) puis enfants
/// indentés derrière un filet `secondary` (lisibilité des niveaux).
class _ContenuBloc extends StatelessWidget {
  const _ContenuBloc({required this.bloc, required this.actions});

  final BlocModele bloc;
  final ActionsElement actions;

  @override
  Widget build(BuildContext context) {
    final replie = actions.estReplie(bloc.uuid);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 4, 8, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              IconButton(
                tooltip: replie ? 'Déplier' : 'Replier',
                visualDensity: VisualDensity.compact,
                icon: Icon(replie ? Icons.chevron_right : Icons.expand_more,
                    color: AppColors.primary),
                onPressed: () => actions.onBasculerRepli(bloc.uuid),
              ),
              Expanded(
                child: Text(
                  bloc.titre.isEmpty ? 'Sans titre' : bloc.titre,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: AppColors.primary, fontWeight: FontWeight.w600),
                ),
              ),
              if (replie)
                Text(
                  '${bloc.elements.length} élément'
                  '${bloc.elements.length > 1 ? 's' : ''}',
                  style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                ),
            ],
          ),
          if (!replie)
            Container(
              margin: const EdgeInsets.only(left: 18),
              padding: const EdgeInsets.only(left: 8),
              decoration: const BoxDecoration(
                border: Border(
                    left: BorderSide(color: AppColors.secondary, width: 3)),
              ),
              child: bloc.elements.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.symmetric(
                          vertical: 10, horizontal: 4),
                      child: Text('Bloc vide.',
                          style: TextStyle(color: Colors.grey.shade500)),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final e in bloc.elements)
                          ElementCard(
                              key: ValueKey(e.uuid),
                              element: e,
                              actions: actions),
                      ],
                    ),
            ),
        ],
      ),
    );
  }
}

/// Aperçu d'un tableau : titre, en-têtes de colonnes / lignes et cases (vides
/// ou libellé du champ). L'édition de la grille arrive à l'étape 6.6.
class _ApercuTableau extends StatelessWidget {
  const _ApercuTableau({required this.tableau});

  final TableauModele tableau;

  @override
  Widget build(BuildContext context) {
    final t = tableau;
    final bord = BorderSide(color: Colors.grey.shade300);
    Widget cellule(Widget child, {bool entete = false}) => Container(
          padding: const EdgeInsets.all(8),
          color: entete ? AppColors.secondaryLight.withValues(alpha: 0.25) : null,
          child: child,
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Text(t.titre.isEmpty ? 'Sans titre' : t.titre,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.primary, fontWeight: FontWeight.w600)),
        ),
        Table(
          border: TableBorder.all(color: bord.color),
          defaultVerticalAlignment: TableCellVerticalAlignment.middle,
          children: [
            TableRow(children: [
              cellule(const SizedBox.shrink(), entete: true),
              for (final c in t.colonnes)
                cellule(
                    Text(c,
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    entete: true),
            ]),
            for (var l = 0; l < t.lignes.length; l++)
              TableRow(children: [
                cellule(
                    Text(t.lignes[l],
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    entete: true),
                for (var c = 0; c < t.colonnes.length; c++)
                  cellule(Text(
                    t.cases[l][c]?.libelle ?? '—',
                    style: TextStyle(
                        color: t.cases[l][c] == null ? Colors.grey : null),
                  )),
              ]),
          ],
        ),
      ],
    );
  }
}
