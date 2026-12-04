import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'media_service.dart';

/// Fait choisir l'emplacement d'un fichier par le **sélecteur du système** et y
/// enregistre [octets]. Retourne le chemin enregistré (ou l'URI si le système
/// n'en donne pas), ou `null` si annulé.
///
/// Depuis `file_picker` 12, `FilePicker.saveFile` exige les [octets] et écrit
/// lui-même le fichier sur toutes les plateformes. Sur desktop, si
/// l'utilisateur n'a pas saisi [extension] (ex. `.pdf`), le fichier écrit est
/// renommé pour l'ajouter.
///
/// [desktop] permet de forcer la branche (tests) ; par défaut, la plateforme.
Future<String?> enregistrerAvecSelecteur({
  required String titre,
  required String nomFichier,
  required Uint8List octets,
  String? extension,
  String mimeType = 'application/octet-stream',
  bool? desktop,
}) async {
  final estDesktop = desktop ?? MediaService.isDesktop;
  final uri = await FilePicker.saveFile(
    dialogTitle: titre,
    fileName: nomFichier,
    bytes: octets,
    mimeType: mimeType,
  );
  if (uri == null) return null; // annulé
  if (uri.scheme != 'file') return uri.toString();

  final chemin = uri.toFilePath();
  if (!estDesktop ||
      extension == null ||
      chemin.toLowerCase().endsWith(extension.toLowerCase())) {
    return chemin;
  }
  final cheminFinal = '$chemin$extension';
  await File(chemin).rename(cheminFinal);
  return cheminFinal;
}
