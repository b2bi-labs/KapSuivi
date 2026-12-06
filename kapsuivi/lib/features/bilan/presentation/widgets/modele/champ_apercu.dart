import 'package:flutter/material.dart';
import '../../../data/models/template_definition.dart';
import '../choix_compact.dart';
import '../densite_options.dart';
import '../liste_deroulante.dart';
import 'body_chart_apercu.dart';
import 'champ_echelle.dart';
import 'score_apercu.dart';

/// Rendu d'un **champ** de modèle tel qu'il apparaîtra à la saisie (aperçu
/// WYSIWYG de l'éditeur, en lecture seule). La saisie de la réalisation (#7)
/// a ses propres widgets, dans `widgets/saisie/`.
///
/// Le **libellé** est toujours affiché **au-dessus** de la zone de saisie
/// (jamais en placeholder), pour tous les types — sauf en compact, où il est
/// sur la même ligne que le bouton segmenté.
class ChampApercu extends StatelessWidget {
  const ChampApercu({
    super.key,
    required this.champ,
    this.suffixeLibelle,
    this.masquerLibelle = false,
  });

  final ChampModele champ;

  /// Widget facultatif à la fin du libellé (indicateurs d'attributs activés).
  final Widget? suffixeLibelle;

  /// Masque le libellé (champ en case de tableau, R2.37).
  final bool masquerLibelle;

