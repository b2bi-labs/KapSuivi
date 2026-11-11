import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'media_service.dart';

/// Fait choisir l'emplacement d'un fichier par le **sélecteur du système** puis
/// y écrit [octets]. Retourne le chemin enregistré, ou `null` si annulé.
///
/// `FilePicker.saveFile` ne se comporte pas pareil selon la plateforme :
/// - **Android / iOS** : les [octets] sont **obligatoires** et c'est le plugin
///   qui écrit le fichier (sans eux, il lève une exception) ; on ne réécrit
///   pas.
/// - **Desktop** : le plugin ne renvoie qu'un chemin ; on écrit nous-mêmes, en
///   ajoutant [extension] si l'utilisateur ne l'a pas saisie (ex. `.pdf`).
///
/// [desktop] permet de forcer la branche (tests) ; par défaut, la plateforme.
Future<String?> enregistrerAvecSelecteur({
  required String titre,
  required String nomFichier,
  required Uint8List octets,
  String? extension,
  FileType type = FileType.any,
  List<String>? extensionsAutorisees,
  bool? desktop,
}) async {
  final estDesktop = desktop ?? MediaService.isDesktop;
  final chemin = await FilePicker.platform.saveFile(
    dialogTitle: titre,
    fileName: nomFichier,
    type: type,
    allowedExtensions: extensionsAutorisees,
    bytes: estDesktop ? null : octets,
  );
  if (chemin == null) return null; // annulé
  if (!estDesktop) return chemin;

  final cheminFinal = extension == null ||
          chemin.toLowerCase().endsWith(extension.toLowerCase())
      ? chemin
      : '$chemin$extension';
  await File(cheminFinal).writeAsBytes(octets, flush: true);
  return cheminFinal;
}
