import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../data/models/template_definition.dart';
import 'glisser_deposer.dart';

/// Groupe d'éléments de la palette (R2.15, regroupé après essai : blocs avec
/// la mise en forme, choix avec la saisie).
enum GroupePalette {
  miseEnForme('Mise en forme'),
  saisie('Saisie'),
  medias('Médias'),
  score('Score');

  const GroupePalette(this.libelle);
  final String libelle;
}

/// Élément insérable depuis la palette de l'éditeur de modèle (R2.15).
///
/// Les champs à choix ont **une seule entrée** (« Choix » → choix unique par
/// défaut, type modifiable dans le formulaire, R2.23).
enum ElementPalette {
  texte(GroupePalette.miseEnForme, 'Texte fixe', Icons.notes),
  bloc(GroupePalette.miseEnForme, 'Bloc titré', Icons.view_agenda_outlined),
  colonnes(GroupePalette.miseEnForme, 'Colonnes', Icons.view_column_outlined),
  tableau(GroupePalette.miseEnForme, 'Tableau', Icons.table_chart_outlined),
  texteCourt(GroupePalette.saisie, 'Texte court', Icons.short_text),
  texteLong(GroupePalette.saisie, 'Texte long', Icons.subject),
  mesure(GroupePalette.saisie, 'Mesure', Icons.straighten),
  echelle(GroupePalette.saisie, 'Échelle', Icons.linear_scale),
  choix(GroupePalette.saisie, 'Choix', Icons.checklist),
  photo(GroupePalette.medias, 'Photo', Icons.photo_camera_outlined),
  video(GroupePalette.medias, 'Vidéo', Icons.videocam_outlined),
  bodyChart(GroupePalette.medias, 'Body chart', Icons.accessibility_new),
  score(GroupePalette.score, 'Score', Icons.calculate_outlined);

  const ElementPalette(this.groupe, this.libelle, this.icone);

  final GroupePalette groupe;
  final String libelle;
  final IconData icone;

  /// Nouvel élément avec sa configuration par défaut (R2.19).
  ElementModele creer() => switch (this) {
        texte => TexteModele.nouveau(),
        bloc => BlocModele.nouveau(),
        colonnes => ColonnesModele.nouveau(),
        tableau => TableauModele.nouveau(),
        texteCourt => ChampModele.nouveau(TypeChamp.texteCourt),
        texteLong => ChampModele.nouveau(TypeChamp.texteLong),
        mesure => ChampModele.nouveau(TypeChamp.mesure),
        echelle => ChampModele.nouveau(TypeChamp.echelle),
        choix => ChampModele.nouveau(TypeChamp.choixUnique),
        photo => ChampModele.nouveau(TypeChamp.photo),
        video => ChampModele.nouveau(TypeChamp.video),
        bodyChart => ChampModele.nouveau(TypeChamp.bodyChart),
        score => ChampModele.nouveau(TypeChamp.score),
      };
}

/// Palette latérale d'insertion (R2.15–R2.16, R2.20) : éléments groupés ;
/// un **clic** insère l'élément en dernier dans la section active.
///
/// Affichée en panneau permanent à droite sur grand écran, ou dans un tiroir
/// (`endDrawer`) sur écran étroit — la mise en page est à la charge de
/// l'écran.
///
/// Un élément peut aussi être **glissé** vers sa position de dépôt (R2.17).
/// Dans le tiroir, le glisser démarre par appui long et referme le tiroir
/// ([onDebutGlisser]) pour dégager le formulaire.
class PaletteModele extends StatelessWidget {
  const PaletteModele({
    super.key,
    required this.onInserer,
    required this.glisser,
    this.enTiroir = false,
    this.onDebutGlisser,
  });

  final ValueChanged<ElementPalette> onInserer;
  final ControleurGlisser glisser;
  final bool enTiroir;
  final VoidCallback? onDebutGlisser;

  /// Largeur du panneau.
  static const double largeur = 260;

  /// Hauteurs estimées (contenu statique) pour savoir si la palette défilera :
  /// titre « Insérer », en-tête de groupe, entrée (ListTile dense) + paddings.
  static const double _hTitre = 48;
  static const double _hEnTete = 36;
  static const double _hEntree = 48;
  static const double _hPaddingV = 16;

