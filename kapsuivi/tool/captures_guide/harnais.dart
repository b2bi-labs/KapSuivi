// Harnais des captures d'écran du guide d'utilisation (docs/).
//
// Monte la vraie application (écrans, routes, thème clair) dans un test de
// widgets, sur une base SQLite en mémoire remplie de données fictives, puis
// écrit l'image de l'écran dans docs/assets/captures/.
//
// Rien ne touche aux données réelles : aucune base chiffrée, aucun coffre.
import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kapsuivi/core/database/app_database.dart';
import 'package:kapsuivi/core/orthographe/orthographe_provider.dart';
import 'package:kapsuivi/core/theme/app_theme.dart';
import 'package:kapsuivi/core/theme/theme_mode_provider.dart';
import 'package:kapsuivi/features/bilan/presentation/screens/base_bilan_screen.dart';
import 'package:kapsuivi/features/bilan/presentation/screens/bilan_detail_screen.dart';
import 'package:kapsuivi/features/bilan/presentation/screens/score_detail_screen.dart';
import 'package:kapsuivi/features/bilan/presentation/screens/template_detail_screen.dart';
import 'package:kapsuivi/features/documents/presentation/screens/documents_screen.dart';
import 'package:kapsuivi/features/patients/presentation/screens/patient_detail_screen.dart';
import 'package:kapsuivi/features/patients/presentation/screens/patients_screen.dart';
import 'package:kapsuivi/features/settings/presentation/screens/praticien_settings_screen.dart';
import 'package:kapsuivi/features/settings/presentation/screens/settings_screen.dart';
import 'package:kapsuivi/features/settings/presentation/screens/tags_bilan_settings_screen.dart';
import 'package:kapsuivi/features/settings/presentation/screens/tags_settings_screen.dart';
import 'package:kapsuivi/features/shell/presentation/app_shell.dart';
import 'package:kapsuivi/features/traitements/presentation/screens/traitement_detail_screen.dart';

/// Taille des captures : tablette en paysage (pixels logiques).
const Size tailleTablette = Size(1280, 800);

/// Dossier de sortie, relatif à `kapsuivi/` (dossier de travail de `flutter test`).
const String dossierSortie = '../docs/assets/captures';

/// Dossier Application Support factice (fonds de body chart, médias).
late Directory dossierSupport;

final GlobalKey _cleCapture = GlobalKey(debugLabel: 'capture');

/// À appeler une fois (setUpAll) : polices, dossier factice, canaux de la plateforme.
Future<void> preparerPlateforme() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  dossierSupport = Directory.systemTemp.createTempSync('kapsuivi_captures_');
  // path_provider : tout pointe vers le dossier factice.
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(
    const MethodChannel('plugins.flutter.io/path_provider'),
    (call) async => dossierSupport.path,
  );
  await _chargerPolices();
  // Pas de cadre de focus « clavier » sur les captures.
  FocusManager.instance.highlightStrategy = FocusHighlightStrategy.alwaysTouch;
  FlutterSecureStorage.setMockInitialValues({});
  // Biométrie disponible (tablette Android) : l'interrupteur des Paramètres est actif.
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(
    const MethodChannel('plugins.flutter.io/local_auth'),
    (call) async {
      switch (call.method) {
        case 'getAvailableBiometrics':
          return ['fingerprint'];
        case 'isDeviceSupported':
        case 'deviceSupportsBiometrics':
          return true;
        default:
          return null;
      }
    },
  );
  Directory(dossierSortie).createSync(recursive: true);
}

