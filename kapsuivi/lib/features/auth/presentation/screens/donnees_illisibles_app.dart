import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

/// Écran affiché quand la base chiffrée existe mais que sa clé est introuvable
/// (`CleDonneesAbsenteException`). Aucune donnée n'est modifiée ni supprimée.
///
/// La restauration d'une sauvegarde `.ksbak` y sera proposée avec la spec
/// `sauvegarde-restauration` (Requirement 16.7) ; en attendant, l'écran
/// explique la situation.
class DonneesIllisiblesApp extends StatelessWidget {
  const DonneesIllisiblesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'KapSuivi',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      home: Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 520),
                child: const Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.lock_outline, size: 40),
                    SizedBox(height: 16),
                    Text(
                      'Données illisibles',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 12),
                    Text(
                      'La base de données est présente, mais la clé qui la '
                      'protège est introuvable sur cet appareil. KapSuivi n\'a '
                      'rien modifié ni supprimé.',
                    ),
                    SizedBox(height: 12),
                    Text(
                      'Fermez et relancez l\'application. Si le message '
                      'persiste, ne désinstallez pas KapSuivi : restaurez une '
                      'sauvegarde .ksbak (disponible dans une prochaine '
                      'version) ou contactez le support.',
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
