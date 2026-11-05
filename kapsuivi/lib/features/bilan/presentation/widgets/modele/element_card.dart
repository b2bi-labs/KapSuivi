import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../data/models/template_definition.dart';
import 'champ_apercu.dart';
import 'element_form_commun.dart';
import 'glisser_deposer.dart';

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
    required this.glisser,
    this.emplacement,
    this.onSelectionnerEmplacement,
  });

  /// Glisser-déposer (poignée, cibles de dépôt).
  final ControleurGlisser glisser;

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

  /// Emplacement sélectionné (case de tableau ou colonne) pour l'insertion par
  /// clic depuis la palette (R2.39, R2.48), ou null.
  final EmplacementSelectionne? emplacement;

  /// Sélectionne / désélectionne un emplacement (case vide ou colonne).
  final ValueChanged<EmplacementSelectionne?>? onSelectionnerEmplacement;
}

/// Emplacement d'insertion sélectionné : une case de tableau, ou une colonne.
sealed class EmplacementSelectionne {
  const EmplacementSelectionne();
}

class CaseSelectionnee extends EmplacementSelectionne {
  const CaseSelectionnee(this.tableauUuid, this.ligne, this.colonne);
  final String tableauUuid;
  final int ligne;
  final int colonne;

  @override
  bool operator ==(Object other) =>
      other is CaseSelectionnee &&
      other.tableauUuid == tableauUuid &&
      other.ligne == ligne &&
      other.colonne == colonne;

  @override
  int get hashCode => Object.hash(tableauUuid, ligne, colonne);
}

class ColonneSelectionnee extends EmplacementSelectionne {
  const ColonneSelectionnee(this.colonnesUuid, this.colonne);
  final String colonnesUuid;
  final int colonne;

  @override
  bool operator ==(Object other) =>
      other is ColonneSelectionnee &&
      other.colonnesUuid == colonnesUuid &&
      other.colonne == colonne;

  @override
  int get hashCode => Object.hash(colonnesUuid, colonne);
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
/// enfant prend le focus indépendamment.
///
/// **Glisser-déposer** (R2.17, R2.18) : l'élément se déplace par la poignée de
/// son en-tête ; il est aussi **cible** de dépôt — moitié haute = insertion
/// avant, moitié basse = après, matérialisée par un trait (accent si valide,
/// rouge si refusé). La cible la plus profonde l'emporte (enfant d'un bloc).
class ElementCard extends StatefulWidget {
  const ElementCard({
    super.key,
    required this.element,
    required this.conteneurUuid,
    required this.index,
    required this.actions,
    this.enCase = false,
    this.colonne,
  });

  final ElementModele element;

  /// Section, bloc titré ou bloc colonnes contenant l'élément, et sa position
  /// (dépôt avant / après).
  final String conteneurUuid;
  final int index;

  /// Index de la colonne si le conteneur est un bloc colonnes (le dépôt
  /// avant / après vise alors cette colonne).
  final int? colonne;

  final ActionsElement actions;

  /// L'élément occupe une **case de tableau** (R2.37) : pas de libellé affiché,
  /// pas de bascules d'attributs, pas de cible de dépôt avant / après (le
  /// tableau gère ses propres dépôts par case).
  final bool enCase;

  @override
  State<ElementCard> createState() => _ElementCardState();
}

class _ElementCardState extends State<ElementCard> {
  bool _survol = false;

  /// Dépôt en cours de survol : avant (true) / après (false), null sinon.
  bool? _avant;
  bool _depotValide = true;

  DestinationModele _destination(bool avant) {
    final index = widget.index + (avant ? 0 : 1);
    return widget.colonne != null
        ? DansColonne(widget.conteneurUuid,
            colonne: widget.colonne!, index: index)
        : DansConteneur(widget.conteneurUuid, index: index);
  }

