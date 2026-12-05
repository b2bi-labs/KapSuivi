// Images extraites d'une vidéo (Android) : lecteur, navigation image par image,
// captures retirables, maximum, mémoire de la dernière vidéo par patient.
// Le lecteur et le canal natif sont simulés.
import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/core/utils/video_android.dart';
import 'package:kapsuivi/core/widgets/instantanes_video.dart';
import 'package:kapsuivi/core/widgets/recadrage_image.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

/// Lecteur simulé : vidéo de 10 s, position = dernière position demandée.
class _LecteurFaux extends VideoPlayerPlatform with MockPlatformInterfaceMixin {
  final List<Duration> sauts = [];
  Duration position = Duration.zero;
  bool lecture = false;
  bool illisible = false;

  @override
  Future<void> init() async {}

  @override
  Future<void> dispose(int playerId) async {}

  @override
  Future<int?> create(DataSource dataSource) async => 1;

  @override
  Future<int?> createWithOptions(VideoCreationOptions options) async => 1;

  @override
  Stream<VideoEvent> videoEventsFor(int playerId) {
    if (illisible) {
      return Stream<VideoEvent>.error(PlatformException(code: 'VideoError', message: 'illisible'));
    }
    return Stream.value(VideoEvent(
      eventType: VideoEventType.initialized,
      duration: const Duration(seconds: 10),
      size: const Size(640, 480),
    ));
  }

  @override
  Future<void> setLooping(int playerId, bool looping) async {}

  @override
  Future<void> play(int playerId) async => lecture = true;

  @override
  Future<void> pause(int playerId) async => lecture = false;

  @override
  Future<void> setVolume(int playerId, double volume) async {}

  @override
  Future<void> seekTo(int playerId, Duration p) async {
    sauts.add(p);
    position = p;
  }

  @override
  Future<void> setPlaybackSpeed(int playerId, double speed) async {}

  @override
  Future<Duration> getPosition(int playerId) async => position;

  @override
  Widget buildView(int playerId) => const SizedBox.expand();

  @override
  Widget buildViewWithOptions(VideoViewOptions options) =>
      const SizedBox.expand();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _LecteurFaux lecteur;
  late List<MethodCall> appelsNatifs;
  late String prochaineVideo;
  late Uint8List png;

  setUp(() {
    lecteur = _LecteurFaux();
    VideoPlayerPlatform.instance = lecteur;
    appelsNatifs = [];
    prochaineVideo = 'content://media/picker/nouvelle';
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('fr.kapsuivi/video'),
            (call) async {
      appelsNatifs.add(call);
      return switch (call.method) {
        'choisir' => prochaineVideo,
        'instantane' => png,
        _ => null,
      };
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('fr.kapsuivi/video'), null);
  });

  /// PNG valide (les vignettes décodent l'image reçue du canal).
  Future<Uint8List> creerPng(WidgetTester tester) async {
    return (await tester.runAsync(() async {
      final enregistreur = ui.PictureRecorder();
      Canvas(enregistreur).drawRect(
          const Rect.fromLTWH(0, 0, 8, 8), Paint()..color = Colors.teal);
      final image = await enregistreur.endRecording().toImage(8, 8);
      final donnees = await image.toByteData(format: ui.ImageByteFormat.png);
      return donnees!.buffer.asUint8List();
    }))!;
  }

