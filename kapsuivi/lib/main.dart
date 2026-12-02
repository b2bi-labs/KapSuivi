import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/database/app_database.dart';
import 'core/router/app_router.dart';
import 'core/security/encryption_service.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_mode_provider.dart';
import 'core/utils/media_service.dart';
import 'core/utils/touches_mortes_android.dart';
import 'features/auth/presentation/providers/auth_provider.dart';
import 'features/auth/presentation/screens/donnees_illisibles_app.dart';
import 'core/widgets/mode_immersif_android.dart';
import 'features/auth/presentation/widgets/verrouillage_superpose.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Touches mortes (^, ¨) du clavier physique Android.
  installerTouchesMortesAndroid();

  // Médias déchiffrés laissés en clair par un arrêt brutal (vidéo).
  await MediaService.nettoyerTemporairesDechiffres();

  // Initialise la base de données avant de lancer l'app
  final encryption = EncryptionService();
  final AppDatabase db;
  try {
    db = await openAppDatabase(encryption);
  } on CleDonneesAbsenteException {
    // Base présente mais clé introuvable : on ne crée aucune clé et on ne
    // touche à rien (une clé neuve rendrait la base définitivement illisible).
    runApp(const DonneesIllisiblesApp());
    return;
  }

  // Thème enregistré, lu avant le premier affichage (évite un flash de thème).
  final themeInitial = await const ThemeModeStore().charger();

  runApp(
    ProviderScope(
      overrides: [
        // Injecte la DB dans le provider global
        appDatabaseProvider.overrideWithValue(db),
        themeModeProvider.overrideWith((_) => ThemeModeNotifier(themeInitial)),
      ],
      // Plein écran immersif sur Android (barres système masquées).
      child: const ModeImmersifAndroid(child: KapSuiviApp()),
    ),
  );
}

class KapSuiviApp extends ConsumerWidget {
  const KapSuiviApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final themeMode = ref.watch(themeModeProvider);

    // Toute interaction (toucher, molette, survol souris) repousse le
    // verrouillage d'inactivité ; les touches physiques sont captées par
    // AuthNotifier. L'appel est limité en fréquence côté AuthNotifier.
    void activite() => ref.read(authNotifierProvider.notifier).updateActivity();

    return Listener(
      onPointerDown: (_) => activite(),
      onPointerSignal: (_) => activite(),
      onPointerHover: (_) => activite(),
      child: MaterialApp.router(
        title: 'KapSuivi',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('fr'),
        Locale('en'),
      ],
      locale: const Locale('fr'),
      routerConfig: router,
      // Verrouillage affiché par-dessus l'écran courant (saisies conservées).
      builder: (context, child) => VerrouillageSuperpose(child: child),
      ),
    );
  }
}