  void _survolDepot(DragTargetDetails<DonneeGlisser> d) {
    final box = context.findRenderObject();
    if (box is! RenderBox) return;
    final avant = box.globalToLocal(d.offset).dy < box.size.height / 2;
    final valide =
        widget.actions.glisser.verifier(d.data, _destination(avant)) == null;
    if (avant != _avant || valide != _depotValide) {
      setState(() {
        _avant = avant;
        _depotValide = valide;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.element;
    final actions = widget.actions;
    final focus = actions.selection == e.uuid;
    final desactive = e.attributs.desactive;
    final deplace = actions.glisser.enGlissement == e.uuid;

    final couleurBord = focus
        ? AppColors.primary
        : _survol
            ? Colors.grey.shade300
            : Colors.transparent;

    final element = MouseRegion(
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
              if (focus) _EnTete(element: e, actions: actions, enCase: widget.enCase),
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

    // En case de tableau, pas de cible avant / après : les dépôts et échanges
    // sont gérés par la case elle-même (R2.41). La poignée reste une source.
    if (widget.enCase) {
      return Opacity(opacity: deplace ? 0.4 : 1, child: element);
    }

    return DragTarget<DonneeGlisser>(
      // Toujours candidat (la cible la plus profonde capte le survol) ; la
      // validité dépend de la moitié survolée, évaluée dans onMove.
      onWillAcceptWithDetails: (_) => true,
      onMove: _survolDepot,
      onLeave: (_) => setState(() => _avant = null),
      onAcceptWithDetails: (d) {
        final avant = _avant ?? true;
        setState(() => _avant = null);
        final dest = _destination(avant);
        if (actions.glisser.verifier(d.data, dest) == null) {
          actions.glisser.deposer(d.data, dest);
        }
      },
      builder: (context, _, _) => Opacity(
        // L'élément déplacé reste visible, estompé, à sa place d'origine.
        opacity: deplace ? 0.4 : 1,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            element,
            if (_avant != null)
              Positioned(
                left: 0,
                right: 0,
                top: _avant! ? 0 : null,
                bottom: _avant! ? null : 0,
                child: IndicateurInsertion(valide: _depotValide),
              ),
          ],
        ),
      ),
    );
  }

  Widget _contenu(ElementModele e) {
    const p = EdgeInsets.fromLTRB(12, 10, 12, 10);
    // En case : rendu compact, sans libellé ni indicateurs (R2.37).
    if (widget.enCase) {
      return Padding(
        padding: const EdgeInsets.all(6),
        child: switch (e) {
          ChampModele c => ChampApercu(champ: c, masquerLibelle: true),
          TexteModele t => TexteApercu(texte: t),
          _ => const SizedBox.shrink(),
        },
      );
    }
    return switch (e) {
      ChampModele c => Padding(
          padding: p,
          child: ChampApercu(
              champ: c, suffixeLibelle: IndicateursAttributs.de(c))),
      TexteModele t => Padding(
          padding: p,
          child: TexteApercu(texte: t, prefixe: IndicateursAttributs.de(t))),
      BlocModele b => _ContenuBloc(bloc: b, actions: widget.actions),
      TableauModele t => Padding(
          padding: p,
          child: _ApercuTableau(tableau: t, actions: widget.actions)),
      ColonnesModele col =>
        Padding(padding: p, child: _ContenuColonnes(colonnes: col, actions: widget.actions)),
    };
  }
}

/// En-tête d'actions, affiché seulement sur l'élément qui a le focus : type à
/// gauche ; à droite, les **attributs** applicables en boutons bascule, un
/// séparateur, puis Modifier / Dupliquer.
class _EnTete extends StatelessWidget {
  const _EnTete({
    required this.element,
    required this.actions,
    this.enCase = false,
  });

  final ElementModele element;
  final ActionsElement actions;

  /// En case de tableau : pas de bascules d'attributs (R2.40).
  final bool enCase;

  @override
  Widget build(BuildContext context) {
    final e = element;
    final (IconData icone, String type) = switch (e) {
      ChampModele c => (iconeChamp(c.type), c.type.libelle),
      TexteModele() => (Icons.notes, 'Texte fixe'),
      BlocModele() => (Icons.view_agenda_outlined, 'Bloc titré'),
      TableauModele() => (Icons.table_chart_outlined, 'Tableau'),
      ColonnesModele() => (Icons.view_column_outlined, 'Colonnes'),
    };

    return Container(
      color: AppColors.secondaryLight.withValues(alpha: 0.35),
      padding: const EdgeInsets.fromLTRB(0, 0, 4, 0),
      child: Row(
        children: [
          // Poignée : glisser immédiat, souris comme tactile (c'est une
          // poignée dédiée, elle ne gêne pas le défilement).
          SourceGlisser(
            donnee: () => ElementExistant(e.uuid),
            icone: icone,
            libelle: _libelleGlisse(e, type),
            controleur: actions.glisser,
            appuiLong: false,
            child: const MouseRegion(
              cursor: SystemMouseCursors.grab,
              child: Tooltip(
                message: 'Glisser pour déplacer',
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                  child: Icon(Icons.drag_indicator,
                      size: 20, color: AppColors.primaryDark),
                ),
              ),
            ),
          ),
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
          if (!enCase)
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

/// Libellé de l'aperçu de glisser : titre / libellé / début du texte.
String _libelleGlisse(ElementModele e, String type) {
  final l = switch (e) {
    ChampModele c => c.libelle,
    TexteModele t => t.contenu,
    BlocModele b => b.titre,
    TableauModele t => t.titre,
    ColonnesModele() => '',
  };
  return l.trim().isEmpty ? type : l.trim();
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
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        bloc.titre.isEmpty ? 'Sans titre' : bloc.titre,
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600),
                      ),
                    ),
                    if (IndicateursAttributs.de(bloc) case final ind?) ...[
                      const SizedBox(width: 8),
                      ind,
                    ],
                  ],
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
            // Le fond (quasi) blanc du bloc est porté par un **Material**
            // (et non un DecoratedBox) : les ListTile / Radio / Checkbox des
            // aperçus peignent alors leur fond et leur ink sur ce Material,
            // sans l'avertissement « ListTile background may be invisible »
            // (qui survient si un conteneur opaque s'intercale entre le
            // ListTile et le Material le plus proche).
            // Le fond (quasi) blanc du bloc est porté par un **Material**
            // (et non un DecoratedBox) : les ListTile / Radio / Checkbox des
            // aperçus peignent alors leur fond et leur ink sur ce Material,
            // sans l'avertissement « ListTile background may be invisible »
            // (qui survient si un conteneur opaque s'intercale entre le
            // ListTile et le Material le plus proche).
            Padding(
              padding: const EdgeInsets.only(left: 18, top: 2),
              child: Material(
                color: Theme.of(context).brightness == Brightness.dark
                    ? AppColors.cardDark
                    : AppColors.cardLight,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: BorderSide(color: Colors.grey.shade200),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(6),
                  child: bloc.elements.isEmpty
                  // Bloc vide : zone de dépôt (R2.17).
                  ? ZoneDepot(
                      destination: DansConteneur(bloc.uuid, index: 0),
                      controleur: actions.glisser,
                      builder: (context, survol) => _ZoneVide(
                        texte: 'Bloc vide. Glissez-y des éléments.',
                        survol: survol,
                      ),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (var i = 0; i < bloc.elements.length; i++)
                          ElementCard(
                              key: ValueKey(bloc.elements[i].uuid),
                              element: bloc.elements[i],
                              conteneurUuid: bloc.uuid,
                              index: i,
                              actions: actions),
                      ],
                    ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Bloc colonnes : 2 à 4 colonnes de largeurs égales séparées par des filets,
/// empilées sous 600 px (R2.50). Chaque colonne est une liste d'éléments +
/// une zone de dépôt / sélection en fin.
class _ContenuColonnes extends StatelessWidget {
  const _ContenuColonnes({required this.colonnes, required this.actions});

  final ColonnesModele colonnes;
  final ActionsElement actions;

  @override
  Widget build(BuildContext context) {
    // Filet gauche sur chaque colonne sauf la première (remplace un
    // VerticalDivider sous IntrinsicHeight, incompatible avec le LayoutBuilder
    // de l'échelle).
    Widget colonne(int i, {bool filet = false}) {
      final elements = colonnes.colonnes[i];
      return Container(
        padding: EdgeInsets.only(left: filet ? 8 : 0),
        decoration: filet
            ? const BoxDecoration(
                border: Border(
                    left: BorderSide(color: Color(0x22000000), width: 1)))
            : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var j = 0; j < elements.length; j++)
              ElementCard(
                key: ValueKey(elements[j].uuid),
                element: elements[j],
                conteneurUuid: colonnes.uuid,
                index: j,
                colonne: i,
                actions: actions,
              ),
            _ZoneColonne(colonnes: colonnes, colonne: i, actions: actions),
          ],
        ),
      );
    }

    return LayoutBuilder(builder: (context, constraints) {
      final empile = constraints.maxWidth < 600;
      if (empile) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [for (var i = 0; i < colonnes.nbColonnes; i++) colonne(i)],
        );
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < colonnes.nbColonnes; i++)
            Expanded(child: colonne(i, filet: i > 0)),
        ],
      );
    });
  }
}

