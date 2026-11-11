import 'package:flutter/material.dart';
import '../screens/tags_bilan_settings_screen.dart';
import '../screens/tags_settings_screen.dart';

/// Ouvre la gestion des **tags de traitement** *par-dessus* l'écran courant
/// (et le modal qui l'a lancée), sans le fermer : au retour, le formulaire est
/// retrouvé intact et sa liste de tags, réactive, montre les tags créés.
///
/// Poussée sur le navigateur racine (jamais via GoRouter) : le modal et les
/// écrans hors shell y vivent aussi, et une route enfant du `ShellRoute`
/// poussée depuis un écran hors shell duplique la clé du shell.
Future<void> ouvrirGestionTagsTraitement(BuildContext context) {
  return Navigator.of(context, rootNavigator: true).push<void>(
    MaterialPageRoute(builder: (_) => const TagsSettingsScreen()),
  );
}

/// Idem pour les **tags de bilan** (librairie distincte).
Future<void> ouvrirGestionTagsBilan(BuildContext context) {
  return Navigator.of(context, rootNavigator: true).push<void>(
    MaterialPageRoute(builder: (_) => const TagsBilanSettingsScreen()),
  );
}