  double get _hauteurContenu {
    final nbGroupes = GroupePalette.values.length;
    final nbEntrees = ElementPalette.values.length;
    return _hPaddingV +
        _hTitre +
        nbGroupes * _hEnTete +
        nbEntrees * _hEntree;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final titre = Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Text('Insérer',
          style: theme.textTheme.titleMedium?.copyWith(
              color: AppColors.primary, fontWeight: FontWeight.w600)),
    );

    // Dans le **tiroir** (portrait) : comportement inchangé — appui long sur
    // la ligne + fermeture du tiroir au début du drag.
    if (enTiroir) {
      return ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [titre, ..._groupes(theme, avecScroll: true)],
      );
    }

    // Panneau **permanent** (paysage) : si tout le contenu tient sans
    // défilement, le glisser est **direct** (pas de scroll à préserver) ;
    // sinon, la liste défile → glisser par **appui long** sur la ligne, ou
    // **direct depuis l'icône** (poignée dédiée).
    return LayoutBuilder(builder: (context, constraints) {
      final defile = _hauteurContenu > constraints.maxHeight;
      final enfants = [titre, ..._groupes(theme, avecScroll: defile)];
      return defile
          ? ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: enfants,
            )
          : Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: enfants,
              ),
            );
    });
  }

  /// Construit les groupes et leurs entrées.
  ///
  /// [avecScroll] : la palette défile, donc le glisser de la **ligne** se fait
  /// par appui long (sinon il confisque le défilement) et une **poignée** sur
  /// l'icône permet un glisser direct. Sans scroll, la ligne entière glisse
  /// directement.
  List<Widget> _groupes(ThemeData theme, {required bool avecScroll}) {
    return [
      for (final g in GroupePalette.values) ...[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Text(g.libelle.toUpperCase(),
              style: theme.textTheme.labelSmall?.copyWith(
                  color: Colors.grey.shade600,
                  letterSpacing: 0.8,
                  fontWeight: FontWeight.w600)),
        ),
        for (final e in ElementPalette.values)
          if (e.groupe == g)
            SourceGlisser(
              donnee: () => NouvelElement(e.creer()),
              icone: e.icone,
              libelle: e.libelle,
              controleur: glisser,
              // Tiroir : appui long. Permanent : direct si pas de scroll,
              // sinon appui long sur la ligne (+ poignée icône directe).
              appuiLong: enTiroir ? true : avecScroll,
              onDebut: onDebutGlisser,
              child: _Entree(
                element: e,
                onTap: () => onInserer(e),
                // Poignée de glisser **direct** sur l'icône, uniquement quand
                // la liste défile (permanent) : évite d'imposer l'appui long.
                // L'icône **reste celle de l'élément** (pas de changement
                // visuel) ; seuls le curseur « grab » et l'infobulle l'indiquent.
                poigneeDirecte: !enTiroir && avecScroll
                    ? SourceGlisser(
                        donnee: () => NouvelElement(e.creer()),
                        icone: e.icone,
                        libelle: e.libelle,
                        controleur: glisser,
                        appuiLong: false,
                        child: _IconePoignee(icone: e.icone),
                      )
                    : null,
              ),
            ),
      ],
    ];
  }
}

class _Entree extends StatelessWidget {
  const _Entree({
    required this.element,
    required this.onTap,
    this.poigneeDirecte,
  });

  final ElementPalette element;
  final VoidCallback onTap;

  /// Poignée de glisser **direct** (remplace l'icône `leading`) quand la liste
  /// défile : permet de glisser sans appui long. Null sinon.
  final Widget? poigneeDirecte;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      leading: poigneeDirecte ?? Icon(element.icone, color: AppColors.primaryDark),
      title: Text(element.libelle),
      onTap: onTap,
    );
  }
}

/// Poignée de glisser direct (dans la palette qui défile) : conserve **l'icône
/// de l'élément** (aucun changement visuel) ; seuls le curseur « grab » et
/// l'infobulle signalent qu'elle est saisissable.
class _IconePoignee extends StatelessWidget {
  const _IconePoignee({required this.icone});

  final IconData icone;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.grab,
      child: Tooltip(
        message: 'Glisser pour insérer',
        child: Icon(icone, color: AppColors.primaryDark),
      ),
    );
  }
}
