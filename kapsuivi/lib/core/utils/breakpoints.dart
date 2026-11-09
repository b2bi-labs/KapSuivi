import 'package:flutter/widgets.dart';

/// Largeur d'écran à partir de laquelle l'application est en mise en page
/// « large » (tablette, PC) : `NavigationRail` latéral au lieu de la barre de
/// navigation basse du smartphone.
const double largeurEcranLarge = 600;

/// Vrai sur un écran large (≥ [largeurEcranLarge]). Sur ces écrans, le rail
/// de navigation indique déjà l'écran courant : les écrans racine (Patients,
/// Base Bilan, Paramètres) n'affichent donc **pas d'AppBar** et gagnent sa
/// hauteur.
bool estEcranLarge(BuildContext context) =>
    MediaQuery.sizeOf(context).width >= largeurEcranLarge;
