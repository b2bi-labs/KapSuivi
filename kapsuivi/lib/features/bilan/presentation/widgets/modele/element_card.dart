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
}

/// Élément de l'éditeur de modèle, au principe du **focus** :
///
/// - **sans focus** : seul le **rendu réel** de l'élément est affiché, sans
///   cadre ni en-tête (léger contour au survol à la souris) ;
/// - **avec focus** (clic / tap) : contour `primary` et **en-tête d'actions**
///   (type, attributs actifs, Modifier / Dupliquer).
///
/// Un **bloc titré** affiche toujours son titre (avec le chevron de repli,
/// R2.11) et ses enfants, posés sur un **fond clair** qui marque les limites
/// du bloc ; chaque enfant prend le focus indépendamment.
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
  });

  final ElementModele element;

  /// Section ou bloc titré contenant l'élément, et sa position (dépôt avant /
  /// après).
  final String conteneurUuid;
  final int index;

  final ActionsElement actions;

  @override
  State<ElementCard> createState() => _ElementCardState();
}

class _ElementCardState extends State<ElementCard> {
  bool _survol = false;

  /// Dépôt en cours de survol : avant (true) / après (false), null sinon.
  bool? _avant;
  bool _depotValide = true;

  DestinationModele _destination(bool avant) => DansConteneur(
      widget.conteneurUuid,
      index: widget.index + (avant ? 0 : 1));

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
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (focus) _EnTete(element: e, actions: actions),
                      // Désactivé par défaut : aperçu grisé, comme à la
                      // réalisation.
                      Opacity(
                        opacity: desactive ? 0.45 : 1,
                        child: _contenu(e),
                      ),
                    ],
                  ),
                ),
                // Gouttière d'attributs à droite, hors de la largeur de
                // l'aperçu : icônes grises des attributs actifs hors focus ;
                // boutons bascule sur fond coloré au focus. Le bloc titré gère
                // ses attributs sur la ligne de son titre (voir _ContenuBloc).
                if (e is! BlocModele)
                  _GouttiereAttributs(
                      element: e, actions: actions, focus: focus),
              ],
            ),
          ),
        ),
      ),
    );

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
    // Attributs actifs, rappelés discrètement sur la ligne du libellé de
    // l'aperçu (en plus des bascules de l'en-tête).
    final actifs = [
      for (final a in e.attributsApplicables)
        if (e.attributs.valeur(a)) a,
    ];
    return switch (e) {
      ChampModele c => Padding(
          padding: p, child: ChampApercu(champ: c, attributsActifs: actifs)),
      TexteModele t => Padding(
          padding: p, child: TexteApercu(texte: t, attributsActifs: actifs)),
      BlocModele b => _ContenuBloc(bloc: b, actions: widget.actions),
      TableauModele t => Padding(
          padding: p,
          child: _ApercuTableau(tableau: t, glisser: widget.actions.glisser)),
    };
  }
}

/// En-tête d'actions, affiché seulement sur l'élément qui a le focus : poignée
/// de glisser + type à gauche ; à droite, Modifier / Dupliquer. Les attributs
/// sont dans la **gouttière** de droite (`_GouttiereAttributs`), pas ici.
class _EnTete extends StatelessWidget {
  const _EnTete({required this.element, required this.actions});

  final ElementModele element;
  final ActionsElement actions;

