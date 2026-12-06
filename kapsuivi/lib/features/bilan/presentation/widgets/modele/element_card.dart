import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../data/models/template_definition.dart';
import '../disposition/disposition_bloc.dart';
import '../disposition/disposition_colonnes.dart';
import '../disposition/disposition_tableau.dart';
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
    this.ciblage,
  });

  /// Actions **neutres** pour un rendu en **lecture seule** d'un élément
  /// (aperçu d'une section à l'import, R2.54) : aucun focus ni en-tête
  /// d'actions, aucune modification, tout dépôt refusé. Seul le repli des
  /// blocs titrés reste possible, porté par l'appelant.
  factory ActionsElement.apercu({
    required bool Function(String uuid) estReplie,
    required ValueChanged<String> onBasculerRepli,
  }) =>
      ActionsElement(
        selection: null,
        onSelectionner: (_) {},
        onModifier: (_) {},
        onDupliquer: (_) {},
        onAttribut: (_, _, _) {},
        estReplie: estReplie,
        onBasculerRepli: onBasculerRepli,
        glisser: ControleurGlisser(
          verifier: (_, _) => RefusInsertion.destinationIntrouvable,
          deposer: (_, _) {},
          enGlissement: null,
          onDebut: (_) {},
          onFin: () {},
          onDeplacement: (_) {},
        ),
      );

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

  /// Non null : l'éditeur est en mode « cliquer sur l'élément à lier à un
  /// texte fixe » (voir [CiblageLien]).
  final CiblageLien? ciblage;
}

/// Mode **sélection de la cible d'un lien** : les éléments [eligibles] sont
/// mis en évidence et un clic sur l'un d'eux appelle [onChoisir] ; le focus,
/// l'en-tête d'actions et le glisser sont suspendus, et les autres éléments
/// restent inertes (les textes sont estompés).
class CiblageLien {
  const CiblageLien({required this.eligibles, required this.onChoisir});

  /// `uuid` des champs, blocs titrés et tableaux de la section du texte.
  final Set<String> eligibles;
  final ValueChanged<String> onChoisir;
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
    final ciblage = actions.ciblage;
    // Mode « choisir la cible d'un lien » : plus de focus ni d'en-tête.
    final focus = ciblage == null && actions.selection == e.uuid;
    final eligible = ciblage?.eligibles.contains(e.uuid) ?? false;
    final desactive = e.attributs.desactive;
    final deplace = actions.glisser.enGlissement == e.uuid;

    final couleurBord = ciblage != null
        ? (eligible
            ? (_survol ? AppColors.accent : AppColors.accent.withValues(alpha: 0.55))
            : Colors.transparent)
        : focus
            ? AppColors.primary
            : _survol
                ? Colors.grey.shade300
                : Colors.transparent;

    // Un texte (jamais cible) est estompé pendant le choix de la cible.
    final estompe = ciblage != null && !eligible && e is TexteModele;

