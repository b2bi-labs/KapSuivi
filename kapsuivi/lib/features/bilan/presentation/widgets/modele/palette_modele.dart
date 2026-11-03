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
  tableau(GroupePalette.miseEnForme, 'Tableau', Icons.table_chart_outlined,
      disponible: false),
  texteCourt(GroupePalette.saisie, 'Texte court', Icons.short_text),
  texteLong(GroupePalette.saisie, 'Texte long', Icons.subject),
  mesure(GroupePalette.saisie, 'Mesure', Icons.straighten),
  echelle(GroupePalette.saisie, 'Échelle', Icons.linear_scale,
      disponible: false),
  choix(GroupePalette.saisie, 'Choix', Icons.checklist),
  photo(GroupePalette.medias, 'Photo', Icons.photo_camera_outlined),
  video(GroupePalette.medias, 'Vidéo', Icons.videocam_outlined),
  bodyChart(GroupePalette.medias, 'Body chart', Icons.accessibility_new,
      disponible: false),
  score(GroupePalette.score, 'Score', Icons.calculate_outlined,
      disponible: false);

  const ElementPalette(this.groupe, this.libelle, this.icone,
      {this.disponible = true});

  final GroupePalette groupe;
  final String libelle;
  final IconData icone;

  /// Faux pour les éléments dont la configuration arrive à l'étape 6.6
  /// (tableau, échelle, body chart, score) : affichés mais grisés.
  final bool disponible;

  /// Nouvel élément avec sa configuration par défaut (R2.19).
  ElementModele creer() => switch (this) {
        texte => TexteModele.nouveau(),
        bloc => BlocModele.nouveau(),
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 8),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Text('Insérer',
              style: theme.textTheme.titleMedium?.copyWith(
                  color: AppColors.primary, fontWeight: FontWeight.w600)),
        ),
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
              e.disponible
                  ? SourceGlisser(
                      donnee: () => NouvelElement(e.creer()),
                      icone: e.icone,
                      libelle: e.libelle,
                      controleur: glisser,
                      appuiLong: enTiroir ? true : null,
                      onDebut: onDebutGlisser,
                      child: _Entree(element: e, onTap: () => onInserer(e)),
                    )
                  : _Entree(element: e, onTap: () => onInserer(e)),
        ],
      ],
    );
  }
}

class _Entree extends StatelessWidget {
  const _Entree({required this.element, required this.onTap});

  final ElementPalette element;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tile = ListTile(
      dense: true,
      enabled: element.disponible,
      leading: Icon(element.icone,
          color: element.disponible ? AppColors.primaryDark : null),
      title: Text(element.libelle),
      onTap: element.disponible ? onTap : null,
    );
    return element.disponible
        ? tile
        : Tooltip(message: 'Disponible prochainement', child: tile);
  }
}
