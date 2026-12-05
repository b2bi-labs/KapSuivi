import 'dart:async';
import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/breakpoints.dart';

/// Shell responsive : rail latéral (tablette, PC) ou barre du bas (mobile).
///
/// Navigation : **Patients** et **Documents** en haut du rail, **Base Bilan** et
/// **Paramètres** alignés en bas. Sur smartphone, les quatre destinations se
/// suivent dans cet ordre.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.child});

  final Widget child;

  static const _destinations = [
    _NavDestination(
      icon: Icons.people_outline,
      selectedIcon: Icons.people,
      label: 'Patients',
      route: '/patients',
    ),
    _NavDestination(
      icon: Icons.description_outlined,
      selectedIcon: Icons.description,
      label: 'Documents',
      route: '/documents',
    ),
    _NavDestination(
      icon: Icons.assignment_outlined,
      selectedIcon: Icons.assignment,
      label: 'Base Bilan',
      route: '/base-bilan',
    ),
    _NavDestination(
      icon: Icons.settings_outlined,
      selectedIcon: Icons.settings,
      label: 'Paramètres',
      route: '/settings',
    ),
  ];

  /// Nombre de destinations placées en haut du rail ; les suivantes sont en bas.
  static const _nombreEnHaut = 2;

  int _selectedIndex(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    if (location.startsWith('/documents')) return 1;
    if (location.startsWith('/base-bilan')) return 2;
    if (location.startsWith('/settings')) return 3;
    return 0;
  }

  void _onDestinationSelected(BuildContext context, int index) {
    context.go(_destinations[index].route);
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = estEcranLarge(context);
    final selectedIndex = _selectedIndex(context);

    if (isTablet) {
      return Scaffold(
        body: Row(
          children: [
            _RailLateral(
              destinations: _destinations,
              nombreEnHaut: _nombreEnHaut,
              selectedIndex: selectedIndex,
              onSelected: (i) => _onDestinationSelected(context, i),
            ),
            const VerticalDivider(width: 1),
            Expanded(child: child),
          ],
        ),
      );
    }

    // Smartphone : bottom navigation
    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (i) => _onDestinationSelected(context, i),
        destinations: _destinations
            .map((d) => NavigationDestination(
                  icon: Icon(d.icon),
                  selectedIcon: Icon(d.selectedIcon),
                  label: d.label,
                ))
            .toList(),
      ),
    );
  }
}

/// Rail de navigation latéral : horloge et logo, les premières destinations
/// en haut, les suivantes en bas. Reprend le rendu du `NavigationRail`
/// Material 3 (pastille `secondary`, libellé sous l'icône), que Flutter ne
/// permet pas de répartir en deux groupes.
class _RailLateral extends StatelessWidget {
  const _RailLateral({
    required this.destinations,
    required this.nombreEnHaut,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<_NavDestination> destinations;
  final int nombreEnHaut;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    Widget item(int i) => _ItemRail(
          destination: destinations[i],
          selectionne: i == selectedIndex,
          onTap: () => onSelected(i),
        );

    return Container(
      width: 80,
      color: AppColors.primary,
      child: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Column(
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 2, bottom: 16),
                    child: _EnTeteRail(),
                  ),
                  for (var i = 0; i < nombreEnHaut; i++) item(i),
                  const Spacer(),
                  for (var i = nombreEnHaut; i < destinations.length; i++)
                    item(i),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EnTeteRail extends StatelessWidget {
  const _EnTeteRail();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const _Horloge(),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.asset(
            'assets/icons/icon-kapsuivi.png',
            width: 48,
            height: 48,
            fit: BoxFit.cover,
          ),
        ),
      ],
    );
  }
}

class _ItemRail extends StatelessWidget {
  const _ItemRail({
    required this.destination,
    required this.selectionne,
    required this.onTap,
  });

  final _NavDestination destination;
  final bool selectionne;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selectionne,
      label: destination.label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: 80,
          height: 72,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 56,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selectionne ? AppColors.secondary : Colors.transparent,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  selectionne ? destination.selectedIcon : destination.icon,
                  color: selectionne ? AppColors.primaryDark : Colors.white70,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                destination.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  color: selectionne ? Colors.white : Colors.white70,
                  fontWeight: selectionne ? FontWeight.w700 : FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
/// Horloge 24 h (HH:mm), rafraîchie à chaque changement de minute.
class _Horloge extends StatefulWidget {
  const _Horloge();

  @override
  State<_Horloge> createState() => _HorlogeState();
}

class _HorlogeState extends State<_Horloge> {
  Timer? _timer;
  late DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _planifier();
  }

  void _planifier() {
    final now = DateTime.now();
    final delai = Duration(
        seconds: 60 - now.second, milliseconds: -now.millisecond);
    _timer = Timer(delai, () {
      if (!mounted) return;
      setState(() => _now = DateTime.now());
      _planifier();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final h = _now.hour.toString().padLeft(2, '0');
    final m = _now.minute.toString().padLeft(2, '0');
    return Text(
      '$h:$m',
      style: const TextStyle(
        color: Colors.white,
        fontSize: 12,
        height: 1.2,
        fontWeight: FontWeight.w500,
        fontFeatures: [FontFeature.tabularFigures()],
      ),
    );
  }
}

class _NavDestination {
  const _NavDestination({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.route,
  });
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final String route;
}
