// Fiche de pass (spec sauvegarde-restauration, Requirement 2) : PDF généré en
// mémoire sans donnée patient, QR code qui encode la chaîne affichée.
import 'dart:convert';

import 'package:barcode/barcode.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/features/sauvegarde/data/fiche_pass_pdf.dart';
import 'package:kapsuivi/features/sauvegarde/data/pass_sauvegarde.dart';
import 'package:kapsuivi/features/sauvegarde/presentation/formulaires_pass.dart';

void main() {
  final pass = PassSauvegarde.depuisOctets(List<int>.generate(16, (i) => i * 7 + 1));

  test('la fiche est un PDF valide', () async {
    final pdf = await FichePassPdf.generer(
      pass: pass,
      uuidPass: 'uuid-du-pass',
      emission: DateTime(2026, 12, 2),
      versionApp: '0.1.0',
    );
    expect(pdf.length, greaterThan(1000));
    expect(latin1.decode(pdf.sublist(0, 5)), '%PDF-');
  });

  test('la fiche ne mentionne ni patient, ni praticien, ni appareil', () async {
    final pdf = await FichePassPdf.generer(
      pass: pass,
      uuidPass: 'uuid-du-pass',
      emission: DateTime(2026, 12, 2),
      versionApp: '0.1.0',
    );
    // Le contenu des flux PDF est compressé ; on vérifie au moins le document
    // brut (métadonnées, en-têtes) : rien de personnel ne doit y figurer.
    final texte = latin1.decode(pdf);
    for (final interdit in ['DUPONT', 'patient', 'praticien', 'Tablette']) {
      expect(texte.contains(interdit), isFalse, reason: interdit);
    }
  });

  test('le QR code encode exactement la chaîne affichée et se dessine', () {
    expect(pass.pourQr, pass.affichage);
    final elements = Barcode.qrCode().make(pass.pourQr, width: 180, height: 180).toList();
    expect(elements.whereType<BarcodeBar>().where((b) => b.black), isNotEmpty);
  });

  testWidgets('QrPass s\'affiche sans erreur', (tester) async {
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: QrPass(donnees: pass.pourQr))));
    expect(find.byType(QrPass), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('un pass scanné depuis le QR est reconnu (aller-retour)', () {
    expect(PassSauvegarde.decoder(pass.pourQr), pass);
  });
}
