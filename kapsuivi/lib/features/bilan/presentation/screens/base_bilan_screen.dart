import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/section_tab_bar.dart';

/// Écran **Base Bilan** — regroupe les trois librairies du Bilan sous un même
/// item de navigation (R1.1) : Templates, Scores, Fonds de body chart.
///
/// Coquille de navigation (tâche #3) : les trois onglets sont présents mais
/// vides. Leur contenu sera rempli ultérieurement :
///  - Fonds de body chart → tâche #4
///  - Scores → tâche #5
///  - Templates → tâche #6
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
        return const _PlaceholderSection(
            icon: Icons.assignment_outlined, label: 'Modèles — Phase 2a');
      case 1:
        return const _PlaceholderSection(
            icon: Icons.calculate_outlined, label: 'Scores — Phase 2a');
      default:
        return const _PlaceholderSection(
            icon: Icons.accessibility_new_outlined,
            label: 'Body Charts — Phase 2a');
    }
  }
}

/// Coquille vide d'un onglet de librairie non encore implémenté.
class _PlaceholderSection extends StatelessWidget {
  const _PlaceholderSection({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 56, color: Colors.grey.shade300),
          const SizedBox(height: 12),
          Text(label,
              style: TextStyle(color: Colors.grey.shade400, fontSize: 15)),
        ],
      ),
    );
  }
}