/// Zone de fin de colonne : sélection (clic → insertion palette) + dépôt.
class _ZoneColonne extends StatelessWidget {
  const _ZoneColonne({
    required this.colonnes,
    required this.colonne,
    required this.actions,
  });

  final ColonnesModele colonnes;
  final int colonne;
  final ActionsElement actions;

  @override
  Widget build(BuildContext context) {
    final empl = ColonneSelectionnee(colonnes.uuid, colonne);
    final selectionnee = actions.emplacement == empl;
    final vide = colonnes.colonnes[colonne].isEmpty;
    return ZoneDepot(
      destination: DansColonne(colonnes.uuid, colonne: colonne),
      controleur: actions.glisser,
      builder: (context, survol) {
        final couleur = switch (survol) {
          true => AppColors.accent.withValues(alpha: 0.15),
          false => AppColors.error.withValues(alpha: 0.12),
          null => selectionnee
              ? AppColors.secondary.withValues(alpha: 0.3)
              : null,
        };
        return InkWell(
          onTap: () => actions.onSelectionnerEmplacement
              ?.call(selectionnee ? null : empl),
          child: Container(
            margin: const EdgeInsets.all(2),
            padding: const EdgeInsets.symmetric(vertical: 10),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: couleur,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: selectionnee ? AppColors.primary : Colors.grey.shade300,
                style: vide ? BorderStyle.solid : BorderStyle.none,
              ),
            ),
            child: Text(
              vide ? 'Colonne vide' : '+ ici',
              style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
            ),
          ),
        );
      },
    );
  }
}

