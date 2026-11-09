// Tests de rendu de l'éditeur de score : mise en forme des textes statiques et
// mode compact des questions à options.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/core/theme/app_colors.dart';
import 'package:kapsuivi/features/bilan/data/models/score_definition.dart';
import 'package:kapsuivi/features/bilan/presentation/widgets/score/question_field.dart';
import 'package:kapsuivi/features/bilan/presentation/widgets/score/sous_champ_form.dart';

Widget _app(Widget child) => MaterialApp(
      home: Scaffold(body: SingleChildScrollView(child: child)),
    );

void main() {
  group('formulaire de texte : gras / italique', () {
    testWidgets('désactivés par défaut, activables, appliqués à la saisie',
        (tester) async {
      await tester.pumpWidget(_app(const SousChampForm(
        definition: ScoreDefinition.empty,
        typeInitial: TypeSousChamp.texte,
      )));

      TextStyle styleSaisie() =>
          tester.widget<EditableText>(find.byType(EditableText)).style;

      // État initial : ni gras ni italique.
      expect(styleSaisie().fontWeight, FontWeight.normal);
      expect(styleSaisie().fontStyle, FontStyle.normal);

      await tester.tap(find.text('Gras'));
      await tester.pump();
      expect(styleSaisie().fontWeight, FontWeight.w700);
      expect(styleSaisie().fontStyle, FontStyle.normal);

      await tester.tap(find.text('Italique'));
      await tester.pump();
      expect(styleSaisie().fontStyle, FontStyle.italic);

      // Re-cliquer désactive.
      await tester.tap(find.text('Gras'));
      await tester.pump();
      expect(styleSaisie().fontWeight, FontWeight.normal);
    });
  });

  group('rendu d\'un texte statique', () {
    Text texteRendu(WidgetTester tester, String libelle) =>
        tester.widget<Text>(find.text(libelle));

    testWidgets('gras et italique appliqués', (tester) async {
      await tester.pumpWidget(_app(const QuestionField(
        element: SousChampScore(
          id: '',
          libelle: 'Consigne',
          type: TypeSousChamp.texte,
          gras: true,
          italique: true,
        ),
      )));
      final style = texteRendu(tester, 'Consigne').style!;
      expect(style.fontWeight, FontWeight.w700);
      expect(style.fontStyle, FontStyle.italic);
    });

    testWidgets('texte simple : ni gras ni italique, pas de séparateur',
        (tester) async {
      await tester.pumpWidget(_app(const QuestionField(
        element: SousChampScore(
            id: '', libelle: 'Note', type: TypeSousChamp.texte),
      )));
      final style = texteRendu(tester, 'Note').style!;
      expect(style.fontWeight, isNot(FontWeight.w700));
      expect(style.fontStyle, isNot(FontStyle.italic));
      expect(find.byType(Divider), findsNothing);
    });

    testWidgets('titre : style de l\'en-tête d\'un bloc titré du bilan',
        (tester) async {
      await tester.pumpWidget(_app(const QuestionField(
        element: SousChampScore(
          id: '',
          libelle: 'Partie A',
          type: TypeSousChamp.texte,
          styleTexte: StyleTexte.titre,
        ),
      )));
      final style = texteRendu(tester, 'Partie A').style!;
      expect(style.fontWeight, FontWeight.w600);
      expect(style.color, AppColors.primary);
      expect(find.byType(Divider), findsNothing);
    });
  });

  group('mode compact', () {
    const radio = SousChampScore(
      id: 'q1',
      libelle: 'Côté',
      type: TypeSousChamp.radio,
      compact: true,
      options: [
        OptionValuee(libelle: 'Droit', valeur: 1),
        OptionValuee(libelle: 'Gauche', valeur: 2),
      ],
    );

    Widget champ(int? valeur) => _app(
        QuestionField(element: radio, valeur: valeur, onChanged: (_) {}));

    testWidgets('coche sur l\'option sélectionnée uniquement', (tester) async {
      await tester.pumpWidget(champ(0));
      expect(find.text('Côté'), findsOneWidget);
      expect(find.byIcon(Icons.check), findsOneWidget);
      final seg = tester.widget<SegmentedButton<int>>(
          find.byType(SegmentedButton<int>));
      expect(seg.selected, {0});
    });

    testWidgets('largeur identique avec ou sans sélection', (tester) async {
      await tester.pumpWidget(champ(null));
      final sans = tester.getSize(find.byType(SegmentedButton<int>));
      expect(find.byIcon(Icons.check), findsNothing);

      await tester.pumpWidget(champ(1));
      final avec = tester.getSize(find.byType(SegmentedButton<int>));
      expect(avec.width, sans.width);
    });
  });
}
