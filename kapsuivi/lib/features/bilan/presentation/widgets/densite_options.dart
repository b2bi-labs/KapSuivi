import 'package:flutter/material.dart';

/// Mise en page **unique** des options à cocher (cases et boutons radio) des
/// champs de bilan et de score, avec ou sans champ de précision.
///
/// Toutes les variantes passent par [LigneOption] : même hauteur de ligne,
/// même retrait du libellé, même police. Rien n'est laissé au `ListTile`
/// (hauteur et police dépendent de son mode dense et de l'échelle du texte).

/// Hauteur minimale d'une ligne d'option (compromis densité / confort tactile).
const double hauteurLigneOption = 34;

/// Largeur de l'emplacement du contrôle (case ou radio, centré dedans).
const double largeurControleOption = 32;

/// Espace entre l'emplacement du contrôle et le libellé : le libellé démarre
/// donc à `largeurControleOption + ecartControleOption` du bord gauche.
const double ecartControleOption = 4;

/// Réduction de la zone de toucher du contrôle lui-même.
const VisualDensity densiteOptions =
    VisualDensity(horizontal: -2, vertical: -3.5);

const MaterialTapTargetSize cibleOptions = MaterialTapTargetSize.shrinkWrap;

/// Libellé d'une option, à **taille uniforme** (`bodyMedium`, 14 px).
class LibelleOption extends StatelessWidget {
  const LibelleOption(this.texte, {super.key});

  final String texte;

  @override
  Widget build(BuildContext context) =>
      Text(texte, style: Theme.of(context).textTheme.bodyMedium);
}

/// Ligne d'option : [controle] dans un emplacement de largeur fixe, puis le
/// libellé. Un clic sur toute la ligne déclenche [onTap].
///
/// - [fin] : champ placé **sur la même ligne** après le libellé (précision).
/// - [valeur] : texte discret tout à droite (valeur d'une option de score).
class LigneOption extends StatelessWidget {
  const LigneOption({
    super.key,
    required this.controle,
    required this.libelle,
    this.onTap,
    this.fin,
    this.valeur,
  });

  final Widget controle;
  final String libelle;
  final VoidCallback? onTap;
  final Widget? fin;
  final Widget? valeur;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: hauteurLigneOption),
        child: Row(
          children: [
            SizedBox(
              width: largeurControleOption,
              child: Center(child: controle),
            ),
            const SizedBox(width: ecartControleOption),
            if (fin == null)
              Expanded(child: LibelleOption(libelle))
            else ...[
              Flexible(flex: 2, child: LibelleOption(libelle)),
              const SizedBox(width: 12),
              Expanded(flex: 3, child: fin!),
            ],
            if (valeur != null) ...[
              const SizedBox(width: 8),
              valeur!,
            ],
          ],
        ),
      ),
    );
  }
}

/// Option à **case à cocher**.
class LigneCase extends StatelessWidget {
  const LigneCase({
    super.key,
    required this.libelle,
    required this.coche,
    this.onChanged,
    this.fin,
    this.valeur,
  });

  final String libelle;
  final bool coche;
  final ValueChanged<bool>? onChanged;
  final Widget? fin;
  final Widget? valeur;

  @override
  Widget build(BuildContext context) {
    return LigneOption(
      libelle: libelle,
      fin: fin,
      valeur: valeur,
      onTap: onChanged == null ? null : () => onChanged!(!coche),
      controle: Checkbox(
        value: coche,
        onChanged: onChanged == null ? null : (v) => onChanged!(v ?? false),
        visualDensity: densiteOptions,
        materialTapTargetSize: cibleOptions,
      ),
    );
  }
}

/// Option à **bouton radio**, à placer sous un `RadioGroup<int>` (qui porte la
/// valeur choisie et le callback). [reclicDeselectionne] : re-cliquer l'option
/// choisie la désélectionne.
class LigneRadio extends StatelessWidget {
  const LigneRadio({
    super.key,
    required this.libelle,
    required this.valeur,
    this.reclicDeselectionne = false,
    this.valeurDiscrete,
  });

  final String libelle;
  final int valeur;
  final bool reclicDeselectionne;

  /// Texte discret à droite (valeur d'une option de score).
  final Widget? valeurDiscrete;

  @override
  Widget build(BuildContext context) {
    final groupe = RadioGroup.maybeOf<int>(context);
    return LigneOption(
      libelle: libelle,
      valeur: valeurDiscrete,
      onTap: groupe == null
          ? null
          : () => groupe.onChanged(
              reclicDeselectionne && groupe.groupValue == valeur
                  ? null
                  : valeur),
      controle: Radio<int>(
        value: valeur,
        toggleable: reclicDeselectionne,
        visualDensity: densiteOptions,
        materialTapTargetSize: cibleOptions,
      ),
    );
  }
}