/// Zone vide recevant un dépôt (bloc vide, section vide) : bordure `accent`
/// si le dépôt survolé est valide, rouge s'il est refusé.
class _ZoneVide extends StatelessWidget {
  const _ZoneVide({required this.texte, required this.survol});

  final String texte;
  final bool? survol;

  @override
  Widget build(BuildContext context) {
    final couleur = switch (survol) {
      true => AppColors.accent,
      false => AppColors.error,
      null => Colors.transparent,
    };
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: couleur, width: 1.5),
      ),
      child: Text(texte, style: TextStyle(color: Colors.grey.shade500)),
    );
  }
}

/// Aperçu d'un tableau : titre, en-têtes de colonnes / lignes et cases (vides
/// grille sans en-têtes (R2.34), chaque case montrant le rendu réel compact de
/// son contenu (R2.40) ou une zone de dépôt / sélection si elle est vide.
/// Trop étroit : défilement horizontal local, largeur prévue conservée (R2.42).
class _ApercuTableau extends StatelessWidget {
  const _ApercuTableau({required this.tableau, required this.actions});

  final TableauModele tableau;
  final ActionsElement actions;

  /// Largeur minimale d'une colonne (R2.42).
  static const double _largeurColonne = 150;

  @override
  Widget build(BuildContext context) {
    final t = tableau;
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
          if (IndicateursAttributs.de(t) case final ind?) ...[
            if (t.titre.isNotEmpty) const SizedBox(width: 8),
            ind,
          ],
        ],
      ),
    );

    // TODO(dette, R2.42) : améliorer la largeur des colonnes du tableau.
    // Actuellement toutes les colonnes ont la même largeur fixe
    // (_largeurColonne) ou se partagent l'espace à égalité (FlexColumnWidth) ;
    // la spec demande une largeur **adaptée au contenu** de chaque colonne
    // (IntrinsicColumnWidth bornée à un minimum), avec retour à la ligne, et le
    // basculement vers le défilement horizontal seulement quand la somme des
    // largeurs minimales dépasse la place. À retravailler.
    final grille = LayoutBuilder(builder: (context, constraints) {
      final largeurPrevue = t.nbColonnes * _largeurColonne;
      final tient = largeurPrevue <= constraints.maxWidth;
      final table = Table(
        border: TableBorder.all(color: Colors.grey.shade300),
        defaultColumnWidth: tient
            ? const FlexColumnWidth()
            : const FixedColumnWidth(_largeurColonne),
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        children: [
          for (var l = 0; l < t.nbLignes; l++)
            TableRow(children: [
              for (var c = 0; c < t.nbColonnes; c++) _cellule(context, l, c),
            ]),
        ],
      );
      if (tient) return table;
      // Largeur prévue conservée, défilement horizontal propre au tableau.
      return Scrollbar(
        thumbVisibility: true,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(width: largeurPrevue, child: table),
        ),
      );
    });

    final afficherTitre = t.titre.isNotEmpty || IndicateursAttributs.de(t) != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [if (afficherTitre) titre, grille],
    );
  }

  Widget _cellule(BuildContext context, int ligne, int colonne) {
    final contenu = tableau.cases[ligne][colonne];
    if (contenu != null) {
      return Padding(
        padding: const EdgeInsets.all(4),
        child: ElementCard(
          key: ValueKey(contenu.uuid),
          element: contenu,
          conteneurUuid: tableau.uuid,
          index: ligne * tableau.nbColonnes + colonne,
          actions: actions,
          enCase: true,
        ),
      );
    }
    return _CaseVide(
      tableau: tableau,
      ligne: ligne,
      colonne: colonne,
      actions: actions,
    );
  }
}

