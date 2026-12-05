import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:kapsuivi_orthographe/kapsuivi_orthographe.dart';

import 'service_orthographe.dart';

/// Contrôleur d'un champ de **texte libre** avec correction orthographique.
///
/// Il vérifie son texte (à la création, puis à chaque modification) et
/// souligne en rouge ondulé les mots erronés. Le soulignement est dessiné ici
/// plutôt que par le correcteur de Flutter, qui l'efface sur le mot sélectionné
/// ou touché : ici il reste, sauf pour le mot en cours de frappe.
///
/// À utiliser avec [ChampOrthographe] (menu des corrections) :
///
/// ```dart
/// final _ctrl = ControleurOrthographe(text: 'texte');
/// ...
/// ChampOrthographe(child: TextField(controller: _ctrl, ...))
/// ```
class ControleurOrthographe extends TextEditingController {
  ControleurOrthographe({super.text}) : _texteSuivi = text ?? '' {
    addListener(_surChangement);
    if (_texteSuivi.isNotEmpty) _verifier();
  }

  /// Un mot reste sans soulignement tant qu'on le tape, puis ce délai écoulé.
  static const Duration delaiSaisie = Duration(milliseconds: 1500);

  /// Résultat de la dernière vérification, valable pour [_texteVerifie].
  List<MotErrone> _erreurs = const [];
  String _texteVerifie = '';

  String _texteSuivi;
  int _generation = 0;
  DateTime? _derniereSaisie;
  Timer? _minuteur;
  bool _libere = false;

  void _surChangement() {
    if (text == _texteSuivi) return;
    _texteSuivi = text;
    _derniereSaisie = DateTime.now();
    _minuteur?.cancel();
    // Rafraîchit l'affichage quand le mot en cours de frappe redevient souligné.
    _minuteur = Timer(delaiSaisie, () {
      if (!_libere) notifyListeners();
    });
    _verifier();
  }

  void _verifier() {
    final texte = text;
    final generation = ++_generation;
    if (texte.isEmpty) {
      _erreurs = const [];
      _texteVerifie = '';
      return;
    }
    ServiceOrthographe.instance.verifier(texte, source: this).then((resultat) {
      if (_libere || resultat == null || generation != _generation) return;
      _erreurs = resultat;
      _texteVerifie = texte;
      notifyListeners();
    });
  }

  /// Résultat de la dernière vérification, recalé sur le texte actuel : les
  /// mots avant la modification ne bougent pas, ceux après sont décalés, celui
  /// qui est modifié disparaît (en attendant la nouvelle vérification).
  List<MotErrone> get erreurs {
    if (_erreurs.isEmpty) return const [];
    final courant = text;
    final ancien = _texteVerifie;
    if (courant == ancien) return _erreurs;

    final min = math.min(ancien.length, courant.length);
    var debut = 0;
    while (debut < min && ancien.codeUnitAt(debut) == courant.codeUnitAt(debut)) {
      debut++;
    }
    var fin = 0;
    while (fin < min - debut &&
        ancien.codeUnitAt(ancien.length - 1 - fin) ==
            courant.codeUnitAt(courant.length - 1 - fin)) {
      fin++;
    }
    final finAncien = ancien.length - fin;
    final decalage = courant.length - ancien.length;
    return [
      for (final e in _erreurs)
        if (e.fin <= debut)
          e
        else if (e.debut >= finAncien)
          MotErrone(e.debut + decalage, e.fin + decalage, e.suggestions),
    ];
  }

  /// Mot erroné qui contient la position [decalage] (bornes comprises).
  MotErrone? erreurEn(int decalage) {
    if (decalage < 0) return null;
    for (final e in erreurs) {
      if (decalage >= e.debut && decalage <= e.fin) return e;
    }
    return null;
  }

  bool get _frappeEnCours =>
      _derniereSaisie != null &&
      DateTime.now().difference(_derniereSaisie!) < delaiSaisie;

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    if (!ServiceOrthographe.disponible || !ServiceOrthographe.instance.actif) {
      return super.buildTextSpan(
          context: context, style: style, withComposing: withComposing);
    }
    final liste = erreurs;
    if (liste.isEmpty) {
      return super.buildTextSpan(
          context: context, style: style, withComposing: withComposing);
    }

