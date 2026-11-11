import 'package:flutter/material.dart';
import 'controleur_bilan.dart';

/// Indicateur d'enregistrement automatique (sous-titre de l'AppBar du bilan,
/// design §10.6) : « Enregistrement… », « Enregistré » (coche) ou « Échec de
/// l'enregistrement — Réessayer ». Pas de bouton Sauvegarder (R7.12).
class IndicateurEnregistrement extends StatelessWidget {
  const IndicateurEnregistrement({super.key, required this.controleur});

  final ControleurBilan controleur;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controleur,
      builder: (context, _) {
        const style = TextStyle(fontSize: 12, fontWeight: FontWeight.normal);
        switch (controleur.etat) {
          case EtatEnregistrement.aJour:
            return const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.check, size: 14, color: Colors.white70),
                SizedBox(width: 4),
                Text('Enregistré',
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.normal,
                        color: Colors.white70)),
              ],
            );
          case EtatEnregistrement.enCours:
            return const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 12,
                  height: 12,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: Colors.white70),
                ),
                SizedBox(width: 6),
                Text('Enregistrement…',
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.normal,
                        color: Colors.white70)),
              ],
            );
          case EtatEnregistrement.echec:
            return InkWell(
              onTap: controleur.reessayer,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.error_outline,
                      size: 14, color: Colors.red.shade200),
                  const SizedBox(width: 4),
                  Text(
                    'Échec de l\'enregistrement — Réessayer',
                    style: style.copyWith(
                        color: Colors.red.shade200,
                        decoration: TextDecoration.underline,
                        decorationColor: Colors.red.shade200),
                  ),
                ],
              ),
            );
        }
      },
    );
  }
}
