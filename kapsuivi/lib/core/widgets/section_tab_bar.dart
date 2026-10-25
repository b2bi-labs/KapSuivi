import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Un onglet de [SectionTabBar] : icône + label.
class SectionTab {
  const SectionTab({required this.icon, required this.label});
  final IconData icon;
  final String label;
}

/// Barre d'onglets horizontale compacte (fond primary dark).
///
/// Toute la largeur de chaque onglet est cliquable. L'onglet actif est marqué
/// par une pastille arrondie `secondary` (surbrillance type NavigationRail)
/// dimensionnée au contenu, avec texte + icône foncés.
///
/// Responsive : icône et label côte à côte quand la largeur le permet, label
/// sous l'icône lorsque l'onglet est trop étroit.
class SectionTabBar extends StatelessWidget {
  const SectionTabBar({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onSelected,
    this.indicatorColor = AppColors.secondary,
  });

  final List<SectionTab> tabs;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final Color indicatorColor;

  /// En dessous de cette largeur d'écran, le label passe sous l'icône
  /// (aligné sur le breakpoint smartphone du shell).
  static const double _stackedScreenWidthBreakpoint = 600;

  /// Filet de sécurité : en dessous de cette largeur par onglet, on empile
  /// aussi (utile si beaucoup d'onglets sur un écran large).
  static const double _minPerTabWidthForRow = 120;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    return Material(
      color: AppColors.primaryDark,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final perTabWidth = constraints.maxWidth / tabs.length;
          final stacked = screenWidth < _stackedScreenWidthBreakpoint ||
              perTabWidth < _minPerTabWidthForRow;
          return SizedBox(
            height: stacked ? 56 : 52,
            child: Row(
              children: List.generate(tabs.length, (i) {
                return Expanded(
                  child: _TabItem(
                    tab: tabs[i],
                    selected: i == selectedIndex,
                    stacked: stacked,
                    indicatorColor: indicatorColor,
                    onTap: () => onSelected(i),
                  ),
                );
              }),
            ),
          );
        },
      ),
    );
  }
}

class _TabItem extends StatelessWidget {
  const _TabItem({
    required this.tab,
    required this.selected,
    required this.stacked,
    required this.indicatorColor,
    required this.onTap,
  });

  final SectionTab tab;
  final bool selected;
  final bool stacked;
  final Color indicatorColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? AppColors.primaryDark : Colors.white;
    final icon = Icon(tab.icon, size: 18, color: fg);
    final label = Flexible(
      child: Text(
        tab.label,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: stacked ? 11 : 13,
          color: fg,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
    );

    final content = stacked
        ? Column(
            mainAxisSize: MainAxisSize.min,
            children: [icon, const SizedBox(height: 2), label],
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [icon, const SizedBox(width: 6), label],
          );

    // InkWell sur toute la largeur de l'onglet (zone cliquable + ripple pleine
    // largeur), pastille de surbrillance dimensionnée au seul contenu.
    return InkWell(
      onTap: onTap,
      child: Center(
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: stacked ? 8 : 14,
            vertical: stacked ? 5 : 7,
          ),
          decoration: BoxDecoration(
            color: selected ? indicatorColor : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
          ),
          child: content,
        ),
      ),
    );
  }
}
