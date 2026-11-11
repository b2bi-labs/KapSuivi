import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/theme_mode_provider.dart';
import '../../../../core/utils/breakpoints.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/corps_sans_app_bar.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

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
          const _SectionHeader('Sécurité'),
          const _BiometrieTile(),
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
          const _SectionHeader('Tags'),
          ListTile(
            leading: const Icon(Icons.label_outline),
            title: const Text('Tags de Traitement'),
            subtitle: const Text('Créer et gérer vos catégories de traitement'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.go('/settings/tags'),
          ),
          ListTile(
            leading: const Icon(Icons.sell_outlined),
            title: const Text('Tags de Bilan'),
            subtitle: const Text('Créer et gérer vos catégories de bilan'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.go('/settings/tags-bilan'),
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

/// Interrupteur du déverrouillage biométrique. L'activation exige une
/// authentification biométrique réussie, pour ne pas activer une option qui
/// ne fonctionnerait pas (aucune empreinte enregistrée, etc.).
class _BiometrieTile extends ConsumerStatefulWidget {
  const _BiometrieTile();

  @override
  ConsumerState<_BiometrieTile> createState() => _BiometrieTileState();
}

class _BiometrieTileState extends ConsumerState<_BiometrieTile> {
  bool _enCours = false;

  Future<void> _changer(bool activer) async {
    if (_enCours) return;
    setState(() => _enCours = true);
    final messenger = ScaffoldMessenger.of(context);
    final service = ref.read(authServiceProvider);
    try {
      if (activer) {
        final ok = await service.authenticateWithBiometrics();
        if (!ok) {
          showAppSnackBar(
            messenger,
            'Biométrie non activée : authentification échouée ou annulée.',
            type: TypeMessage.erreur,
          );
          return;
        }
      }
      await service.setBiometricEnabled(activer);
      ref.invalidate(biometricEnabledProvider);
    } finally {
      if (mounted) setState(() => _enCours = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final disponible = ref.watch(biometricAvailableProvider).value ?? false;
    final active = ref.watch(biometricEnabledProvider).value ?? false;

    return SwitchListTile(
      secondary: const Icon(Icons.fingerprint),
      title: const Text('Déverrouillage biométrique'),
      subtitle: Text(disponible
          ? 'Empreinte ou visage, en complément du code PIN'
          : 'Aucune biométrie disponible sur cet appareil'),
      value: active && disponible,
      onChanged: (disponible && !_enCours) ? _changer : null,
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