    final element = MouseRegion(
      cursor: eligible ? SystemMouseCursors.click : MouseCursor.defer,
      onEnter: (_) => setState(() => _survol = true),
      onExit: (_) => setState(() => _survol = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: ciblage != null
            ? (eligible ? () => ciblage.onChoisir(e.uuid) : null)
            : () => actions.onSelectionner(e.uuid),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          margin: const EdgeInsets.symmetric(vertical: 3),
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: eligible && _survol
                ? AppColors.accent.withValues(alpha: 0.12)
                : null,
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
                opacity: desactive || estompe ? 0.45 : 1,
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
        // 4 (cellule) + 1,5 (contour) + 4,5 = 10 px par côté : le remplissage
        // de 2 × 10 px supposé par la mesure des colonnes (MesureColonnes).
        padding: const EdgeInsets.symmetric(horizontal: 4.5, vertical: 6),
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
/// séparateur, puis Modifier / Dupliquer. En case de tableau, c'est la
/// version compacte [_EnTeteCase] (pas de bascules d'attributs, R2.40).
class _EnTete extends StatelessWidget {
  const _EnTete({
    required this.element,
    required this.actions,
    this.enCase = false,
  });

  final ElementModele element;
  final ActionsElement actions;

  /// En case de tableau : en-tête compact, sans bascules (R2.40, R2.42e).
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

    // En case de tableau (colonne de 120 px au plus étroit), l'en-tête doit
    // tenir sans élargir la colonne (R2.42e) : poignée + Modifier + Dupliquer,
    // le libellé du type n'occupant que la place restante.
    if (enCase) {
      return _EnTeteCase(
        element: e,
        actions: actions,
        icone: icone,
        type: type,
      );
    }

    // Poignée : glisser immédiat, souris comme tactile (c'est une poignée
    // dédiée, elle ne gêne pas le défilement). Largeur fixe : 32 px.
    final poignee = SourceGlisser(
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
    );

    final attributs = e.attributsApplicables;
    final bloc =
        e is BlocModele || e is TableauModele || e is ColonnesModele;
    // Texte lié à un champ : le symbole « lien » remplace le bouton
    // « invisible PDF » (qui ne se gère plus sur le texte).
    final lie = e is TexteModele && e.lieA != null;

    // Largeur nécessaire à la version complète : tous les boutons ont une
    // largeur fixe (_tailleBouton), donc le seuil est exact. Si elle manque,
    // les attributs, Modifier et Dupliquer passent dans un menu « ⋮ » : ils
    // restent atteignables dans une colonne étroite.
    final largeurComplete = _largeurPoignee +
        _largeurIconeType +
        _largeurTypeMin +
        _tailleBouton * (attributs.length + (lie ? 1 : 0) + 2) +
        _largeurFilet +
        _margeDroite;

    return LayoutBuilder(builder: (context, c) {
      final replie = c.maxWidth < largeurComplete;
      return Container(
        color: AppColors.secondaryLight.withValues(alpha: 0.35),
        padding: const EdgeInsets.fromLTRB(0, 0, _margeDroite, 0),
        child: Row(
          children: [
            poignee,
            if (!replie) ...[
              Icon(icone, size: 16, color: AppColors.primaryDark),
              const SizedBox(width: 6),
            ],
            Expanded(
              child: LayoutBuilder(
                builder: (context, t) => t.maxWidth < 28
                    ? const SizedBox.shrink()
                    : Text(
                        type,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.primaryDark,
                          fontSize: 12,
                        ),
                      ),
              ),
            ),
            if (replie)
              _MenuActions(element: e, actions: actions, bloc: bloc)
            else ...[
              if (lie)
                const SizedBox(
                  width: _tailleBouton,
                  height: _tailleBouton,
                  child: Center(
                    child: Tooltip(
                      message: aideTexteLie,
                      child: Icon(Icons.link,
                          size: 20, color: AppColors.primaryDark),
                    ),
                  ),
                ),
              for (final a in attributs)
                BoutonBasculeAttribut(
                  attribut: a,
                  actif: e.attributs.valeur(a),
                  bloc: bloc,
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
                style: _styleBouton,
                icon: const Icon(Icons.edit_outlined, size: 18),
                onPressed: () => actions.onModifier(e),
              ),
              IconButton(
                tooltip: 'Dupliquer',
                style: _styleBouton,
                icon: const Icon(Icons.copy_outlined, size: 18),
                onPressed: () => actions.onDupliquer(e),
              ),
            ],
          ],
        ),
      );
    });
  }

  // Dimensions de l'en-tête complet (px). Les boutons ont une taille fixe,
  // indépendante de la plateforme et de la densité, pour que le seuil de
  // repli en menu « ⋮ » soit exact.
  static const double _tailleBouton = 36;
  static const double _largeurPoignee = 32; // 6 + 20 + 6
  static const double _largeurIconeType = 22; // icône 16 + espace 6
  static const double _largeurTypeMin = 40; // place minimale du libellé
  static const double _largeurFilet = 13; // 1 + 2 × 6
  static const double _margeDroite = 4;
}

/// Style des boutons d'en-tête : taille fixe [_EnTete._tailleBouton], sans
/// marge de zone tactile ajoutée, densité neutre.
final ButtonStyle _styleBouton = IconButton.styleFrom(
  minimumSize: const Size.square(_EnTete._tailleBouton),
  maximumSize: const Size.square(_EnTete._tailleBouton),
  fixedSize: const Size.square(_EnTete._tailleBouton),
  padding: EdgeInsets.zero,
  visualDensity: VisualDensity.standard,
  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
);

/// Menu « ⋮ » de l'en-tête quand la place manque (colonne étroite) : Modifier,
/// Dupliquer, puis chaque attribut applicable en case à cocher. Pas de
/// Supprimer : il reste dans le formulaire de Modifier.
class _MenuActions extends StatelessWidget {
  const _MenuActions({
    required this.element,
    required this.actions,
    required this.bloc,
  });

