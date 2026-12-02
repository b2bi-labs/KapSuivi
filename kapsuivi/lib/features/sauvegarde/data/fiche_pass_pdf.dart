import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'pass_sauvegarde.dart';

/// Fiche imprimable du pass de sauvegarde. Spec `sauvegarde-restauration`,
/// Requirement 2.
///
/// Contient le pass en texte et en QR code, l'uuid du pass, la date d'émission,
/// la version de l'application et un avertissement. **Aucune** donnée patient,
/// aucun nom de praticien ni d'appareil (Requirement 2.3).
class FichePassPdf {
  FichePassPdf._();

  /// Génère le PDF en mémoire. [police] et [gras] : polices à glyphes accentués
  /// (Roboto embarquée) ; à défaut, les polices de base du PDF (sans accents).
  static Future<Uint8List> generer({
    required PassSauvegarde pass,
    required String uuidPass,
    required DateTime emission,
    required String versionApp,
    pw.Font? police,
    pw.Font? gras,
  }) async {
    final base = police ?? pw.Font.helvetica();
    final fort = gras ?? pw.Font.helveticaBold();
    final doc = pw.Document();
    final date = '${emission.day.toString().padLeft(2, '0')}/'
        '${emission.month.toString().padLeft(2, '0')}/${emission.year}';

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(48),
        theme: pw.ThemeData.withFont(base: base, bold: fort),
        build: (_) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text('KapSuivi',
                style: pw.TextStyle(font: fort, fontSize: 14, color: PdfColors.teal800)),
            pw.SizedBox(height: 6),
            pw.Text('Clé de sauvegarde',
                style: pw.TextStyle(font: fort, fontSize: 26)),
            pw.SizedBox(height: 24),
            pw.Container(
              padding: const pw.EdgeInsets.all(14),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: PdfColors.grey700, width: 1.2),
                borderRadius: pw.BorderRadius.circular(6),
              ),
              child: pw.Text(
                pass.affichage,
                style: pw.TextStyle(font: fort, fontSize: 22, letterSpacing: 1.5),
              ),
            ),
            pw.SizedBox(height: 24),
            pw.Center(
              child: pw.BarcodeWidget(
                barcode: pw.Barcode.qrCode(),
                data: pass.pourQr,
                width: 170,
                height: 170,
              ),
            ),
            pw.SizedBox(height: 24),
            pw.Text('Date d\'émission : $date'),
            pw.Text('Version de l\'application : $versionApp'),
            pw.Text('Identifiant du pass : $uuidPass',
                style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700)),
            pw.Spacer(),
            pw.Container(
              padding: const pw.EdgeInsets.all(12),
              decoration: const pw.BoxDecoration(color: PdfColors.amber100),
              child: pw.Text(
                'Conservez cette fiche précieusement, séparée de vos sauvegardes. '
                'Sans cette clé, vos sauvegardes sont irrécupérables après '
                'l\'effacement complet de l\'appareil ou son remplacement.',
                style: pw.TextStyle(font: fort, fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
    return doc.save();
  }
}