  @override
  Widget build(BuildContext context) {
    final e = element;
    final (IconData icone, String type) = switch (e) {
      ChampModele c => (iconeChamp(c.type), c.type.libelle),
      TexteModele() => (Icons.notes, 'Texte fixe'),
      BlocModele() => (Icons.view_agenda_outlined, 'Bloc titré'),
      TableauModele() => (Icons.table_chart_outlined, 'Tableau'),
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

/// Gouttière d'attributs à droite d'un élément (hors de la largeur de
/// l'aperçu, largeur fixe `kGouttiereAttributsLargeur` = deux boutons de large).
///
///  - **hors focus** : rappel discret, en lecture seule, des attributs
///    **actifs** (icônes grises en grille 2×2), fond transparent ;
///  - **au focus** : **boutons bascule** de tous les attributs applicables
///    (grille 2×2) sur fond coloré, comme l'en-tête.
///
/// Vide (mais de largeur constante) si l'élément n'a aucun attribut actif et
/// n'a pas le focus → l'aperçu garde toujours la même largeur.
class _GouttiereAttributs extends StatelessWidget {
  const _GouttiereAttributs({
    required this.element,
    required this.actions,
    required this.focus,
  });

  final ElementModele element;
  final ActionsElement actions;
  final bool focus;

  @override
  Widget build(BuildContext context) {
    final e = element;
    final bloc = e is BlocModele || e is TableauModele;

    final Widget contenu;
    if (focus) {
      // Tous les attributs applicables, en boutons bascule (grille 2×2).
      contenu = Wrap(
        spacing: 2,
        runSpacing: 2,
        alignment: WrapAlignment.center,
        children: [
          for (final a in e.attributsApplicables)
            _BasculeAttribut(
              attribut: a,
              actif: e.attributs.valeur(a),
              bloc: bloc,
              onChanged: (v) => actions.onAttribut(e, a, v),
            ),
        ],
      );
    } else {
      // Rappel discret des attributs actifs seulement.
      contenu = AttributsActifsLigne(
        attributs: [
          for (final a in e.attributsApplicables)
            if (e.attributs.valeur(a)) a,
        ],
        bloc: bloc,
      );
    }

    return Container(
      width: kGouttiereAttributsLargeur,
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
      color: focus ? AppColors.secondaryLight.withValues(alpha: 0.35) : null,
      child: contenu,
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
      padding: const EdgeInsets.all(4),
      // Taille bornée pour garantir deux boutons par ligne dans la gouttière.
      constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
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
/// posés sur un **fond clair** qui marque les limites du bloc (lisibilité des niveaux).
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
                Padding(
                  padding: const EdgeInsets.only(left: 6),
                  child: Text(
                    '${bloc.elements.length} élément'
                    '${bloc.elements.length > 1 ? 's' : ''}',
                    style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                  ),
                ),
              // Attributs du bloc, sur la ligne du titre (le bloc est exclu de
              // la gouttière globale) : bascules au focus, rappel gris sinon.
              if (actions.selection == bloc.uuid)
                for (final a in bloc.attributsApplicables)
                  _BasculeAttribut(
                    attribut: a,
                    actif: bloc.attributs.valeur(a),
                    bloc: true,
                    onChanged: (v) => actions.onAttribut(bloc, a, v),
                  )
              else
                AttributsActifsLigne(
                  attributs: [
                    for (final a in bloc.attributsApplicables)
                      if (bloc.attributs.valeur(a)) a,
                  ],
                  bloc: true,
                ),
            ],
          ),
          if (!replie)
            Container(
              margin: const EdgeInsets.only(left: 18, top: 2),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.secondaryLight.withValues(alpha: 0.22),
                borderRadius: BorderRadius.circular(8),
              ),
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
        ],
      ),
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
/// ou libellé du champ). Une case **vide** reçoit un champ par dépôt (R2.17).
/// L'édition de la grille arrive à l'étape 6.6.
class _ApercuTableau extends StatelessWidget {
  const _ApercuTableau({required this.tableau, required this.glisser});

  final TableauModele tableau;
  final ControleurGlisser glisser;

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
                  t.cases[l][c] != null
                      ? cellule(Text(t.cases[l][c]!.libelle))
                      : ZoneDepot(
                          destination:
                              DansCase(t.uuid, ligne: l, colonne: c),
                          controleur: glisser,
                          builder: (context, survol) => Container(
                            padding: const EdgeInsets.all(8),
                            color: switch (survol) {
                              true => AppColors.accent.withValues(alpha: 0.2),
                              false => AppColors.error.withValues(alpha: 0.15),
                              null => null,
                            },
                            child: const Text('—',
                                style: TextStyle(color: Colors.grey)),
                          ),
                        ),
              ]),
          ],
        ),
      ],
    );
  }
}
