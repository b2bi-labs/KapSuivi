import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/marqueur.dart';
import 'operation_sauvegarde.dart';

/// Dernier résultat d'une restauration (échec, annulation, réussite), affiché
/// dans les paramètres jusqu'à ce que l'utilisateur l'acquitte (Requirement 10.5).
class ResultatRestaurationTile extends ConsumerWidget {
  const ResultatRestaurationTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final resultat = ref.watch(resultatRestaurationProvider).valueOrNull;
    if (resultat == null) return const SizedBox.shrink();
    final echec = resultat.resultat == 'echec';
    final theme = Theme.of(context);
    return ListTile(
      leading: Icon(
        echec ? Icons.error_outline : Icons.info_outline,
        color: echec ? theme.colorScheme.error : theme.colorScheme.primary,
      ),
      title: Text(switch (resultat.resultat) {
        'echec' => 'Dernière restauration : échec',
        'annulee' => 'Dernière restauration : annulée',
        _ => 'Dernière restauration : réussie',
      }),
      subtitle: Text(resultat.message),
      trailing: TextButton(
        onPressed: () async {
          final racine = await ref.read(racineSupportProvider.future);
          await MarqueurOperation(racine).acquitterResultat();
          ref.invalidate(resultatRestaurationProvider);
        },
        child: const Text('OK'),
      ),
    );
  }
}
