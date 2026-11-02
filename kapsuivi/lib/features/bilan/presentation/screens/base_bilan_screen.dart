import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/section_tab_bar.dart';
import '../widgets/body_charts_library_view.dart';
import '../widgets/scores_library_view.dart';
import '../widgets/templates_library_view.dart';

/// Écran **Base Bilan** — regroupe les trois librairies du Bilan sous un même
/// item de navigation (R1.1) : Modèles, Scores, Fonds de body chart.
///
///  - Modèles → tâche #6 ([TemplatesLibraryView])
///  - Scores → tâche #5 ([ScoresLibraryView])
///  - Body Charts → tâche #4 ([BodyChartsLibraryView])
class BaseBilanScreen extends StatefulWidget {
  const BaseBilanScreen({super.key});

  @override
  State<BaseBilanScreen> createState() => _BaseBilanScreenState();
}

class _BaseBilanScreenState extends State<BaseBilanScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: const Text('Base Bilan'),
      ),
      body: Column(
        children: [
          SectionTabBar(
            selectedIndex: _selectedIndex,
            onSelected: (i) => setState(() => _selectedIndex = i),
            tabs: const [
              SectionTab(icon: Icons.assignment_outlined, label: 'Modèles'),
              SectionTab(icon: Icons.calculate_outlined, label: 'Scores'),
              SectionTab(
                  icon: Icons.accessibility_new_outlined,
                  label: 'Body Charts'),
            ],
          ),
          const Divider(height: 1),
          Expanded(child: _buildSection()),
        ],
      ),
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
