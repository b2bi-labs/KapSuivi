// Enregistrement via le sélecteur de fichier : depuis file_picker 12, les octets
// sont obligatoires et le plugin écrit lui-même partout ; sur desktop,
// l'extension est ajoutée au fichier écrit si l'utilisateur l'a omise.
import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/core/utils/enregistrement_fichier.dart';
// ignore: depend_on_referenced_packages
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class _SelecteurFaux extends FilePickerPlatform with MockPlatformInterfaceMixin {
  _SelecteurFaux(this.chemin, {this.ecrire = true});

  final String? chemin;

  /// Comme le vrai plugin : il écrit les octets au chemin choisi.
  final bool ecrire;
  Uint8List? octetsRecus;
  String? nomRecu;
  String? mimeRecu;

  @override
  Future<Uri?> saveFile({
    required String fileName,
    required Uint8List bytes,
    required String mimeType,
    String? dialogTitle,
    String? initialDirectory,
    Function(FilePickerStatus)? onFileSaving,
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) async {
    octetsRecus = bytes;
    nomRecu = fileName;
    mimeRecu = mimeType;
    final c = chemin;
    if (c == null) return null;
    if (ecrire) await File(c).writeAsBytes(bytes);
    return Uri.file(c);
  }
}
void main() {
  late Directory temp;
  final octets = Uint8List.fromList([1, 2, 3]);

  setUp(() => temp = Directory.systemTemp.createTempSync('kapsuivi_enreg_'));
  tearDown(() => temp.deleteSync(recursive: true));

  test('mobile : octets fournis au sélecteur, aucun fichier réécrit', () async {
    final faux = _SelecteurFaux('${temp.path}/choisi.ksmodele', ecrire: false);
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
    expect(chemin, Uri.file('${temp.path}/choisi.ksmodele').toFilePath());
    // Le plugin écrit sur mobile : l'application n'écrit rien.
    expect(File(chemin!).existsSync(), isFalse);
  });

  test('desktop : octets au sélecteur, extension ajoutée au fichier écrit',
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

    expect(faux.octetsRecus, octets);
    expect(chemin, Uri.file('${temp.path}/sans_extension.ksmodele').toFilePath());
    expect(File(chemin!).readAsBytesSync(), octets);
    expect(File('${temp.path}/sans_extension').existsSync(), isFalse);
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
    expect(chemin, Uri.file('${temp.path}/Bilan.PDF').toFilePath());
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