  @override
  Widget build(BuildContext context) {
    final c = champ;
    if (c.compact) {
      // En case : pas de libellé (R2.37), le bouton segmenté occupe la ligne.
      return IgnorePointer(child: _compact(c, suffixeLibelle, masquerLibelle));
    }

    final Widget saisie = switch (c.type) {
      TypeChamp.texteCourt => _champTexte(),
      // Texte long : taille réglée dans le modèle (par défaut 2 lignes,
      // extensible jusqu'à 4 avant défilement).
      TypeChamp.texteLong => _champTexte(
          minLignes: c.dimensionTexteLong.min,
          maxLignes: c.dimensionTexteLong.max),
      TypeChamp.mesure => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _mesure(c),
            if (c.precision) _precision(),
          ],
        ),
      TypeChamp.choixMultiple => _choixMultiple(c),
      TypeChamp.choixUnique => _choixUnique(c),
      TypeChamp.listeDeroulante => _liste(c),
      TypeChamp.photo =>
        _zoneMedia(Icons.add_a_photo_outlined, 'Ajouter des photos'),
      TypeChamp.video => _zoneMedia(Icons.videocam_outlined,
          'Ajouter une vidéo courte (non exportée en PDF)'),
      TypeChamp.echelle => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ChampEchelle(
              min: c.echelleMin,
              max: c.echelleMax,
              pas: c.echellePas,
              plages: c.echellePlages,
              unite: c.unite,
            ),
            if (c.precision) _precision(),
          ],
        ),
      TypeChamp.bodyChart => BodyChartApercu(champ: c),
      TypeChamp.score => ScoreApercu(champ: c),
    };
    // Score et body chart gèrent eux-mêmes leur unique zone interactive
    // (bouton Réaliser / Annoter, R3.32) ; les autres aperçus sont inertes.
    final interactif = c.type == TypeChamp.score || c.type == TypeChamp.bodyChart;
    final colonne = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!masquerLibelle)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              children: [
                Flexible(
                  child: Text(c.libelle,
                      style: Theme.of(context).textTheme.titleSmall),
                ),
                if (suffixeLibelle != null) ...[
                  const SizedBox(width: 6),
                  suffixeLibelle!,
                ],
              ],
            ),
          ),
        interactif ? saisie : IgnorePointer(child: saisie),
      ],
    );
    return colonne;
  }

  /// [maxLignes] null : sans limite (auto-grandissement).
  static Widget _champTexte({int minLignes = 1, int? maxLignes = 1}) {
    final multiligne = maxLignes == null || maxLignes > 1 || minLignes > 1;
    return TextField(
      readOnly: true,
      minLines: minLignes,
      maxLines: maxLignes,
      // Multiligne : Entrée insère un saut de ligne (règle design.md).
      keyboardType: multiligne ? TextInputType.multiline : null,
      textInputAction: multiligne ? TextInputAction.newline : null,
      decoration: const InputDecoration(isDense: true),
    );
  }

  static Widget _mesure(ChampModele c) {
    final unite = c.unite;
    return TextField(
      readOnly: true,
      decoration: InputDecoration(
        isDense: true,
        // suffixIcon (et non suffixText) : l'unité reste toujours visible.
        suffixIcon: unite == null
            ? null
            : Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(unite, style: TextStyle(color: Colors.grey.shade700)),
              ),
        suffixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
      ),
    );
  }

  static Widget _precision({String? aide}) => Padding(
        padding: const EdgeInsets.only(top: 4),
        child: TextField(
          readOnly: true,
          decoration: InputDecoration(
            labelText: 'Précision',
            helperText: aide,
            isDense: true,
          ),
        ),
      );

  static Widget _compact(
          ChampModele c, Widget? suffixeLibelle, bool masquerLibelle) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ChoixCompact(
            libelle: masquerLibelle ? '' : c.libelle,
            suffixeLibelle: masquerLibelle ? null : suffixeLibelle,
            options: [for (final o in c.options) o.libelle],
            selection: const {},
            multiple: c.type == TypeChamp.choixMultiple,
          ),
          if (c.precision) _precisionDuType(c),
        ],
      );

  /// Sous les options : un texte de précision (choix unique), ou — en compact
  /// multiple, où la ligne est prise par le bouton segmenté — un champ
  /// rappelant qu'une précision est saisie par option cochée.
  static Widget _precisionDuType(ChampModele c) =>
      c.type == TypeChamp.choixMultiple
          ? _precision(aide: 'Une précision par option cochée')
          : _precision();

  /// Choix multiple : avec précision, chaque option porte son champ de
  /// précision **sur la même ligne** (saisi pour chaque option cochée à la
  /// réalisation). Mise en page commune : [LigneCase] (densite_options.dart).
  static Widget _choixMultiple(ChampModele c) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final o in c.options)
            LigneCase(
              libelle: o.libelle,
              coche: false,
              onChanged: (_) {},
              fin: c.precision ? const _ChampPrecisionLigne() : null,
            ),
        ],
      );

  static Widget _choixUnique(ChampModele c) => RadioGroup<int>(
        groupValue: null,
        onChanged: (_) {},
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < c.options.length; i++)
              LigneRadio(libelle: c.options[i].libelle, valeur: i),
            if (c.precision) _precisionDuType(c),
          ],
        ),
      );
  /// Liste déroulante : choix courant sur une ligne (ellipse), options
  /// affichées en entier (plusieurs lignes) une fois déroulée.
  static Widget _liste(ChampModele c) => ListeDeroulante<int>(
        decoration: InputDecoration(
          isDense: true,
          helperText: c.texteEditable ? 'Texte modifiable après choix' : null,
        ),
        options: [
          for (var i = 0; i < c.options.length; i++)
            (valeur: i, libelle: c.options[i].libelle),
        ],
        onChanged: (_) {},
      );

  static Widget _zoneMedia(IconData icone, String aide) {
    return Container(
      height: 72,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade400),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icone, color: Colors.grey.shade600),
          const SizedBox(width: 8),
          Flexible(
            child: Text(aide, style: TextStyle(color: Colors.grey.shade600)),
          ),
        ],
      ),
    );
  }
}

/// Champ de précision placé sur la ligne d'une option (choix multiple).
class _ChampPrecisionLigne extends StatelessWidget {
  const _ChampPrecisionLigne();

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyMedium;
    return TextField(
      readOnly: true,
      style: style,
      decoration: InputDecoration(
        isDense: true,
        hintText: 'Précision',
        hintStyle: style?.copyWith(color: Colors.grey),
        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      ),
    );
  }
}
/// Rendu d'un **texte** statique (paragraphe, R2.21) : gras / italique.
class TexteApercu extends StatelessWidget {
  const TexteApercu({super.key, required this.texte, this.prefixe});

  final TexteModele texte;

  /// Widget facultatif placé **avant** le texte (indicateurs d'attributs).
  final Widget? prefixe;

  @override
  Widget build(BuildContext context) {
    final contenu = Text(
      texte.contenu,
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: texte.gras ? FontWeight.w700 : null,
            fontStyle: texte.italique ? FontStyle.italic : null,
          ),
    );
    if (prefixe == null) return contenu;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(padding: const EdgeInsets.only(top: 2), child: prefixe!),
        const SizedBox(width: 4),
        Expanded(child: contenu),
      ],
    );
  }
}
