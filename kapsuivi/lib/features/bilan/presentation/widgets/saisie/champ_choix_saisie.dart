import 'package:flutter/material.dart';
import '../../../data/models/template_definition.dart';
import '../../../data/models/valeur_champ.dart';
import '../choix_compact.dart';
import '../densite_options.dart';
import '../liste_deroulante.dart';
import 'champ_texte_saisie.dart';
import 'controleur_bilan.dart';

/// Saisie d'un champ à choix : **choix unique**, **choix multiple** (normaux
/// ou compacts) et **liste déroulante**, avec leurs précisions (design §10.9).
/// Écriture `discret` pour les choix, `frappe` pour les précisions.
class ChoixSaisie extends StatelessWidget {
  const ChoixSaisie({
    super.key,
    required this.controleur,
    required this.champ,
    this.masquerLibelle = false,
    this.suffixeLibelle,
  });

  final ControleurBilan controleur;
  final ChampModele champ;

  /// Champ en case de tableau : pas de libellé (R2.37). Utile au compact, dont
  /// le libellé fait partie du bouton segmenté.
  final bool masquerLibelle;

  /// Fin du libellé d'un champ compact (attributs).
  final Widget? suffixeLibelle;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ValeurChamp?>(
      valueListenable: controleur.valeur(champ.uuid),
      builder: (context, valeur, _) => switch (champ.type) {
        TypeChamp.choixMultiple => champ.compact
            ? _compactMultiple(valeur)
            : _multiple(valeur),
        TypeChamp.choixUnique =>
          champ.compact ? _compactUnique(valeur) : _unique(valeur),
        _ => _Liste(controleur: controleur, champ: champ, valeur: valeur),
      },
    );
  }

  String get _uuid => champ.uuid;

  // ── Choix unique ──────────────────────────────────────────────────────────

  ValeurChoix? _choix(ValeurChamp? v) => v is ValeurChoix ? v : null;

  void _choisir(ValeurChamp? courante, int? option) {
    if (option == null) {
      controleur.ecrire(_uuid, null);
      return;
    }
    controleur.ecrire(
        _uuid, ValeurChoix(option: option, precision: _choix(courante)?.precision));
  }

  Widget _precisionUnique(ValeurChamp? v) {
    final choix = _choix(v);
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: ZoneTexteLiee(
        valeur: choix?.precision ?? '',
        actif: choix?.option != null,
        decoration: const InputDecoration(labelText: 'Précision', isDense: true),
        onChanged: (t) {
          final option = choix?.option;
          if (option == null) return;
          controleur.ecrire(_uuid, ValeurChoix(option: option, precision: t),
              urgence: UrgenceEcriture.frappe);
        },
      ),
    );
  }

  Widget _unique(ValeurChamp? v) {
    return RadioGroup<int>(
      groupValue: _choix(v)?.option,
      onChanged: (o) => _choisir(v, o),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < champ.options.length; i++)
            LigneRadio(
                libelle: champ.options[i].libelle,
                valeur: i,
                reclicDeselectionne: true),
          if (champ.precision) _precisionUnique(v),
        ],
      ),
    );
  }

  Widget _compactUnique(ValeurChamp? v) {
    final option = _choix(v)?.option;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ChoixCompact(
          libelle: masquerLibelle ? '' : champ.libelle,
          suffixeLibelle: masquerLibelle ? null : suffixeLibelle,
          options: [for (final o in champ.options) o.libelle],
          selection: {?option},
          multiple: false,
          onChanged: (s) => _choisir(v, s.isEmpty ? null : s.first),
        ),
        if (champ.precision) _precisionUnique(v),
      ],
    );
  }

  // ── Choix multiple ────────────────────────────────────────────────────────

  List<OptionCochee> _cochees(ValeurChamp? v) =>
      v is ValeurChoixMultiple ? v.options : const [];

  OptionCochee? _trouver(List<OptionCochee> l, int option) {
    for (final o in l) {
      if (o.option == option) return o;
    }
    return null;
  }

  void _basculerOption(ValeurChamp? v, int option, bool coche) {
    final l = _cochees(v).where((o) => o.option != option).toList();
    if (coche) l.add(OptionCochee(option, precision: _trouver(_cochees(v), option)?.precision));
    controleur.ecrire(_uuid, ValeurChoixMultiple(l));
  }

  void _preciserOption(ValeurChamp? v, int option, String precision) {
    final l = _cochees(v)
        .map((o) => o.option == option ? OptionCochee(option, precision: precision) : o)
        .toList();
    controleur.ecrire(_uuid, ValeurChoixMultiple(l),
        urgence: UrgenceEcriture.frappe);
  }

  Widget _multiple(ValeurChamp? v) {
    final cochees = _cochees(v);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < champ.options.length; i++)
          LigneCase(
            libelle: champ.options[i].libelle,
            coche: _trouver(cochees, i) != null,
            onChanged: (c) => _basculerOption(v, i, c),
            // Précision sur la ligne de chaque option cochée.
            fin: champ.precision && _trouver(cochees, i) != null
                ? _PrecisionLigne(
                    key: ValueKey('precision-$_uuid-$i'),
                    valeur: _trouver(cochees, i)?.precision ?? '',
                    onChanged: (t) => _preciserOption(v, i, t),
                  )
                : null,
          ),
      ],
    );
  }

  Widget _compactMultiple(ValeurChamp? v) {
    final cochees = _cochees(v);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ChoixCompact(
          libelle: masquerLibelle ? '' : champ.libelle,
          suffixeLibelle: masquerLibelle ? null : suffixeLibelle,
          options: [for (final o in champ.options) o.libelle],
          selection: {for (final o in cochees) o.option},
          multiple: true,
          onChanged: (s) {
            final l = [
              for (final i in s)
                OptionCochee(i, precision: _trouver(cochees, i)?.precision),
            ];
            controleur.ecrire(_uuid, ValeurChoixMultiple(l));
          },
        ),
        // La ligne est prise par le bouton segmenté : une précision par
        // option cochée, en dessous.
        if (champ.precision)
          for (final o in cochees)
            if (o.option < champ.options.length)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: ZoneTexteLiee(
                  key: ValueKey('precision-$_uuid-${o.option}'),
                  valeur: o.precision ?? '',
                  decoration: InputDecoration(
                    labelText: 'Précision : ${champ.options[o.option].libelle}',
                    isDense: true,
                  ),
                  onChanged: (t) => _preciserOption(v, o.option, t),
                ),
              ),
      ],
    );
  }
}

