// Mise en page en colonnes de l'onglet Mémo : chaque carte, mesurée à sa
// hauteur réelle, va dans la colonne la moins haute.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/features/traitements/presentation/memo/colonnes_cartes.dart';

Widget boite(String id, double hauteur) => SizedBox(
      key: ValueKey(id),
      height: hauteur,
      child: ColoredBox(color: Colors.grey, child: Text(id)),
    );

void main() {
  Future<void> monter(WidgetTester tester, double largeur, List<Widget> cartes,
      {double min = 360}) async {
    tester.view.physicalSize = Size(largeur, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: ColonnesCartes(largeurColonneMin: min, children: cartes),
        ),
      ),
    ));
  }

  Rect r(WidgetTester tester, String id) =>
      tester.getRect(find.byKey(ValueKey(id)));

  testWidgets('deux colonnes : hauteurs réelles, colonnes équilibrées',
      (tester) async {
    // Cas de la tablette : une carte haute à gauche, trois cartes à droite.
    await monter(tester, 900, [
      boite('rappel', 220),
      boite('note', 70),
      boite('bilan', 180),
      boite('suivi', 300),
    ]);
    // rappel : colonne 0 ; note : colonne 1 (plus basse) ; bilan : colonne 1
    // (70 < 220) ; suivi : colonne 0 (220 < 262).
    expect(r(tester, 'rappel').topLeft, const Offset(0, 0));
    expect(r(tester, 'note').top, 0);
    expect(r(tester, 'bilan').top, 70 + 12);
    expect(r(tester, 'suivi').top, 220 + 12);
    expect(r(tester, 'suivi').left, r(tester, 'rappel').left);
    expect(r(tester, 'note').left, r(tester, 'bilan').left);
    expect(r(tester, 'note').left, greaterThan(r(tester, 'rappel').right));
    // Équilibre : hauteur totale = la plus haute des deux colonnes.
    final tailles = tester.getSize(find.byType(ColonnesCartes));
    expect(tailles.height, 220 + 12 + 300);
  });

  testWidgets('largeur des colonnes : toute la largeur, espace de 12 px',
      (tester) async {
    await monter(tester, 900, [boite('a', 50), boite('b', 50)]);
    expect(r(tester, 'a').width, (900 - 12) / 2);
    expect(r(tester, 'b').width, (900 - 12) / 2);
    expect(r(tester, 'b').left - r(tester, 'a').right, 12);
  });

  testWidgets('nombre de colonnes selon la largeur', (tester) async {
    int colonnes() => {
          for (final id in ['a', 'b', 'c', 'd'])
            r(tester, id).left.round()
        }.length;
    final cartes = [for (final id in ['a', 'b', 'c', 'd']) boite(id, 80)];
    await monter(tester, 500, cartes);
    expect(colonnes(), 1);
    await monter(tester, 800, cartes);
    expect(colonnes(), 2);
    await monter(tester, 1200, cartes);
    expect(colonnes(), 3);
    // Au plus trois colonnes, même très large.
    await monter(tester, 2400, cartes);
    expect(colonnes(), 3);
  });

  testWidgets('une seule colonne : cartes empilées sans vide', (tester) async {
    await monter(tester, 400, [boite('a', 100), boite('b', 60), boite('c', 40)]);
    expect(r(tester, 'a').top, 0);
    expect(r(tester, 'b').top, 112);
    expect(r(tester, 'c').top, 112 + 60 + 12);
    expect(tester.getSize(find.byType(ColonnesCartes)).height,
        100 + 12 + 60 + 12 + 40);
  });

  testWidgets('aucune carte : taille nulle, sans erreur', (tester) async {
    await monter(tester, 900, const []);
    expect(tester.getSize(find.byType(ColonnesCartes)).height, 0);
  });

  testWidgets('le contenu qui change de hauteur redispose les colonnes',
      (tester) async {
    Future<void> avec(double hauteurA) => monter(tester, 900, [
          boite('a', hauteurA),
          boite('b', 100),
          boite('c', 100),
        ]);
    await avec(300);
    // a (300) en colonne 0 ; b et c s'empilent en colonne 1.
    expect(r(tester, 'c').left, r(tester, 'b').left);
    expect(r(tester, 'c').top, 112);
    await avec(50);
    // a (50) puis b en colonne 1 ; c retourne sous a (50 < 100).
    expect(r(tester, 'b').left, greaterThan(r(tester, 'a').left));
    expect(r(tester, 'c').left, r(tester, 'a').left);
    expect(r(tester, 'c').top, 62);
  });
}