  Future<void> monter(
    WidgetTester tester, {
    int max = 4,
    ValueChanged<List<ImageChoisie>?>? surResultat,
    ValueChanged<String>? surVideo,
  }) async {
    png = await creerPng(tester);
    tester.view.physicalSize = const Size(1000, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => Center(
            child: FilledButton(
              onPressed: () async {
                final r = await Navigator.of(context)
                    .push<List<ImageChoisie>>(MaterialPageRoute(
                  builder: (_) => Scaffold(
                    body: InstantanesVideo(
                      uriInitial: 'content://media/picker/premiere',
                      max: max,
                      onVideoChoisie: surVideo,
                    ),
                  ),
                ));
                surResultat?.call(r);
              },
              child: const Text('ouvrir'),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('ouvrir'));
    await tester.pumpAndSettle();
  }

  Future<void> toucher(WidgetTester tester, String texte) async {
    await tester.tap(find.text(texte));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pumpAndSettle();
  }

  testWidgets('capture, retrait d\'une image, terminer', (tester) async {
    List<ImageChoisie>? resultat;
    await monter(tester, surResultat: (r) => resultat = r);

    expect(find.text('Terminer'), findsOneWidget);
    expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Terminer'))
        .onPressed, isNull);

    // Avance d'une seconde puis capture : la position demandée au canal natif
    // est celle du lecteur.
    await toucher(tester, '+1 s');
    expect(lecteur.sauts.last, const Duration(seconds: 1));
    await toucher(tester, 'Capturer cette image');
    final appel = appelsNatifs.singleWhere((c) => c.method == 'instantane');
    expect(appel.arguments['uri'], 'content://media/picker/premiere');
    expect(appel.arguments['positionUs'], 1000000);
    expect(appel.arguments['maxCote'], 1600);
    expect(find.text('Terminer (1)'), findsOneWidget);

    // Deuxième image puis retrait de la première.
    await toucher(tester, '+1 image');
    await toucher(tester, 'Capturer cette image');
    expect(find.text('Terminer (2)'), findsOneWidget);
    await tester.tap(find.byTooltip('Retirer cette image').first);
    await tester.pumpAndSettle();
    expect(find.text('Terminer (1)'), findsOneWidget);

    await toucher(tester, 'Terminer (1)');
    expect(resultat, hasLength(1));
    expect(resultat!.single.ext, 'jpg');
    expect(resultat!.single.octets, png);
  });

  testWidgets('navigation : bornée à la durée de la vidéo', (tester) async {
    await monter(tester);
    await toucher(tester, '−1 s'); // avant le début : reste à 0
    expect(lecteur.sauts.last, Duration.zero);
    for (var i = 0; i < 11; i++) {
      await toucher(tester, '+1 s');
    }
    expect(lecteur.sauts.last, const Duration(seconds: 10)); // durée totale
    await toucher(tester, '−1 image');
    expect(lecteur.sauts.last, const Duration(milliseconds: 9967));
  });

  testWidgets('maximum atteint : la capture est bloquée', (tester) async {
    await monter(tester, max: 2);
    await toucher(tester, 'Capturer cette image');
    await toucher(tester, 'Capturer cette image');
    expect(find.text('Maximum atteint (2)'), findsOneWidget);
    expect(
        tester
            .widget<OutlinedButton>(find.ancestor(
                of: find.text('Maximum atteint (2)'),
                matching: find.byType(OutlinedButton)))
            .onPressed,
        isNull);
    expect(appelsNatifs.where((c) => c.method == 'instantane'), hasLength(2));
  });

  testWidgets('changer de vidéo : mémorisée, les captures sont gardées',
      (tester) async {
    String? memorisee;
    await monter(tester, surVideo: (u) => memorisee = u);
    await toucher(tester, 'Capturer cette image');
    await tester.tap(find.text('Changer de vidéo'));
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pumpAndSettle();
    expect(memorisee, 'content://media/picker/nouvelle');
    expect(find.text('Terminer (1)'), findsOneWidget);
    await toucher(tester, 'Capturer cette image');
    final dernier =
        appelsNatifs.where((c) => c.method == 'instantane').last;
    expect(dernier.arguments['uri'], 'content://media/picker/nouvelle');
    expect(find.text('Terminer (2)'), findsOneWidget);
  });

  testWidgets('vidéo illisible : message et choix d\'une autre vidéo',
      (tester) async {
    lecteur.illisible = true;
    await monter(tester);
    expect(find.textContaining('illisible'), findsOneWidget);
    expect(find.text('Capturer cette image'), findsOneWidget);
    expect(
        tester
            .widget<OutlinedButton>(find.ancestor(
                of: find.text('Capturer cette image'),
                matching: find.byType(OutlinedButton)))
            .onPressed,
        isNull);
    expect(find.text('Changer de vidéo'), findsOneWidget);
  });

  group('mémoire de la dernière vidéo (patient courant)', () {
    Future<ProviderContainer> ouvrir(
        WidgetTester tester, String patient) async {
      late ProviderContainer conteneur;
      await tester.pumpWidget(UncontrolledProviderScope(
        container: conteneur = ProviderContainer(),
        child: MaterialApp(
          home: Consumer(
            builder: (context, ref, _) => FilledButton(
              onPressed: () =>
                  choisirInstantanesVideo(context, ref, patientUuid: patient, max: 2),
              child: const Text('go'),
            ),
          ),
        ),
      ));
      return conteneur;
    }

    testWidgets('première fois : sélecteur, puis reprise automatique',
        (tester) async {
      png = await creerPng(tester);
      tester.view.physicalSize = const Size(1000, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final conteneur = await ouvrir(tester, 'p1');
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();
      expect(appelsNatifs.where((c) => c.method == 'choisir'), hasLength(1));
      expect(conteneur.read(derniereVideoProvider),
          (patientUuid: 'p1', uri: prochaineVideo));
      expect(find.text('Depuis une vidéo'), findsOneWidget);

      // Fermeture puis réouverture : plus de sélecteur, la vidéo est reprise.
      await tester.tap(find.byTooltip('Fermer'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();
      expect(appelsNatifs.where((c) => c.method == 'choisir'), hasLength(1));
      expect(find.text('Depuis une vidéo'), findsOneWidget);
    });

    testWidgets('autre patient : la vidéo mémorisée n\'est pas reprise',
        (tester) async {
      png = await creerPng(tester);
      tester.view.physicalSize = const Size(1000, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final conteneur = await ouvrir(tester, 'p2');
      conteneur.read(derniereVideoProvider.notifier).state =
          (patientUuid: 'p1', uri: 'content://media/picker/ancienne');
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();
      expect(appelsNatifs.where((c) => c.method == 'choisir'), hasLength(1));
      expect(conteneur.read(derniereVideoProvider),
          (patientUuid: 'p2', uri: prochaineVideo));
    });

    testWidgets('sélecteur annulé : rien n\'est mémorisé ni ouvert',
        (tester) async {
      png = await creerPng(tester);
      prochaineVideo = '';
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(const MethodChannel('fr.kapsuivi/video'),
              (call) async => null);
      final conteneur = await ouvrir(tester, 'p1');
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();
      expect(conteneur.read(derniereVideoProvider), isNull);
      expect(find.text('Depuis une vidéo'), findsNothing);
    });
  });
}
