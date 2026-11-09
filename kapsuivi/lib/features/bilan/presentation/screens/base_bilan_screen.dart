import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/breakpoints.dart';
import '../../../../core/widgets/corps_sans_app_bar.dart';
import '../../../../core/widgets/section_tab_bar.dart';
import '../widgets/body_charts_library_view.dart';
import '../widgets/echange/assistant_export_bilan.dart';
import '../widgets/echange/assistant_import_bilan.dart';
import '../widgets/scores_library_view.dart';
import '../widgets/templates_library_view.dart';

/// Écran **Base Bilan** — regroupe les trois librairies du Bilan sous un même
/// item de navigation (R1.1) : Modèles, Scores, Fonds de body chart.
///
///  - Modèles → tâche #6 ([TemplatesLibraryView])
///  - Scores → tâche #5 ([ScoresLibraryView])
///  - Body Charts → tâche #4 ([BodyChartsLibraryView])
///
/// Le menu « ⋮ » (AppBar, ou bande des onglets sur écran large) porte l'**export / import par fichier** `.ksmodele`
/// (partage communautaire, #6b — R1.6–R1.10).
class BaseBilanScreen extends ConsumerStatefulWidget {
  const BaseBilanScreen({super.key});

  @override
  ConsumerState<BaseBilanScreen> createState() => _BaseBilanScreenState();
}

class _BaseBilanScreenState extends ConsumerState<BaseBilanScreen> {
  int _selectedIndex = 0;

  /// Menu « ⋮ » de partage (export / import `.ksmodele`), icône blanche (sur
  /// l'AppBar ou sur la bande des onglets).
  Widget _menuPartage() {
    return PopupMenuButton<String>(
      tooltip: 'Partage',
      iconColor: Colors.white,
      onSelected: (v) => switch (v) {
        'exporter' => ouvrirExportBilan(context),
        'importer' => ouvrirImportBilan(context, ref),
        _ => null,
      },
      itemBuilder: (_) => const [
        PopupMenuItem(
          value: 'exporter',
          child: ListTile(
            leading: Icon(Icons.file_upload_outlined),
            title: Text('Exporter des éléments'),
          ),
        ),
        PopupMenuItem(
          value: 'importer',
          child: ListTile(
            leading: Icon(Icons.file_download_outlined),
            title: Text('Importer un fichier'),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    // Écran large : le rail indique déjà « Base Bilan », pas d'AppBar ; le menu
    // de partage rejoint la bande des onglets.
    final large = estEcranLarge(context);
    final onglets = SectionTabBar(
      selectedIndex: _selectedIndex,
      onSelected: (i) => setState(() => _selectedIndex = i),
      tabs: const [
        SectionTab(icon: Icons.assignment_outlined, label: 'Modèles'),
        SectionTab(icon: Icons.calculate_outlined, label: 'Scores'),
        SectionTab(
            icon: Icons.accessibility_new_outlined, label: 'Body Charts'),
      ],
    );

    final corps = Column(
      children: [
        if (large)
          Row(
            children: [
              Expanded(child: onglets),
              // Même fond et même hauteur que la bande des onglets.
              Container(
                color: AppColors.primaryDark,
                height: 52,
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: _menuPartage(),
              ),
            ],
          )
        else
          onglets,
        const Divider(height: 1),
        Expanded(child: _buildSection()),
      ],
    );

    return Scaffold(
      appBar: large
          ? null
          : AppBar(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              title: const Text('Base Bilan'),
              actions: [_menuPartage()],
            ),
      body: large ? CorpsSansAppBar(child: corps) : corps,
    );
  }
  Widget _buildSection() {
    switch (_selectedIndex) {
      case 0:
        return const TemplatesLibraryView();
      case 1:
        return const ScoresLibraryView();
      default:
        return const BodyChartsLibraryView();
    }
  }
}
