// Fichier d'échange `.ksmodele` : entrée NON FIABLE (non chiffré, partagé entre
// kinés). Identifiants, extensions, images, tailles, profondeur, formules et
// chemins d'écriture sont contrôlés (spec securite-cles, étape 1.4).
import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/core/common/formula/formula.dart';
import 'package:kapsuivi/core/database/app_database.dart';
import 'package:kapsuivi/core/security/encryption_service.dart';
import 'package:kapsuivi/core/utils/media_service.dart';
import 'package:kapsuivi/features/bilan/data/models/fichier_echange_bilan.dart';
import 'package:kapsuivi/features/bilan/data/models/score_definition.dart';
import 'package:kapsuivi/features/bilan/data/models/template_definition.dart';
import 'package:kapsuivi/features/bilan/data/repositories/echange_bilan_repository.dart';

const _entetePng = [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A];

String _png() => base64Encode([..._entetePng, 1, 2, 3, 4, 5, 6, 7, 8]);

Map<String, dynamic> _modele(Object? uuid) => {
      'uuid': uuid,
      'nom': 'M',
      'structure': TemplateDefinition.nouveau(genererId: () => 's1').toJson(),
    };

Map<String, dynamic> _score(Object? uuid) => {
      'uuid': uuid,
      'nom': 'S',
      'definition': ScoreDefinition.empty.toJson(),
    };

Map<String, dynamic> _fond(Object? uuid,
        {String extension = '.png', String? image}) =>
    {
      'uuid': uuid,
      'nom': 'F',
      'origine': 'importe',
      'extension': extension,
      'image': image ?? _png(),
    };

