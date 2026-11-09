import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/theme_mode_provider.dart';
import '../../../../core/utils/breakpoints.dart';
import '../../../../core/widgets/corps_sans_app_bar.dart';

/// Écran principal des paramètres de l'application.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    // Écran large : le rail indique déjà « Paramètres », pas d'AppBar.
    final large = estEcranLarge(context);

    final liste = ListView(
        children: [
          const _SectionHeader('Praticien'),
          ListTile(
            leading: const Icon(Icons.person_outline),
            title: const Text('Informations praticien'),
            subtitle: const Text('Identité, coordonnées, ADELI / RPPS'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.go('/settings/praticien'),
          ),
          const Divider(),
          const _SectionHeader('Apparence'),
          RadioGroup<ThemeMode>(
            groupValue: themeMode,
            onChanged: (v) {
              if (v != null) {
                ref.read(themeModeProvider.notifier).definir(v);
              }
            },
            child: const Column(
              children: [
                RadioListTile<ThemeMode>(
                  title: Text('Suivre le système'),
                  secondary: Icon(Icons.brightness_auto_outlined),
                  value: ThemeMode.system,
                ),
                RadioListTile<ThemeMode>(
                  title: Text('Clair'),
                  secondary: Icon(Icons.light_mode_outlined),
                  value: ThemeMode.light,
                ),
                RadioListTile<ThemeMode>(
                  title: Text('Sombre'),
                  secondary: Icon(Icons.dark_mode_outlined),
                  value: ThemeMode.dark,
                ),
              ],
            ),
          ),
          const Divider(),
          const _SectionHeader('Traitements'),
          ListTile(
            leading: const Icon(Icons.label_outline),
            title: const Text('Tags de traitement'),
            subtitle: const Text('Créer et gérer vos catégories'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.go('/settings/tags'),
          ),
          const Divider(),
          const _SectionHeader('Données'),
          const ListTile(
            leading: Icon(Icons.import_export),
            title: Text('Import / Export'),
            subtitle: Text('À venir — Phase 4'),
            enabled: false,
          ),
          const ListTile(
            leading: Icon(Icons.backup_outlined),
            title: Text('Sauvegarde & synchronisation'),
            subtitle: Text('À venir — Phase 5'),
            enabled: false,
          ),
        ],
      );

    return Scaffold(
      appBar: large ? null : AppBar(title: const Text('Paramètres')),
      body: large ? CorpsSansAppBar(child: liste) : liste,
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.label);
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(
        label.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
      ),
    );
  }
}
