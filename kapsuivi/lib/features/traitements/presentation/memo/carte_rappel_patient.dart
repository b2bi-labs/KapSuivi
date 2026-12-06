import 'package:flutter/material.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/anniversaire.dart';
import '../../domain/memo_champs_patient.dart';
import 'carte_memo.dart';

/// Carte **Rappel patient** (spec `memo-suivi`, R4) : valeur de chaque champ de
/// la fiche patient marqué mémo pour ce traitement, et un indicateur
/// d'anniversaire dans la fenêtre de ±7 jours.
///
/// Masquée par [OngletMemo] quand elle n'a rien à montrer ([aContenu]).
class CarteRappelPatient extends StatelessWidget {
  const CarteRappelPatient({
    super.key,
    required this.patient,
    required this.champsActifs,
    required this.aujourdhui,
  });

  final Patient patient;

  /// Clés des champs marqués mémo (`ChampPatientMemo.cle`).
  final Set<String> champsActifs;

  /// Date du jour (injectée pour les tests).
  final DateTime aujourdhui;

  /// Champs marqués, dans l'ordre de la fiche ; une clé inconnue (version
  /// future) est ignorée.
  static List<ChampPatientMemo> champs(Set<String> actifs) => [
        for (final c in ChampPatientMemo.values)
          if (actifs.contains(c.cle)) c,
      ];

  /// La carte a quelque chose à afficher : un champ marqué ou un anniversaire.
  static bool aContenu(
          Patient patient, Set<String> actifs, DateTime aujourdhui) =>
      champs(actifs).isNotEmpty ||
      indicateurAnniversaire(patient.dateNaissance, aujourdhui) != null;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final anniversaire =
        indicateurAnniversaire(patient.dateNaissance, aujourdhui);
    final liste = champs(champsActifs);
    return CarteMemo(
      titre: 'RAPPEL PATIENT',
      icone: Icons.push_pin_outlined,
      couleur: AppColors.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (anniversaire != null)
            Padding(
              padding: EdgeInsets.only(bottom: liste.isEmpty ? 0 : 10),
              child: Row(
                key: const ValueKey('anniversaire'),
                children: [
                  const Icon(Icons.cake_outlined,
                      size: 20, color: AppColors.accent),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      'Anniversaire ${anniversaire.libelle}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.accent),
                    ),
                  ),
                ],
              ),
            ),
          for (var i = 0; i < liste.length; i++)
            Padding(
              padding: EdgeInsets.only(top: i == 0 ? 0 : 8),
              child: _Ligne(
                libelle: liste[i].libelle,
                valeur: liste[i].valeur(patient),
              ),
            ),
        ],
      ),
    );
  }
}

class _Ligne extends StatelessWidget {
  const _Ligne({required this.libelle, required this.valeur});

  final String libelle;
  final String? valeur;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(libelle, style: styleDiscret(context)),
        valeur == null
            ? Text('Non renseigné',
                style: theme.textTheme.bodyMedium?.copyWith(
                    fontStyle: FontStyle.italic,
                    color: Colors.grey.shade500))
            : Text(valeur!, style: theme.textTheme.bodyMedium),
      ],
    );
  }
}