Future<void> _chargerPolices() async {
  Future<ByteData> octets(String chemin) async =>
      ByteData.sublistView(await File(chemin).readAsBytes());

  // Roboto : police du thème Material sur Android (celle du guide).
  final roboto = FontLoader('Roboto')
    ..addFont(octets('assets/fonts/Roboto-Regular.ttf'))
    ..addFont(octets('assets/fonts/Roboto-Bold.ttf'))
    ..addFont(octets('assets/fonts/Roboto-Italic.ttf'))
    ..addFont(octets('assets/fonts/Roboto-BoldItalic.ttf'));
  await roboto.load();

  // Symboles absents de Roboto (flèches) : police de repli du système.
  final segoe = File('C:/Windows/Fonts/segoeui.ttf');
  if (segoe.existsSync()) {
    final f = FontLoader('SegoeUI')..addFont(octets(segoe.path));
    await f.load();
  }

  // Police à chasse fixe (identifiants q1, r1 et formules des scores).
  final consola = File('C:/Windows/Fonts/consola.ttf');
  if (consola.existsSync()) {
    final f = FontLoader('monospace')..addFont(octets(consola.path));
    await f.load();
  }

  // Icônes Material : police du SDK Flutter (le test ne la charge pas seul).
  final racine = Platform.environment['FLUTTER_ROOT'];
  if (racine != null) {
    final icones = File(
        '$racine/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
    if (icones.existsSync()) {
      final f = FontLoader('MaterialIcons')
        ..addFont(octets(icones.path));
      await f.load();
    }
  }
}

/// Application montée pour une capture.
class AppCapture {
  AppCapture(this.tester, this.db, this.routeur);
  final WidgetTester tester;
  final AppDatabase db;
  final GoRouter routeur;

  /// Laisse les opérations de base (asynchrones réelles) se terminer.
  Future<void> attendre([int ms = 400]) async {
    await tester.runAsync(() => Future<void>.delayed(Duration(milliseconds: ms)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  }

  /// Ouvre un modal (ou tout écran) à partir du contexte de la page courante.
  Future<void> ouvrir(void Function(BuildContext contexte) action) async {
    action(tester.element(find.byType(Scaffold).first));
    await tester.pump();
    await attendre();
    await tester.pumpAndSettle();
  }

  Future<void> aller(String chemin) async {
    routeur.go(chemin);
    await tester.pump();
    await attendre();
    await tester.pumpAndSettle();
  }

  /// Touche le premier élément portant ce texte.
  Future<void> toucherTexte(String texte) => toucher(find.text(texte));

  /// Fait défiler la première liste de l'écran jusqu'à rendre l'élément visible.
  Future<void> montrer(Finder f) async {
    for (var i = 0; i < 12 && f.evaluate().isEmpty; i++) {
      await tester.drag(find.byType(ListView).first, const Offset(0, -300));
      await tester.pumpAndSettle();
    }
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
  }

  Future<void> toucher(Finder f) async {
    // Souris (comme sous Windows) : pas de poignée de sélection de texte.
    await tester.tap(f.first, kind: PointerDeviceKind.mouse);
    await tester.pump();
    await attendre(300);
    await tester.pumpAndSettle();
  }

  /// Laisse les fichiers lus et les images décodées (opérations asynchrones
  /// réelles) arriver avant la capture.
  Future<void> _preparer() async {
    for (var i = 0; i < 8; i++) {
      await tester.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 200));
        for (final e in find.byType(Image).evaluate().toList()) {
          try {
            await precacheImage((e.widget as Image).image, e);
          } catch (_) {}
        }
      });
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();
  }

  Future<ui.Image?> _image(double ratio) async {
    final limite =
        tester.renderObject<RenderRepaintBoundary>(find.byKey(_cleCapture));
    return tester.runAsync(() => limite.toImage(pixelRatio: ratio));
  }

  /// Écrit l'image de l'écran courant dans `docs/assets/captures/<nom>.png`.
  Future<void> capturer(String nom, {String dossier = dossierSortie}) async {
    FocusManager.instance.primaryFocus?.unfocus();
    await _preparer();
    final image = await _image(1);
    final donnees = await tester.runAsync(
        () => image!.toByteData(format: ui.ImageByteFormat.png));
    File('$dossier/$nom.png')
        .writeAsBytesSync(donnees!.buffer.asUint8List());
  }

  /// Écrit une partie de l'écran (ex. un champ, une fenêtre de saisie), sans
  /// changer le focus, à 2 pixels par pixel logique.
  Future<void> capturerRegion(String nom, Rect zone,
      {String dossier = dossierSortie}) async {
    await _preparer();
    const ratio = 2.0;
    final image = (await _image(ratio))!;
    final ecran = Offset.zero & Size(image.width / ratio, image.height / ratio);
    final z = zone.intersect(ecran);
    final octets = await tester.runAsync(() async {
      final enregistreur = ui.PictureRecorder();
      final toile = Canvas(enregistreur);
      toile.drawImageRect(
        image,
        Rect.fromLTWH(z.left * ratio, z.top * ratio, z.width * ratio,
            z.height * ratio),
        Rect.fromLTWH(0, 0, z.width * ratio, z.height * ratio),
        Paint(),
      );
      final rognee = await enregistreur
          .endRecording()
          .toImage((z.width * ratio).round(), (z.height * ratio).round());
      final donnees = await rognee.toByteData(format: ui.ImageByteFormat.png);
      return donnees!.buffer.asUint8List();
    });
    File('$dossier/$nom.png').writeAsBytesSync(octets!);
  }
}
/// Monte l'application sur [chemin], avec la base [db] déjà remplie.
Future<AppCapture> monter(
  WidgetTester tester,
  AppDatabase db, {
  String chemin = '/patients',
}) async {
  tester.view.physicalSize = tailleTablette;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  // Les tests dessinent les ombres en traits noirs : on les rétablit.
  debugDisableShadows = false;
  addTearDown(() => debugDisableShadows = true);

  final routeur = GoRouter(
    initialLocation: chemin,
    routes: [
      ShellRoute(
        builder: (context, state, child) => AppShell(child: child),
        routes: [
          GoRoute(
            path: '/patients',
            builder: (_, __) => const PatientsScreen(),
            routes: [
              GoRoute(
                path: ':id',
                builder: (_, state) => PatientDetailScreen(
                    patientId: state.pathParameters['id']!),
              ),
            ],
          ),
          GoRoute(path: '/documents', builder: (_, __) => const DocumentsScreen()),
          GoRoute(path: '/base-bilan', builder: (_, __) => const BaseBilanScreen()),
          GoRoute(
            path: '/settings',
            builder: (_, __) => const SettingsScreen(),
            routes: [
              GoRoute(path: 'tags', builder: (_, __) => const TagsSettingsScreen()),
              GoRoute(
                  path: 'tags-bilan',
                  builder: (_, __) => const TagsBilanSettingsScreen()),
              GoRoute(
                  path: 'praticien',
                  builder: (_, __) => const PraticienSettingsScreen()),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/base-bilan/scores/:uuid',
        builder: (_, s) => ScoreDetailScreen(scoreUuid: s.pathParameters['uuid']!),
      ),
      GoRoute(
        path: '/base-bilan/modeles/:uuid',
        builder: (_, s) =>
            TemplateDetailScreen(templateUuid: s.pathParameters['uuid']!),
      ),
      GoRoute(
        path: '/patients/:id/traitements/:traitementId',
        builder: (_, s) => TraitementDetailScreen(
          traitementId: s.pathParameters['traitementId']!,
          patientId: s.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: '/patients/:id/traitements/:traitementId/bilans/:bilanUuid',
        builder: (_, s) => BilanDetailScreen(
          patientId: s.pathParameters['id']!,
          traitementId: s.pathParameters['traitementId']!,
          bilanUuid: s.pathParameters['bilanUuid']!,
        ),
      ),
    ],
  );

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        themeModeProvider.overrideWith((_) => ThemeModeNotifier(ThemeMode.light)),
        // Pas de correcteur natif dans les captures.
        orthographeActiveProvider.overrideWith((_) => OrthographeNotifier(false)),
      ],
      child: RepaintBoundary(
        key: _cleCapture,
        child: MaterialApp.router(
          debugShowCheckedModeBanner: false,
          theme: themeCapture(),
          themeMode: ThemeMode.light,
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [Locale('fr')],
          locale: const Locale('fr'),
          routerConfig: routeur,
        ),
      ),
    ),
  );
  final app = AppCapture(tester, db, routeur);
  await app.attendre();
  await tester.pumpAndSettle();
  return app;
}

/// Base SQLite en mémoire (jamais le fichier chiffré de l'application).
AppDatabase nouvelleBase() => AppDatabase(NativeDatabase.memory());

/// Écrit des octets (ex. image de test) dans le dossier factice.
Future<void> ecrireFichier(String relatif, Uint8List octets) async {
  final f = File('${dossierSupport.path}/$relatif');
  f.parent.createSync(recursive: true);
  f.writeAsBytesSync(octets);
}

/// Monte un écran seul (sans routeur ni rail), par exemple le verrouillage.
Future<AppCapture> monterEcran(
  WidgetTester tester,
  AppDatabase db,
  Widget ecran,
) async {
  tester.view.physicalSize = tailleTablette;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  // Les tests dessinent les ombres en traits noirs : on les rétablit.
  debugDisableShadows = false;
  addTearDown(() => debugDisableShadows = true);
  final routeur = GoRouter(
    routes: [GoRoute(path: '/', builder: (_, __) => ecran)],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        themeModeProvider.overrideWith((_) => ThemeModeNotifier(ThemeMode.light)),
        orthographeActiveProvider.overrideWith((_) => OrthographeNotifier(false)),
      ],
      child: RepaintBoundary(
        key: _cleCapture,
        child: MaterialApp.router(
          debugShowCheckedModeBanner: false,
          theme: themeCapture(),
          themeMode: ThemeMode.light,
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [Locale('fr')],
          locale: const Locale('fr'),
          routerConfig: routeur,
        ),
      ),
    ),
  );
  final app = AppCapture(tester, db, routeur);
  await app.attendre();
  await tester.pumpAndSettle();
  return app;
}
/// Thème clair de l'application, avec Roboto partout. Sur une tablette Android,
/// la police par défaut du système est Roboto ; dans un test, elle serait
/// remplacée par la police d'essai (blocs pleins).
ThemeData themeCapture() {
  final base = AppTheme.light;
  const repli = ['SegoeUI'];
  TextTheme police(TextTheme t) =>
      t.apply(fontFamily: 'Roboto', fontFamilyFallback: repli);
  return base.copyWith(
    textTheme: police(base.textTheme),
    primaryTextTheme: police(base.primaryTextTheme),
    // La puce de l'application impose son propre style de libellé, sans police.
    chipTheme: base.chipTheme.copyWith(
      labelStyle: base.chipTheme.labelStyle
          ?.copyWith(fontFamily: 'Roboto', fontFamilyFallback: repli),
    ),
  );
}