FichierEchangeBilan _decode({
  List<Object?> modeles = const [],
  List<Object?> scores = const [],
  List<Object?> fonds = const [],
}) =>
    FichierEchangeBilan.decode(jsonEncode({
      'formatVersion': 1,
      'modeles': modeles,
      'scores': scores,
      'bodyCharts': fonds,
    }));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('identifiants', () {
    const refuses = [
      '../../evil',
      '..',
      'a/b',
      r'a\b',
      'a.b',
      'a:b',
      'fond.png:flux',
      '',
      ' ',
      'x\u0000y',
    ];

    for (final u in [...refuses, 'a' * 65]) {
      test('refusé pour chaque type : « ${u.replaceAll('\u0000', '\\0')} »', () {
        expect(() => _decode(modeles: [_modele(u)]),
            throwsA(isA<FichierEchangeInvalideException>()));
        expect(() => _decode(scores: [_score(u)]),
            throwsA(isA<FichierEchangeInvalideException>()));
        expect(() => _decode(fonds: [_fond(u)]),
            throwsA(isA<FichierEchangeInvalideException>()));
      });
    }

    test('identifiants usuels acceptés (uuid v4, ids courts)', () {
      final f = _decode(
        modeles: [_modele('3f2b8c1e-9d4a-4f6b-8a7c-1e2d3c4b5a69')],
        scores: [_score('sc1')],
        fonds: [_fond('fd_1-A')],
      );
      expect(f.modeles.single.uuid, '3f2b8c1e-9d4a-4f6b-8a7c-1e2d3c4b5a69');
      expect(f.scores.single.uuid, 'sc1');
      expect(f.bodyCharts.single.uuid, 'fd_1-A');
    });

    test('un uuid qui n\'est pas une chaîne est refusé', () {
      expect(() => _decode(scores: [_score(42)]),
          throwsA(isA<FichierEchangeInvalideException>()));
      expect(() => _decode(scores: [_score(null)]),
          throwsA(isA<FichierEchangeInvalideException>()));
    });
  });

  group('extensions et images', () {
    test('seules les extensions d\'image sont admises, sinon .png', () {
      String ext(String e) => _decode(fonds: [_fond('f', extension: e)])
          .bodyCharts
          .single
          .extension;

      expect(ext('.png'), '.png');
      expect(ext('.JPG'), '.jpg');
      expect(ext('.jpeg'), '.jpeg');
      expect(ext('.webp'), '.webp');
      expect(ext('.gif'), '.gif');
      for (final mauvaise in [
        '.exe',
        '.bat',
        '.png:flux',
        '../x.png',
        r'..\x.png',
        '.png/../..',
        '',
        'png',
      ]) {
        expect(ext(mauvaise), '.png', reason: mauvaise);
      }
    });

    test('signatures d\'image reconnues', () {
      bool ok(List<int> o) => FondEchange.octetsSontUneImage(o);
      expect(ok([..._entetePng, 0, 0]), isTrue);
      expect(ok([0xFF, 0xD8, 0xFF, 0xE0, 0, 0]), isTrue);
      expect(ok('GIF89a'.codeUnits), isTrue);
      expect(ok('GIF87a'.codeUnits), isTrue);
      expect(ok([...'RIFF'.codeUnits, 1, 2, 3, 4, ...'WEBP'.codeUnits]), isTrue);

      expect(ok([]), isFalse);
      expect(ok([1, 2, 3, 4]), isFalse);
      expect(ok('MZ'.codeUnits), isFalse); // exécutable Windows
      expect(ok('<svg'.codeUnits), isFalse);
      expect(ok([...'RIFF'.codeUnits, 1, 2, 3, 4, ...'WAVE'.codeUnits]),
          isFalse);
    });

    test('imageReconnue lit seulement le début du base64', () {
      expect(FondEchange.fromJson(_fond('f')).imageReconnue, isTrue);
      expect(
          FondEchange.fromJson(_fond('f', image: base64Encode([1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12])))
              .imageReconnue,
          isFalse);
      expect(FondEchange.fromJson(_fond('f', image: '')).imageReconnue, isFalse);
      expect(FondEchange.fromJson(_fond('f', image: '!!!!!!!!!!!!!!!!!!'))
              .imageReconnue,
          isFalse);
    });

    test('image démesurée refusée', () {
      expect(
        () => FondEchange.fromJson(_fond('f',
            image: 'A' * (FichierEchangeBilan.maxCaracteresImage + 1))),
        throwsA(isA<FichierEchangeInvalideException>()),
      );
    });
  });

  group('limites du fichier', () {
    test('trop d\'éléments', () {
      final trop = FichierEchangeBilan.maxElementsParType + 1;
      expect(
        () => _decode(scores: [for (var i = 0; i < trop; i++) _score('s$i')]),
        throwsA(isA<FichierEchangeInvalideException>()),
      );
      expect(
        () => _decode(
            scores: [
              for (var i = 0; i < FichierEchangeBilan.maxElementsParType; i++)
                _score('s$i')
            ]).scores.length,
        returnsNormally,
      );
    });

    test('imbrication JSON trop profonde (sans dépasser la pile)', () {
      // Le JSON est construit à la main : un encodeur récursif ne tiendrait pas.
      final profond = '${'[' * 20000}1${']' * 20000}';
      expect(
        () => FichierEchangeBilan.decode(
            '{"formatVersion":1,"description":"x","extra":$profond}'),
        throwsA(isA<FichierEchangeInvalideException>()),
      );
    });

    test('fichier trop volumineux', () {
      final enorme = ' ' * (FichierEchangeBilan.maxCaracteres + 1);
      expect(() => FichierEchangeBilan.decode(enorme),
          throwsA(isA<FichierEchangeInvalideException>()));
    });

    test('score avec trop d\'éléments', () {
      Map<String, dynamic> def(int n) => {
            'version': 2,
            'elements': [
              for (var i = 0; i < n; i++)
                {'libelle': 'Texte $i', 'type': 'texte'},
            ],
          };
      const max = FichierEchangeBilan.maxSousChampsParScore;

      // Le garde-fou se déclenche seulement au-delà de la limite.
      expect(ScoreDefinition.fromJson(def(max + 1)).sousChamps, hasLength(max + 1));
      expect(
        () => ScoreEchange.fromJson(
            {'uuid': 's', 'nom': 'S', 'definition': def(max + 1)}),
        throwsA(isA<FichierEchangeInvalideException>()),
      );
      expect(
        ScoreEchange.fromJson({'uuid': 's', 'nom': 'S', 'definition': def(max)})
            .definition
            .sousChamps,
        hasLength(max),
      );
    });
  });

  group('formules', () {
    test('une formule trop longue est refusée sans exception', () {
      const moteur = FormulaEngine();
      final longue = '1+' * (longueurMaxFormule ~/ 2) + '1';
      expect(longue.length, greaterThan(longueurMaxFormule));
      final verdict = moteur.check(longue);
      expect(verdict.isValid, isFalse);
      expect(verdict.error!.kind, FormulaErrorKind.syntax);
      expect(verdict.error!.message, contains('trop longue'));

      expect(moteur.check('1+1').isValid, isTrue);
    });
  });

  group('chemins d\'écriture (MediaService)', () {
    test('cheminRelatifSur', () {
      for (final bon in [
        'body_charts/abc.png',
        'bilans/3f2b8c1e.enc',
        'avatars/u.enc',
        'a',
      ]) {
        expect(MediaService.cheminRelatifSur(bon), isTrue, reason: bon);
      }
      for (final mauvais in [
        '',
        '/etc/passwd',
        '../x.png',
        'body_charts/../../x.png',
        'body_charts/./x.png',
        'body_charts//x.png',
        r'body_charts\x.png',
        'body_charts/x.png:flux',
        'C:/x.png',
        'a\u0000b',
        'a/' * 600,
      ]) {
        expect(MediaService.cheminRelatifSur(mauvais), isFalse,
            reason: mauvais.replaceAll('\u0000', '\\0'));
      }
    });

    test('un nom de fichier venu d\'un fichier piégé n\'écrit nulle part',
        () async {
      final media = MediaService(EncryptionService());
      for (final base in ['../../evil', '../kapsuivi_db', 'a/../../b', r'..\x']) {
        await expectLater(
          media.saveUnencryptedBytes(
            Uint8List.fromList([1, 2, 3]),
            subDir: 'body_charts',
            fileBaseName: base,
            ext: '.png',
          ),
          throwsArgumentError,
          reason: base,
        );
      }
      // Même garde pour une extension piégée.
      await expectLater(
        media.saveUnencryptedBytes(
          Uint8List.fromList([1, 2, 3]),
          subDir: 'body_charts',
          fileBaseName: 'ok',
          ext: '/../../x',
        ),
        throwsArgumentError,
      );
    });

    test('un chemin douteux hérité d\'une base n\'est jamais supprimé',
        () async {
      final media = MediaService(EncryptionService());
      // Ne lève pas et ne touche à aucun fichier (avant tout accès disque).
      await media.deleteUnencrypted('../../x.png');
      await media.deleteUnencrypted('body_charts/../../x.png');
    });
  });

  group('import : images vérifiées avant toute écriture', () {
    late AppDatabase db;
    late EchangeBilanRepository repo;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      repo = EchangeBilanRepository(db, MediaService(EncryptionService()));
    });

    tearDown(() => db.close());

    test('un fond qui n\'est pas une image est refusé, rien n\'est importé',
        () async {
      final fichier = FichierEchangeBilan(
        scores: [
          ScoreEchange(
              uuid: 'sc1', nom: 'Score', definition: ScoreDefinition.empty),
        ],
        bodyCharts: [
          FondEchange(
            uuid: 'fd1',
            nom: 'Faux',
            origine: 'importe',
            imageBase64: base64Encode(List<int>.filled(32, 7)),
          ),
        ],
      );
      final analyse = await repo.analyser(fichier);

      await expectLater(
        repo.appliquerImport(analyse,
            selection: {'sc1', 'fd1'}, choix: const {}),
        throwsA(isA<FichierEchangeInvalideException>()),
      );
      expect(await db.select(db.scores).get(), isEmpty);
      expect(await db.select(db.fondsBodyChart).get(), isEmpty);
    });
  });
}
