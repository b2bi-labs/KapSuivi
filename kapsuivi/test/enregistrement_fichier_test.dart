// Enregistrement via le sélecteur de fichier : sur Android / iOS les octets
// sont obligatoires et le plugin écrit lui-même ; sur desktop on écrit au
// chemin choisi (extension ajoutée si besoin).
import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
// ignore: implementation_imports
import 'package:file_picker/src/platform/file_picker_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/core/utils/enregistrement_fichier.dart';
// ignore: depend_on_referenced_packages
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class _SelecteurFaux extends FilePickerPlatform with MockPlatformInterfaceMixin {
  _SelecteurFaux(this.chemin);

  final String? chemin;
  Uint8List? octetsRecus;
  String? nomRecu;

  @override
  Future<String?> saveFile({
    String? dialogTitle,
    String? fileName,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Uint8List? bytes,
    bool lockParentWindow = false,
  }) async {
    octetsRecus = bytes;
    nomRecu = fileName;
    return chemin;
  }
}

void main() {
  late Directory temp;
  final octets = Uint8List.fromList([1, 2, 3]);

  setUp(() => temp = Directory.systemTemp.createTempSync('kapsuivi_enreg_'));
  tearDown(() => temp.deleteSync(recursive: true));

  test('mobile : octets fournis au sélecteur, aucun fichier réécrit', () async {
    final faux = _SelecteurFaux('${temp.path}/choisi.ksmodele');
    FilePickerPlatform.instance = faux;

    final chemin = await enregistrerAvecSelecteur(
      titre: 't',
      nomFichier: 'base.ksmodele',
      octets: octets,
      extension: '.ksmodele',
      desktop: false,
    );

    expect(faux.octetsRecus, octets); // obligatoire sur Android
    expect(faux.nomRecu, 'base.ksmodele');
    expect(chemin, '${temp.path}/choisi.ksmodele');
    // Le plugin écrit sur mobile : l'application n'écrit rien.
    expect(File(chemin!).existsSync(), isFalse);
  });

  test('desktop : pas d\'octets au sélecteur, écriture + extension ajoutée',
      () async {
    final faux = _SelecteurFaux('${temp.path}/sans_extension');
    FilePickerPlatform.instance = faux;

    final chemin = await enregistrerAvecSelecteur(
      titre: 't',
      nomFichier: 'base.ksmodele',
      octets: octets,
      extension: '.ksmodele',
      desktop: true,
    );

    expect(faux.octetsRecus, isNull);
    expect(chemin, '${temp.path}/sans_extension.ksmodele');
    expect(File(chemin!).readAsBytesSync(), octets);
  });

  test('desktop : extension déjà présente (casse ignorée) non doublée',
      () async {
    FilePickerPlatform.instance = _SelecteurFaux('${temp.path}/Bilan.PDF');
    final chemin = await enregistrerAvecSelecteur(
      titre: 't',
      nomFichier: 'Bilan.pdf',
      octets: octets,
      extension: '.pdf',
      desktop: true,
    );
    expect(chemin, '${temp.path}/Bilan.PDF');
    expect(File(chemin!).existsSync(), isTrue);
  });

  test('annulation : null, rien n\'est écrit', () async {
    for (final desktop in [true, false]) {
      FilePickerPlatform.instance = _SelecteurFaux(null);
      final chemin = await enregistrerAvecSelecteur(
        titre: 't',
        nomFichier: 'x.pdf',
        octets: octets,
        desktop: desktop,
      );
      expect(chemin, isNull);
    }
    expect(temp.listSync(), isEmpty);
  });
}