  final ElementModele element;
  final ActionsElement actions;
  final bool bloc;

  static const _modifier = 'modifier';
  static const _dupliquer = 'dupliquer';

  @override
  Widget build(BuildContext context) {
    final e = element;
    final attributs = e.attributsApplicables;
    final lie = e is TexteModele && e.lieA != null;
    return PopupMenuButton<Object>(
      tooltip: 'Actions',
      style: _styleBouton,
      padding: EdgeInsets.zero,
      icon: const Icon(Icons.more_vert, size: 20),
      onSelected: (v) {
        switch (v) {
          case _modifier:
            actions.onModifier(e);
          case _dupliquer:
            actions.onDupliquer(e);
          case Attribut a:
            actions.onAttribut(e, a, !e.attributs.valeur(a));
        }
      },
      itemBuilder: (context) => [
        const PopupMenuItem<Object>(
          value: _modifier,
          child: ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.edit_outlined),
            title: Text('Modifier'),
          ),
        ),
        const PopupMenuItem<Object>(
          value: _dupliquer,
          child: ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.copy_outlined),
            title: Text('Dupliquer'),
          ),
        ),
        if (attributs.isNotEmpty || lie) const PopupMenuDivider(),
        if (lie)
          const PopupMenuItem<Object>(
            enabled: false,
            child: ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.link),
              title: Text('Lié à un champ'),
            ),
          ),
        for (final a in attributs)
          CheckedPopupMenuItem<Object>(
            value: a,
            checked: e.attributs.valeur(a),
            child: Text(a.libelle),
          ),
      ],
    );
  }
}

/// En-tête d'actions d'un élément **en case de tableau** (R2.40, R2.42e) :
/// poignée, libellé du type (tronqué en premier, masqué s'il ne reste presque
/// rien), Modifier, Dupliquer. Largeur fixe des boutons : poignée 32 +
/// 2 × 32 = 96 px, qui tient dans les 109 px utiles d'une colonne au plancher
/// de 120 px. Pas de bascules d'attributs ni de séparateur en case.
class _EnTeteCase extends StatelessWidget {
  const _EnTeteCase({
    required this.element,
    required this.actions,
    required this.icone,
    required this.type,
  });

  final ElementModele element;
  final ActionsElement actions;
  final IconData icone;
  final String type;

  static const _bouton = BoxConstraints(minWidth: 32, minHeight: 32);

