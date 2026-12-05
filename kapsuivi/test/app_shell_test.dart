// Navigation principale : Documents sous Patients ; Base Bilan et Paramètres
// alignés en bas du rail (écran large) ; barre du bas sur smartphone.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kapsuivi/features/shell/presentation/app_shell.dart';

Future<GoRouter> _monter(WidgetTester tester, Size taille) async {
  tester.view.physicalSize = taille;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  Widget page(String nom) => Center(child: Text('Page $nom'));
  final routeur = GoRouter(
    initialLocation: '/patients',
    routes: [
      ShellRoute(
        builder: (context, state, child) => AppShell(child: child),
        routes: [
          for (final r in ['patients', 'documents', 'base-bilan', 'settings'])
            GoRoute(path: '/$r', builder: (_, __) => page(r)),
        ],
      ),
    ],
  );
  await tester.pumpWidget(MaterialApp.router(routerConfig: routeur));
  await tester.pumpAndSettle();
  return routeur;
}

void main() {
  testWidgets('rail : Patients et Documents en haut, Base Bilan et Paramètres en bas',
      (tester) async {
    await _monter(tester, const Size(900, 800));

    double haut(String t) => tester.getTopLeft(find.text(t)).dy;
    expect(haut('Patients'), lessThan(haut('Documents')));
    expect(haut('Documents'), lessThan(haut('Base Bilan')));
    expect(haut('Base Bilan'), lessThan(haut('Paramètres')));

    // Les deux derniers sont collés en bas, les deux premiers restent en haut.
    expect(haut('Documents'), lessThan(300));
    expect(haut('Base Bilan'), greaterThan(800 - 200));
    expect(tester.getBottomLeft(find.text('Paramètres')).dy, greaterThan(800 - 60));
  });

  testWidgets('rail : un clic navigue et marque la destination sélectionnée',
      (tester) async {
    final routeur = await _monter(tester, const Size(900, 800));

    await tester.tap(find.text('Documents'));
    await tester.pumpAndSettle();
    expect(find.text('Page documents'), findsOneWidget);
    expect(routeur.state.matchedLocation, '/documents');
    expect(find.byIcon(Icons.description), findsOneWidget); // pleine = sélectionné
    expect(find.byIcon(Icons.description_outlined), findsNothing);
    expect(find.byIcon(Icons.people_outline), findsOneWidget);

    await tester.tap(find.text('Paramètres'));
    await tester.pumpAndSettle();
    expect(find.text('Page settings'), findsOneWidget);
    expect(find.byIcon(Icons.settings), findsOneWidget);
    expect(find.byIcon(Icons.description_outlined), findsOneWidget);

    await tester.tap(find.text('Base Bilan'));
    await tester.pumpAndSettle();
    expect(find.text('Page base-bilan'), findsOneWidget);
  });

  testWidgets('smartphone : barre du bas dans l\'ordre Patients, Documents, Base Bilan, Paramètres',
      (tester) async {
    await _monter(tester, const Size(400, 800));

    expect(find.byType(NavigationBar), findsOneWidget);
    final x = [
      for (final t in ['Patients', 'Documents', 'Base Bilan', 'Paramètres'])
        tester.getTopLeft(find.text(t)).dx,
    ];
    expect([...x]..sort(), x);
  });
}
