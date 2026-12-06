import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../../core/orthographe/champ_orthographe.dart';
import '../../../data/models/template_definition.dart';
import '../../../data/models/valeur_champ.dart';
import 'controleur_bilan.dart';
import 'insertion_texte.dart';
import 'volet_saisie_rapide.dart';

/// Zone de texte **liée** à une valeur externe, sans jamais écraser la frappe.
///
/// Le [TextEditingController] est créé une fois. Une valeur externe différente
/// du texte n'est recopiée que si la zone n'a pas le focus (changement venu
/// d'ailleurs, retour d'un enregistrement…) ; à la perte du focus, le texte
/// est ramené sur [valeur] (design §10.9).
class ZoneTexteLiee extends StatefulWidget {
  const ZoneTexteLiee({
    super.key,
    required this.valeur,
    required this.onChanged,
    this.minLignes = 1,
    this.maxLignes = 1,
    this.decoration = const InputDecoration(isDense: true),
    this.style,
    this.actif = true,
    this.aideSaisie = const [],
  });

  /// Texte à afficher quand la zone n'est pas en cours de frappe.
  final String valeur;
  final ValueChanged<String> onChanged;
  final int minLignes;

  /// Null : le champ s'étend sans limite (auto-grandissement).
  final int? maxLignes;
  final InputDecoration decoration;
  final TextStyle? style;
  final bool actif;

  /// Textes de l'**aide à la saisie rapide** : un volet de boutons apparaît
  /// sous la zone tant qu'elle a le focus (vide : pas de volet).
  final List<String> aideSaisie;

  @override
  State<ZoneTexteLiee> createState() => _ZoneTexteLieeState();
}

class _ZoneTexteLieeState extends State<ZoneTexteLiee> {
  late final ControleurOrthographe _texte =
      ControleurOrthographe(text: widget.valeur);
  final FocusNode _focus = FocusNode();

  /// Ajoute l'espace manquante si la frappe reprend juste après un bouton.
  final EspaceApresInsertion _espace = EspaceApresInsertion();

  /// Le champ (ou un de ses descendants) a le focus : le volet est affiché.
  bool _focusDans = false;

  @override
  void initState() {
    super.initState();
    _focus.addListener(_surFocus);
  }

  /// Insère [ajout] au curseur, place le curseur à la fin du texte inséré et
  /// rend le focus au champ. Une modification faite par le contrôleur ne
  /// passe pas par `onChanged` : on le déclenche ici.
  void _inserer(String ajout) {
    final r = insererTexte(_texte.value, ajout);
    _texte.value = TextEditingValue(
      text: r.texte,
      selection: TextSelection.collapsed(offset: r.curseur),
    );
    _espace.armer(r.curseur);
    _focus.requestFocus();
    widget.onChanged(r.texte);
  }

  @override
  void didUpdateWidget(ZoneTexteLiee old) {
    super.didUpdateWidget(old);
    if (!_focus.hasFocus) _synchroniser();
  }

  void _surFocus() {
    if (!_focus.hasFocus) _synchroniser();
  }

  void _synchroniser() {
    if (_texte.text != widget.valeur) _texte.text = widget.valeur;
  }