/// Champ de précision placé sur la ligne d'une option cochée.
class _PrecisionLigne extends StatelessWidget {
  const _PrecisionLigne({super.key, required this.valeur, required this.onChanged});

  final String valeur;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyMedium;
    return ZoneTexteLiee(
      valeur: valeur,
      style: style,
      onChanged: onChanged,
      decoration: InputDecoration(
        isDense: true,
        hintText: 'Précision',
        hintStyle: style?.copyWith(color: Colors.grey),
        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      ),
    );
  }
}

/// Liste déroulante : option choisie sur une ligne ; avec `texteEditable`, un
/// champ texte pré-rempli du libellé sous la liste (R3.8).
class _Liste extends StatelessWidget {
  const _Liste({
    required this.controleur,
    required this.champ,
    required this.valeur,
  });

  final ControleurBilan controleur;
  final ChampModele champ;
  final ValeurChamp? valeur;

  @override
  Widget build(BuildContext context) {
    final v = valeur;
    final choix = v is ValeurChoix ? v : null;
    final options = champ.options;
    // Option mémorisée mais disparue du champ : traitée comme non choisie.
    final brute = choix?.option;
    final int? option = brute != null && brute < options.length ? brute : null;
    final valide = option != null;
    final libelle = option == null ? '' : options[option].libelle;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: ListeDeroulante<int>(
                // Recréée quand la valeur change : le champ de formulaire
                // sous-jacent ne suit pas une valeur initiale modifiée.
                key: ValueKey('liste-${champ.uuid}-${option ?? -1}'),
                valeur: option,
                decoration: const InputDecoration(isDense: true),
                options: [
                  for (var i = 0; i < options.length; i++)
                    (valeur: i, libelle: options[i].libelle),
                ],
                onChanged: (o) => o == null
                    ? controleur.ecrire(champ.uuid, null)
                    : controleur.ecrire(champ.uuid, ValeurChoix(option: o)),
              ),
            ),
            if (valide)
              IconButton(
                tooltip: 'Effacer le choix',
                icon: const Icon(Icons.close, size: 18),
                onPressed: () => controleur.ecrire(champ.uuid, null),
              ),
          ],
        ),
        if (champ.texteEditable && valide)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: ZoneTexteLiee(
              key: ValueKey('texte-${champ.uuid}-$option'),
              valeur: choix?.texte ?? libelle,
              decoration: const InputDecoration(
                isDense: true,
                helperText: 'Texte modifiable',
              ),
              onChanged: (t) {
                // Texte identique au libellé (ou vide) : rien à mémoriser.
                final texte = t.isEmpty || t == libelle ? null : t;
                controleur.ecrire(champ.uuid,
                    ValeurChoix(option: option, texte: texte),
                    urgence: UrgenceEcriture.frappe);
              },
            ),
          ),
      ],
    );
  }
}