/// Case vide d'un tableau : sélectionnable (clic → insertion palette, R2.39)
/// et cible de dépôt (champ admis / texte fixe).
class _CaseVide extends StatelessWidget {
  const _CaseVide({
    required this.tableau,
    required this.ligne,
    required this.colonne,
    required this.actions,
  });

  final TableauModele tableau;
  final int ligne;
  final int colonne;
  final ActionsElement actions;

  @override
  Widget build(BuildContext context) {
    final empl = CaseSelectionnee(tableau.uuid, ligne, colonne);
    final selectionnee = actions.emplacement == empl;
    return ZoneDepot(
      destination: DansCase(tableau.uuid, ligne: ligne, colonne: colonne),
      controleur: actions.glisser,
      builder: (context, survol) {
        final couleur = switch (survol) {
          true => AppColors.accent.withValues(alpha: 0.2),
          false => AppColors.error.withValues(alpha: 0.15),
          null => selectionnee
              ? AppColors.secondary.withValues(alpha: 0.3)
              : null,
        };
        return InkWell(
          onTap: () => actions.onSelectionnerEmplacement
              ?.call(selectionnee ? null : empl),
          child: Container(
            constraints: const BoxConstraints(minHeight: 44),
            alignment: Alignment.center,
            color: couleur,
            child: Icon(
              selectionnee ? Icons.add : Icons.add_box_outlined,
              size: 18,
              color: selectionnee ? AppColors.primary : Colors.grey.shade400,
            ),
          ),
        );
      },
    );
  }
}