  @override
  void dispose() {
    _focus.removeListener(_surFocus);
    _focus.dispose();
    _texte.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final max = widget.maxLignes;
    final multiligne = max == null || max > 1 || widget.minLignes > 1;
    final aide = widget.aideSaisie.isNotEmpty;
    final champ = ChampOrthographe(
      child: TextField(
        controller: _texte,
        focusNode: _focus,
        enabled: widget.actif,
        style: widget.style,
        minLines: widget.minLignes,
        maxLines: widget.maxLignes,
        // Multiligne : Entrée insère un saut de ligne (règle design.md).
        keyboardType: multiligne ? TextInputType.multiline : null,
        textInputAction: multiligne ? TextInputAction.newline : null,
        decoration: widget.decoration,
        contextMenuBuilder: menuContextuelOrthographe,
        inputFormatters: aide ? [_espace] : null,
        onChanged: widget.onChanged,
      ),
    );
    if (!aide) return champ;

    // Volet de saisie rapide sous le champ, tant que celui-ci a le focus. Il
    // n'est pas au-dessus (le champ descendrait sous le doigt à l'ouverture)
    // ni fixé en bas de l'écran (masqué par le clavier sur tablette).
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onFocusChange: (f) {
        if (f != _focusDans) setState(() => _focusDans = f);
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          champ,
          AnimatedSize(
            duration: const Duration(milliseconds: 150),
            alignment: Alignment.topCenter,
            child: _focusDans
                ? VoletSaisieRapide(
                    textes: widget.aideSaisie, onInserer: _inserer)
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }
}

/// Saisie d'un champ **texte court** ou **texte long**. Le texte long suit la
/// taille du modèle ([ChampModele.dimensionTexteLong]) : taille fixe avec
/// défilement, ou auto-grandissement sans défilement. Écriture à la frappe
/// (délai `frappe`).
class TexteSaisie extends StatelessWidget {
  const TexteSaisie({
    super.key,
    required this.controleur,
    required this.champ,
  });

  final ControleurBilan controleur;
  final ChampModele champ;

  @override
  Widget build(BuildContext context) {
    final long = champ.type == TypeChamp.texteLong;
    final taille = champ.dimensionTexteLong;
    return ValueListenableBuilder<ValeurChamp?>(
      valueListenable: controleur.valeur(champ.uuid),
      builder: (context, valeur, _) => ZoneTexteLiee(
        valeur: valeur is ValeurTexte ? valeur.texte : '',
        minLignes: long ? taille.min : 1,
        maxLignes: long ? taille.max : 1,
        aideSaisie: champ.textesAideSaisie,
        onChanged: (t) => controleur.ecrire(champ.uuid, ValeurTexte(t),
            urgence: UrgenceEcriture.frappe),
      ),
    );
  }
}

/// Affichage d'un nombre sans `.0` final.
String formaterNombre(double v) =>
    v == v.truncateToDouble() ? v.toInt().toString() : v.toString();

/// Convertit un texte saisi (virgule ou point) en nombre ; null si impossible.
double? lireNombre(String texte) =>
    double.tryParse(texte.trim().replaceAll(',', '.'));

/// Saisie d'une **mesure** : clavier décimal, virgule ou point acceptés. Un
/// texte non convertible affiche une erreur et n'écrit rien ; à la perte du
/// focus, le champ revient à la dernière valeur écrite (design §10.9).
class MesureSaisie extends StatefulWidget {
  const MesureSaisie({
    super.key,
    required this.controleur,
    required this.champ,
  });

  final ControleurBilan controleur;
  final ChampModele champ;

  @override
  State<MesureSaisie> createState() => _MesureSaisieState();
}

class _MesureSaisieState extends State<MesureSaisie> {
  late final ValueListenable<ValeurChamp?> _valeur =
      widget.controleur.valeur(widget.champ.uuid);
  late final TextEditingController _texte =
      TextEditingController(text: _affichee());
  final FocusNode _focus = FocusNode();
  bool _erreur = false;

  String _affichee() {
    final v = _valeur.value;
    final n = v is ValeurNombre ? v.valeur : null;
    return n == null ? '' : formaterNombre(n);
  }

  @override
  void initState() {
    super.initState();
    _valeur.addListener(_surValeur);
    _focus.addListener(_surFocus);
  }

  /// Valeur modifiée ailleurs : recopiée seulement hors frappe.
  void _surValeur() {
    if (_focus.hasFocus) return;
    _synchroniser();
  }

  void _surFocus() {
    if (!_focus.hasFocus) _synchroniser();
  }

  void _synchroniser() {
    final affichee = _affichee();
    final change = _texte.text != affichee || _erreur;
    if (!change) return;
    _texte.text = affichee;
    if (_erreur) setState(() => _erreur = false);
  }

  /// Précision courante (texte libre complétant la valeur), vide si absente.
  String _precision() {
    final v = _valeur.value;
    return v is ValeurNombre ? (v.precision ?? '') : '';
  }

  void _surSaisie(String t) {
    final uuid = widget.champ.uuid;
    final precision = _precision();
    if (t.trim().isEmpty) {
      if (_erreur) setState(() => _erreur = false);
      // Une précision déjà saisie survit à l'effacement de la valeur.
      widget.controleur.ecrire(
          uuid,
          precision.trim().isEmpty
              ? null
              : ValeurNombre(null, precision: precision),
          urgence: UrgenceEcriture.frappe);
      return;
    }
    final n = lireNombre(t);
    if (n == null || !n.isFinite) {
      if (!_erreur) setState(() => _erreur = true);
      return;
    }
    if (_erreur) setState(() => _erreur = false);
    widget.controleur.ecrire(uuid, ValeurNombre(n, precision: precision),
        urgence: UrgenceEcriture.frappe);
  }

  void _surPrecision(String t) {
    // Valeur numérique : celle de la dernière saisie valide (un texte non
    // convertible n'a rien écrit).
    final v = _valeur.value;
    final n = v is ValeurNombre ? v.valeur : null;
    widget.controleur.ecrire(
        widget.champ.uuid,
        t.trim().isEmpty && n == null ? null : ValeurNombre(n, precision: t),
        urgence: UrgenceEcriture.frappe);
  }

  @override
  void dispose() {
    _valeur.removeListener(_surValeur);
    _focus.removeListener(_surFocus);
    _focus.dispose();
    _texte.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final unite = widget.champ.unite;
    final champ = TextField(
      controller: _texte,
      focusNode: _focus,
      keyboardType: const TextInputType.numberWithOptions(
          decimal: true, signed: true),
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[-0-9.,]'))],
      decoration: InputDecoration(
        isDense: true,
        errorText: _erreur ? 'Nombre attendu' : null,
        // suffixIcon (et non suffixText) : l'unité reste toujours visible.
        suffixIcon: unite == null
            ? null
            : Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(unite, style: TextStyle(color: Colors.grey.shade700)),
              ),
        suffixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
      ),
      onChanged: _surSaisie,
    );
    if (!widget.champ.precision) return champ;
    // Précision facultative sous la valeur (comme l'échelle).
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        champ,
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: ValueListenableBuilder<ValeurChamp?>(
            valueListenable: _valeur,
            builder: (context, _, _) => ZoneTexteLiee(
              valeur: _precision(),
              decoration: const InputDecoration(
                  labelText: 'Précision', isDense: true),
              onChanged: _surPrecision,
            ),
          ),
        ),
      ],
    );
  }
}
