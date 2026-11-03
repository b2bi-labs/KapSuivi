import 'package:flutter/material.dart';
import '../../../data/models/template_definition.dart';
import '../choix_compact.dart';
import 'element_form_commun.dart';

/// Rendu d'un **champ** de modèle tel qu'il apparaîtra à la saisie (aperçu
/// WYSIWYG de l'éditeur, en lecture seule). Base du widget de saisie de la
/// réalisation (#7).
///
/// Le **libellé** est toujours affiché **au-dessus** de la zone de saisie
/// (jamais en placeholder), pour tous les types — sauf en compact, où il est
/// sur la même ligne que le bouton segmenté.
class ChampApercu extends StatelessWidget {
  const ChampApercu({
    super.key,
    required this.champ,
    this.attributsActifs = const [],
  });

  final ChampModele champ;

  /// Rappel discret des attributs actifs, affiché sur la ligne du libellé
  /// (en plus des bascules de l'en-tête). Vide = rien affiché.
  final List<Attribut> attributsActifs;

  @override
  Widget build(BuildContext context) {
    final c = champ;
    if (c.compact) {
      return IgnorePointer(child: _compact(c, attributsActifs));
    }

    final Widget saisie = switch (c.type) {
      TypeChamp.texteCourt => _champTexte(lignes: 1),
      TypeChamp.texteLong => _champTexte(lignes: 3),
      TypeChamp.mesure => _mesure(c),
      TypeChamp.choixMultiple => _choixMultiple(c),
      TypeChamp.choixUnique => _choixUnique(c),
      TypeChamp.listeDeroulante => _liste(c),
      TypeChamp.photo =>
        _zoneMedia(Icons.add_a_photo_outlined, 'Ajouter des photos'),
      TypeChamp.video => _zoneMedia(Icons.videocam_outlined,
          'Ajouter une vidéo courte (non exportée en PDF)'),
      TypeChamp.echelle => _zoneMedia(Icons.linear_scale, c.type.libelle),
      TypeChamp.bodyChart =>
        _zoneMedia(Icons.accessibility_new, c.type.libelle),
      TypeChamp.score => _zoneMedia(Icons.calculate_outlined, c.type.libelle),
    };
    // Aperçu fidèle mais sans interaction.
    return IgnorePointer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: _LigneLibelle(
              libelle: c.libelle,
              attributsActifs: attributsActifs,
            ),
          ),
          saisie,
        ],
      ),
    );
  }

  static Widget _champTexte({required int lignes}) => TextField(
        readOnly: true,
        minLines: lignes,
        maxLines: lignes,
        decoration: const InputDecoration(isDense: true),
      );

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

  static Widget _compact(ChampModele c, List<Attribut> attributsActifs) {
    final compact = ChoixCompact(
      libelle: c.libelle,
      options: [for (final o in c.options) o.libelle],
      selection: const {},
      multiple: c.type == TypeChamp.choixMultiple,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // En compact, le libellé est pris par le bouton segmenté : les
        // attributs actifs sont rappelés à droite, sur la même ligne.
        if (attributsActifs.isNotEmpty)
          Row(
            children: [
              Expanded(child: compact),
              AttributsActifsLigne(attributs: attributsActifs),
            ],
          )
        else
          compact,
        if (c.precision) _precisionDuType(c),
      ],
    );
  }

  /// Sous les options : un texte de précision (choix unique), ou — en compact
  /// multiple, où la ligne est prise par le bouton segmenté — un champ
  /// rappelant qu'une précision est saisie par option cochée.
  static Widget _precisionDuType(ChampModele c) =>
      c.type == TypeChamp.choixMultiple
          ? _precision(aide: 'Une précision par option cochée')
          : _precision();

  /// Choix multiple : avec précision, chaque option porte son champ de
  /// précision **sur la même ligne**, à la taille du texte de l'option (saisi
  /// pour chaque option cochée à la réalisation).
  static Widget _choixMultiple(ChampModele c) {
    if (!c.precision) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final o in c.options)
            CheckboxListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: false,
              title: Text(o.libelle),
              onChanged: (_) {},
            ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final o in c.options)
          Builder(builder: (context) {
            final style = Theme.of(context).textTheme.bodyMedium;
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  Checkbox(value: false, onChanged: (_) {}),
                  Flexible(flex: 2, child: Text(o.libelle, style: style)),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 3,
                    child: TextField(
                      readOnly: true,
                      style: style,
                      decoration: InputDecoration(
                        isDense: true,
                        hintText: 'Précision',
                        hintStyle: style?.copyWith(color: Colors.grey),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 6),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }

  static Widget _choixUnique(ChampModele c) => RadioGroup<int>(
        groupValue: null,
        onChanged: (_) {},
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < c.options.length; i++)
              RadioListTile<int>(
                dense: true,
                contentPadding: EdgeInsets.zero,
                value: i,
                title: Text(c.options[i].libelle),
              ),
            if (c.precision) _precisionDuType(c),
          ],
        ),
      );

  static Widget _liste(ChampModele c) => DropdownButtonFormField<int>(
        decoration: InputDecoration(
          isDense: true,
          helperText: c.texteEditable ? 'Texte modifiable après choix' : null,
        ),
        items: [
          for (var i = 0; i < c.options.length; i++)
            DropdownMenuItem(value: i, child: Text(c.options[i].libelle)),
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

/// Ligne du libellé d'un champ : libellé à gauche, rappel discret des
/// attributs actifs à droite (en plus des bascules de l'en-tête).
class _LigneLibelle extends StatelessWidget {
  const _LigneLibelle({required this.libelle, required this.attributsActifs});

  final String libelle;
  final List<Attribut> attributsActifs;

  @override
  Widget build(BuildContext context) {
    final texte = Text(libelle, style: Theme.of(context).textTheme.titleSmall);
    if (attributsActifs.isEmpty) return texte;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: texte),
        AttributsActifsLigne(attributs: attributsActifs),
      ],
    );
  }
}

/// Rendu d'un **texte** statique (paragraphe, R2.21) : gras / italique.
/// Les attributs actifs (désactivé, invisible PDF) sont rappelés discrètement
/// à droite de la première ligne.
class TexteApercu extends StatelessWidget {
  const TexteApercu({
    super.key,
    required this.texte,
    this.attributsActifs = const [],
  });

  final TexteModele texte;
  final List<Attribut> attributsActifs;

  @override
  Widget build(BuildContext context) {
    final contenu = Text(
      texte.contenu,
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: texte.gras ? FontWeight.w700 : null,
            fontStyle: texte.italique ? FontStyle.italic : null,
          ),
    );
    if (attributsActifs.isEmpty) return contenu;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: contenu),
        AttributsActifsLigne(attributs: attributsActifs),
      ],
    );
  }
}
