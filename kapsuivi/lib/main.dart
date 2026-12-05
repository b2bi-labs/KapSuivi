import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/database/app_database.dart';
import 'core/router/app_router.dart';
import 'core/orthographe/orthographe_provider.dart';
import 'core/security/encryption_service.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_mode_provider.dart';
import 'package:path_provider/path_provider.dart';
import 'core/utils/media_service.dart';
import 'core/utils/touches_mortes_android.dart';
import 'features/auth/presentation/providers/auth_provider.dart';
import 'features/sauvegarde/data/export_service.dart';
import 'features/sauvegarde/data/restauration_service.dart';
import 'features/sauvegarde/presentation/confirmation_restauration.dart';
import 'features/sauvegarde/presentation/operation_sauvegarde.dart';
import 'features/auth/presentation/screens/donnees_illisibles_app.dart';
import 'core/widgets/contournement_axtree.dart';
import 'core/widgets/mode_immersif_android.dart';
import 'features/auth/presentation/widgets/verrouillage_superpose.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Touches mortes (^, ¨) du clavier physique Android.
  installerTouchesMortesAndroid();

  // Médias déchiffrés laissés en clair par un arrêt brutal (vidéo).
  await MediaService.nettoyerTemporairesDechiffres();

  // Instantané en clair de la base laissé par un export interrompu.
  try {
    await ExportService.nettoyerInstantanes(
      ExportService.dossierTemporaireParDefaut(await getTemporaryDirectory()),
    );
  } catch (_) {}

  final encryption = EncryptionService();

  // Restauration interrompue ou en attente : état rétabli AVANT d'ouvrir la base
  // (spec sauvegarde-restauration, design §7 et §14.3). `confirmationRequise`
  // est traité par l'écran de confirmation (tâche T12) ; les `bak_*` sont
  // conservés tant que l'utilisateur n'a pas décidé.
  var lancement = LancementRestauration.aucune;
  try {
    lancement = await RestaurationService(
      racineSupport: await getApplicationSupportDirectory(),
      schemaVersionCourant: AppDatabase.versionSchema,
    ).reprendreAuLancement();
  } catch (_) {}

  // La base ne s'ouvre PAS ici : sa clé n'existe qu'après la saisie du PIN
  // (enveloppe de la clé, spec securite-cles). Seul contrôle avant : une base
  // chiffrée présente sans enveloppe de clé (ou un coffre en erreur) est
  // illisible. On ne crée aucune clé et on ne touche à rien (une clé neuve
  // rendrait la base définitivement illisible).
  bool cleAbsente;
  try {
    cleAbsente = await baseDeDonneesExiste() && !await encryption.hasEnveloppe();
  } catch (_) {
    cleAbsente = true;
  }
  if (cleAbsente) {
    runApp(DonneesIllisiblesApp(dossierDonnees: await _dossierDonnees()));
    return;
  }
  // Thème enregistré, lu avant le premier affichage (évite un flash de thème).
  final themeInitial = await const ThemeModeStore().charger();
  // Réglage de la correction orthographique, lu avant le premier champ de saisie.
  final orthographeInitiale = await const OrthographeStore().charger();

  runApp(
    ProviderScope(
      overrides: [
        // Même instance que celle de main : elle garde la clé en mémoire.
        encryptionServiceProvider.overrideWithValue(encryption),
        themeModeProvider.overrideWith((_) => ThemeModeNotifier(themeInitial)),
        orthographeActiveProvider
            .overrideWith((_) => OrthographeNotifier(orthographeInitiale)),
        // Restauration réussie en attente de décision : écran bloquant.
        restaurationEnAttenteProvider.overrideWith(
          (_) => lancement == LancementRestauration.confirmationRequise,
        ),
      ],
      // Plein écran immersif sur Android (barres système masquées).
      child: const ModeImmersifAndroid(child: KapSuiviApp()),
    ),
  );
}

Future<String?> _dossierDonnees() async {
  try {
    return (await getApplicationSupportDirectory()).path;
  } catch (_) {
    return null;
  }
}

class KapSuiviApp extends ConsumerWidget {
  const KapSuiviApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Clé inutilisable ou base illisible découverte au déverrouillage : écran
    // de récupération (rien n'a été modifié ni supprimé).
    final erreur = ref.watch(erreurDemarrageProvider);
    if (erreur != null) {
      return DonneesIllisiblesApp(
        baseIllisible: erreur.baseIllisible,
        detail: erreur.detail,
        dossierDonnees: erreur.dossierDonnees,
      );
    }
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
      builder: (context, child) => ContournementAxTree(
        child: VerrouillageSuperpose(
          child: ConfirmationRestaurationSuperposee(child: child),
        ),
      ),
      ),
    );
  }
}
