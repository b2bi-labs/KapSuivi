import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Canal avec `MainActivity` (Android) pour les **touches mortes** du clavier
/// physique (accent circonflexe ^, tréma ¨…).
///
/// Sur Android, le moteur Flutter insère le texte d'une touche physique avec
/// `(char) event.getUnicodeChar()` : pour une touche morte, le drapeau
/// « accent combinant » est perdu, l'accent est inséré seul puis la lettre
/// suit (« ^ » puis « e » au lieu de « ê »). Les autres applications
/// composent l'accent avec la lettre suivante.
///
/// `MainActivity` retient donc la touche morte, compose le caractère avec la
/// lettre suivante (`KeyCharacterMap.getDeadChar`, comme le système) et
/// l'envoie ici par la méthode `inserer`, qui l'écrit dans le champ de texte
/// actif. Sans effet hors Android.
const MethodChannel canalTouchesMortes = MethodChannel('fr.kapsuivi/clavier');

/// Branche la réception des caractères composés. À appeler une fois au
/// démarrage (après `WidgetsFlutterBinding.ensureInitialized`).
void installerTouchesMortesAndroid() {
  if (kIsWeb || !Platform.isAndroid) return;
  canalTouchesMortes.setMethodCallHandler((appel) async {
    if (appel.method == 'inserer') {
      return insererDansChampActif(appel.arguments as String);
    }
    return null;
  });
}

/// Insère [texte] à la position du curseur du champ de texte qui a le focus
/// (la sélection éventuelle est remplacée), par le chemin d'une saisie
/// utilisateur : filtres de saisie et `onChanged` s'appliquent.
///
/// Retourne `false` si aucun champ modifiable n'a le focus.
bool insererDansChampActif(String texte) {
  final contexte = FocusManager.instance.primaryFocus?.context;
  final champ = contexte?.findAncestorStateOfType<EditableTextState>();
  if (champ == null || champ.widget.readOnly) return false;

  final valeur = champ.textEditingValue;
  final selection = valeur.selection;
  final debut = selection.isValid ? selection.start : valeur.text.length;
  final fin = selection.isValid ? selection.end : valeur.text.length;
  final nouveauTexte = valeur.text.replaceRange(debut, fin, texte);
  champ.userUpdateTextEditingValue(
    TextEditingValue(
      text: nouveauTexte,
      selection: TextSelection.collapsed(offset: debut + texte.length),
    ),
    SelectionChangedCause.keyboard,
  );
  return true;
}
