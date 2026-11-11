import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/utils/media_service.dart';
import 'bilan_pdf_service.dart';

/// Enregistre un PDF généré à l'emplacement **choisi par le praticien**
/// (sélecteur de fichier du système), à la place d'un fichier temporaire.
///
/// Abstraction injectable : les tests la remplacent par un faux, le sélecteur
/// natif n'existant pas en test.
class EnregistreurPdf {
  const EnregistreurPdf();

  /// Demande où enregistrer [pdf] puis l'écrit. Retourne le chemin enregistré,
  /// ou `null` si le praticien a annulé.
  ///
  /// Sur mobile, le plugin écrit lui-même les octets fournis (obligatoires) ;
  /// sur desktop, il ne fait que renvoyer un chemin et c'est ici qu'on écrit.
  Future<String?> enregistrer(PdfGenere pdf) async {
    final desktop = MediaService.isDesktop;
    final chemin = await FilePicker.platform.saveFile(
      dialogTitle: 'Enregistrer le PDF du bilan',
      fileName: pdf.nomFichier,
      type: FileType.custom,
      allowedExtensions: const ['pdf'],
      bytes: desktop ? null : pdf.octets,
    );
    if (chemin == null) return null; // annulé
    if (!desktop) return chemin;

    final cheminFinal =
        chemin.toLowerCase().endsWith('.pdf') ? chemin : '$chemin.pdf';
    await File(cheminFinal).writeAsBytes(pdf.octets, flush: true);
    return cheminFinal;
  }
}

final enregistreurPdfProvider =
    Provider<EnregistreurPdf>((ref) => const EnregistreurPdf());