  @override
  Widget build(BuildContext context) {
    final e = element;
    return Container(
      color: AppColors.secondaryLight.withValues(alpha: 0.35),
      child: Row(
        children: [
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
          Expanded(
            child: LayoutBuilder(
              builder: (context, c) => c.maxWidth < 28
                  ? const SizedBox.shrink()
                  : Text(
                      type,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryDark,
                        fontSize: 12,
                      ),
                    ),
            ),
          ),
          IconButton(
            tooltip: 'Modifier',
            constraints: _bouton,
            padding: EdgeInsets.zero,
            icon: const Icon(Icons.edit_outlined, size: 18),
            onPressed: () => actions.onModifier(e),
          ),
          IconButton(
            tooltip: 'Dupliquer',
            constraints: _bouton,
            padding: EdgeInsets.zero,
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
    ColonnesModele c => c.titre,
  };
  return l.trim().isEmpty ? type : l.trim();
}

/// Bouton bascule d'un attribut par défaut : icône outline (inactif) /
/// pleine sur pastille `secondary` (actif).
class BoutonBasculeAttribut extends StatelessWidget {
  const BoutonBasculeAttribut({
    super.key,
    required this.attribut,
    required this.actif,
    required this.bloc,
    required this.onChanged,
    this.infobulle,
  });

  final Attribut attribut;
  final bool actif;
  final bool bloc;
  final ValueChanged<bool> onChanged;

  /// Remplace l'infobulle par défaut (réalisation d'un bilan).
  final String? infobulle;

  /// Taille d'un bouton bascule (px), identique dans l'éditeur et à la
  /// réalisation.
  static const double taille = _EnTete._tailleBouton;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: infobulle ?? attribut.aide(bloc: bloc),
      isSelected: actif,
      iconSize: 18,
      icon: Icon(attribut.icone, color: Colors.grey.shade600),
      selectedIcon: Icon(attribut.iconeActive, color: AppColors.primaryDark),
      style: _styleBouton.copyWith(
          backgroundColor:
              WidgetStatePropertyAll(actif ? AppColors.secondary : null)),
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

/// Bloc titré : enveloppe mince de l'éditeur autour de [DispositionBloc]
/// (mise en page partagée avec la réalisation, design §10.7). Fournit les
/// enfants (cartes d'éléments) et la zone de dépôt du bloc vide.
class _ContenuBloc extends StatelessWidget {
  const _ContenuBloc({required this.bloc, required this.actions});

  final BlocModele bloc;
  final ActionsElement actions;

  @override
  Widget build(BuildContext context) {
    return DispositionBloc(
      titre: bloc.titre,
      suffixe: IndicateursAttributs.de(bloc),
      replie: actions.estReplie(bloc.uuid),
      onBasculerRepli: () => actions.onBasculerRepli(bloc.uuid),
      nbElements: bloc.elements.length,
      enfants: [
        for (var i = 0; i < bloc.elements.length; i++)
          ElementCard(
              key: ValueKey(bloc.elements[i].uuid),
              element: bloc.elements[i],
              conteneurUuid: bloc.uuid,
              index: i,
              actions: actions),
      ],
      // Bloc vide : zone de dépôt (R2.17).
      vide: ZoneDepot(
        destination: DansConteneur(bloc.uuid, index: 0),
        controleur: actions.glisser,
        builder: (context, survol) => _ZoneVide(
          texte: 'Bloc vide. Glissez-y des éléments.',
          survol: survol,
        ),
      ),
    );
  }
}
/// Bloc colonnes : enveloppe mince de l'éditeur autour de
/// [DispositionColonnes] (mise en page partagée, design §10.7). Chaque colonne
/// est une liste d'éléments + une zone de dépôt / sélection en fin.
class _ContenuColonnes extends StatelessWidget {
  const _ContenuColonnes({required this.colonnes, required this.actions});

  final ColonnesModele colonnes;
  final ActionsElement actions;

  @override
  Widget build(BuildContext context) {
    return DispositionColonnes(
      colonnes: colonnes,
      suffixe: IndicateursAttributs.de(colonnes),
      colonne: (context, i) {
        final elements = colonnes.colonnes[i];
        return Column(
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
        );
      },
    );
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

/// Aperçu d'un tableau : enveloppe mince de l'éditeur autour de
/// [DispositionTableau] (mise en page et largeurs partagées avec la
/// réalisation, design §10.7). Chaque case montre le rendu réel compact de son
/// contenu (R2.40) ou une zone de dépôt / sélection si elle est vide.
class _ApercuTableau extends StatelessWidget {
  const _ApercuTableau({required this.tableau, required this.actions});

  final TableauModele tableau;
  final ActionsElement actions;

  @override
  Widget build(BuildContext context) {
    return DispositionTableau(
      tableau: tableau,
      suffixe: IndicateursAttributs.de(tableau),
      cellule: _cellule,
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
