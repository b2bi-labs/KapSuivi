import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/features/bilan/data/models/fichier_echange_bilan.dart';
import 'package:kapsuivi/features/bilan/data/models/score_definition.dart';
import 'package:kapsuivi/features/bilan/data/models/template_definition.dart';

/// Modèle Dart pur du fichier d'échange `.ksmodele` (#6b, R1.15–R1.22).
void main() {
  // Structure identique quel que soit l'uuid du modèle (ids internes fixes),
  // pour tester que l'empreinte ignore l'uuid de tête mais reflète le contenu.
  ModeleEchange modele(String uuid, String nom) => ModeleEchange(
        uuid: uuid,
        nom: nom,
        structure: TemplateDefinition.nouveau(genererId: () => 's-fixe'),
      );

  ScoreEchange score(String uuid, String nom) =>
      ScoreEchange(uuid: uuid, nom: nom, definition: ScoreDefinition.empty);

  FondEchange fond(String uuid, String nom, List<int> bytes) => FondEchange(
        uuid: uuid,
        nom: nom,
        origine: 'importe',
        imageBase64: base64Encode(bytes),
      );

  test('round-trip encode / decode conserve le contenu', () {
    final f = FichierEchangeBilan(
      description: 'Trames épaule',
      dateExport: DateTime.parse('2026-11-05T10:00:00.000'),
      versionApp: '0.1.0',
      modeles: [modele('m1', 'Épaule')],
      scores: [score('sc1', 'Constant')],
      bodyCharts: [fond('fd1', 'Face', [1, 2, 3, 4])],
    );

    final decode = FichierEchangeBilan.decode(f.encode());

    expect(decode.description, 'Trames épaule');
    expect(decode.versionApp, '0.1.0');
    expect(decode.dateExport, DateTime.parse('2026-11-05T10:00:00.000'));
    expect(decode.modeles.single.uuid, 'm1');
    expect(decode.modeles.single.nom, 'Épaule');
    expect(decode.scores.single.nom, 'Constant');
    expect(decode.bodyCharts.single.imageBytes, [1, 2, 3, 4]);
  });

  test('version plus récente : refus à la lecture (R1.22)', () {
    final json = {
      'formatVersion': FichierEchangeBilan.formatVersion + 1,
      'modeles': [],
      'scores': [],
      'bodyCharts': [],
    };
    expect(
      () => FichierEchangeBilan.fromJson(json),
      throwsA(isA<VersionEchangeException>()),
    );
  });

  test('version courante ou absente : acceptée', () {
    expect(FichierEchangeBilan.fromJson({'modeles': []}).estVide, isTrue);
    expect(
        FichierEchangeBilan.fromJson(
                {'formatVersion': FichierEchangeBilan.formatVersion})
            .estVide,
        isTrue);
  });

  test('empreinte : identique si même contenu, différente sinon', () {
    expect(modele('m1', 'A').empreinte, modele('m1', 'A').empreinte);
    // L'uuid ne fait pas partie de l'empreinte (diff par uuid puis contenu).
    expect(modele('m1', 'A').empreinte, modele('m2', 'A').empreinte);
    expect(modele('m1', 'A').empreinte, isNot(modele('m1', 'B').empreinte));
    expect(fond('f1', 'A', [1]).empreinte, isNot(fond('f1', 'A', [2]).empreinte));
  });

  test('fichier illisible : FormatException', () {
    expect(() => FichierEchangeBilan.decode('{pas du json'),
        throwsA(isA<FormatException>()));
    expect(() => FichierEchangeBilan.decode('[]'),
        throwsA(isA<FormatException>()));
  });
}
