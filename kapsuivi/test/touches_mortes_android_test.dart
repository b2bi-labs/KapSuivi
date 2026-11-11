// Insertion d'un caractère composé (touche morte du clavier physique Android)
// dans le champ de texte actif : même chemin qu'une saisie utilisateur.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/core/utils/text_utils.dart';
import 'package:kapsuivi/core/utils/touches_mortes_android.dart';

void main() {
  Future<void> monter(
    WidgetTester tester,
    TextEditingController ctrl, {
    List<TextInputFormatter>? formatters,
    ValueChanged<String>? onChanged,
    bool readOnly = false,
  }) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: TextField(
          controller: ctrl,
          autofocus: true,
          readOnly: readOnly,
          inputFormatters: formatters,
          onChanged: onChanged,
        ),
      ),
    ));
    await tester.pump();
  }

  testWidgets('insère le caractère à la position du curseur', (tester) async {
    final ctrl = TextEditingController(text: 'tre');
    await monter(tester, ctrl);
    ctrl.selection = const TextSelection.collapsed(offset: 1);

    expect(insererDansChampActif('ê'), isTrue);
    expect(ctrl.text, 'têre');
    expect(ctrl.selection, const TextSelection.collapsed(offset: 2));
    ctrl.dispose();
  });

  testWidgets('remplace la sélection', (tester) async {
    final ctrl = TextEditingController(text: 'abc');
    await monter(tester, ctrl);
    ctrl.selection = const TextSelection(baseOffset: 1, extentOffset: 3);

    insererDansChampActif('ï');
    expect(ctrl.text, 'aï');
    ctrl.dispose();
  });

  testWidgets('onChanged et formatters s\'appliquent comme à la frappe',
      (tester) async {
    final ctrl = TextEditingController();
    final recus = <String>[];
    await monter(tester, ctrl,
        formatters: [UpperCaseTextFormatter()], onChanged: recus.add);

    insererDansChampActif('ê');
    expect(ctrl.text, 'Ê'); // majuscules forcées par le formatter
    expect(recus, ['Ê']);
    ctrl.dispose();
  });

  testWidgets('champ en lecture seule ou sans focus : rien n\'est inséré',
      (tester) async {
    final ctrl = TextEditingController(text: 'x');
    await monter(tester, ctrl, readOnly: true);
    expect(insererDansChampActif('ê'), isFalse);
    expect(ctrl.text, 'x');

    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();
    expect(insererDansChampActif('ê'), isFalse);
    ctrl.dispose();
  });
}