    final texte = text;
    final curseur = selection.isValid && selection.isCollapsed
        ? selection.baseOffset
        : -1;
    final styleErreur =
        (style ?? const TextStyle()).merge(TextField.materialMisspelledTextStyle);
    final enfants = <TextSpan>[];
    var position = 0;
    for (final e in liste) {
      if (e.debut < position || e.fin > texte.length) continue;
      // Le mot qu'on est en train de taper n'est pas souligné.
      final enFrappe = _frappeEnCours && curseur > e.debut && curseur <= e.fin;
      if (e.debut > position) {
        enfants.add(TextSpan(text: texte.substring(position, e.debut)));
      }
      enfants.add(TextSpan(
        text: texte.substring(e.debut, e.fin),
        style: enFrappe ? null : styleErreur,
      ));
      position = e.fin;
    }
    if (position < texte.length) {
      enfants.add(TextSpan(text: texte.substring(position)));
    }
    return TextSpan(style: style, children: enfants);
  }

  @override
  void dispose() {
    _libere = true;
    _minuteur?.cancel();
    removeListener(_surChangement);
    super.dispose();
  }
}

/// Menu contextuel d'un champ de texte libre : les corrections du mot erroné
/// viennent en tête (clic droit sur Windows, appui long ou toucher sur
/// Android), suivies des actions habituelles (copier, coller...).
/// À passer à `contextMenuBuilder` d'un champ dont le contrôleur est un
/// [ControleurOrthographe].
Widget menuContextuelOrthographe(
  BuildContext context,
  EditableTextState state,
) {
  final actions = <ContextMenuButtonItem>[...state.contextMenuButtonItems];
  final controleur = state.widget.controller;
  final erreur = (state.widget.readOnly || controleur is! ControleurOrthographe)
      ? null
      : controleur.erreurEn(_positionVisee(state));
  if (erreur != null) {
    final plage = TextRange(start: erreur.debut, end: erreur.fin);
    final corrections = erreur.suggestions.isEmpty
        ? <ContextMenuButtonItem>[
            const ContextMenuButtonItem(
                label: 'Aucune suggestion', onPressed: null),
          ]
        : <ContextMenuButtonItem>[
            for (final s in erreur.suggestions.take(5))
              ContextMenuButtonItem(
                label: s,
                onPressed: () {
                  if (!state.mounted) return;
                  state.userUpdateTextEditingValue(
                    state.textEditingValue.replaced(plage, s),
                    SelectionChangedCause.toolbar,
                  );
                  state.hideToolbar();
                },
              ),
          ];
    actions.insertAll(0, corrections);
  }
  return AdaptiveTextSelectionToolbar.buttonItems(
    anchors: state.contextMenuAnchors,
    buttonItems: actions,
  );
}

bool get _bureau =>
    defaultTargetPlatform == TargetPlatform.windows ||
    defaultTargetPlatform == TargetPlatform.linux ||
    defaultTargetPlatform == TargetPlatform.macOS;

/// Position visée : le point du clic droit (bureau) ou le début de la sélection.
int _positionVisee(EditableTextState state) {
  final clic = state.renderEditable.lastSecondaryTapDownPosition;
  if (_bureau && clic != null) {
    return state.renderEditable.getPositionForPoint(clic).offset;
  }
  return state.currentTextEditingValue.selection.baseOffset;
}

/// Enveloppe d'un champ de texte libre (`TextField` ou `TextFormField`) dont le
/// contrôleur est un [ControleurOrthographe] et dont `contextMenuBuilder` est
/// [menuContextuelOrthographe].
///
/// Au toucher d'un mot erroné (tablette), elle ouvre le menu des corrections.
/// Sur ordinateur, le menu s'ouvre au clic droit.
class ChampOrthographe extends StatelessWidget {
  const ChampOrthographe({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerUp: (e) {
        if (e.kind == PointerDeviceKind.touch ||
            e.kind == PointerDeviceKind.stylus) {
          // Laisse le champ placer le curseur avant de regarder où il est.
          Future<void>.delayed(const Duration(milliseconds: 40), () {
            if (context.mounted) _ouvrirSurMotErrone(context);
          });
        }
      },
      child: child,
    );
  }

  static void _ouvrirSurMotErrone(BuildContext context) {
    final etat = _etatDuChamp(context);
    if (etat == null || !etat.mounted || etat.widget.readOnly) return;
    final controleur = etat.widget.controller;
    final selection = etat.textEditingValue.selection;
    if (controleur is! ControleurOrthographe ||
        !etat.widget.focusNode.hasFocus ||
        !selection.isValid ||
        !selection.isCollapsed) {
      return;
    }
    if (controleur.erreurEn(selection.baseOffset) != null) etat.showToolbar();
  }

  static EditableTextState? _etatDuChamp(BuildContext context) {
    EditableTextState? trouve;
    void visiter(Element e) {
      if (trouve != null) return;
      if (e is StatefulElement && e.state is EditableTextState) {
        trouve = e.state as EditableTextState;
        return;
      }
      e.visitChildren(visiter);
    }

    (context as Element).visitChildren(visiter);
    return trouve;
  }
}
