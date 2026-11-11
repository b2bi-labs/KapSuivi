import 'package:file_picker/file_picker.dart' show FileType;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/utils/enregistrement_fichier.dart';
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
  Future<String?> enregistrer(PdfGenere pdf) {
    return enregistrerAvecSelecteur(
      titre: 'Enregistrer le PDF du bilan',
      nomFichier: pdf.nomFichier,
      octets: pdf.octets,
      extension: '.pdf',
      type: FileType.custom,
      extensionsAutorisees: const ['pdf'],
    );
  }
}

final enregistreurPdfProvider =
    Provider<EnregistreurPdf>((ref) => const EnregistreurPdf());
