import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/screens/pin_setup_screen.dart';
import '../../features/auth/presentation/screens/lock_screen.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/shell/presentation/app_shell.dart';
import '../../features/bilan/presentation/screens/base_bilan_screen.dart';
import '../../features/bilan/presentation/screens/bilan_detail_screen.dart';
import '../../features/bilan/presentation/screens/score_detail_screen.dart';
import '../../features/bilan/presentation/screens/template_detail_screen.dart';
import '../../features/documents/presentation/screens/documents_screen.dart';
import '../../features/patients/presentation/screens/patients_screen.dart';
import '../../features/patients/presentation/screens/patient_detail_screen.dart';
import '../../features/traitements/presentation/screens/traitement_detail_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../../features/settings/presentation/screens/tags_bilan_settings_screen.dart';
import '../../features/settings/presentation/screens/tags_settings_screen.dart';
import '../../features/settings/presentation/screens/praticien_settings_screen.dart';

// Routes nommées
class AppRoutes {
  static const pinSetup = '/pin-setup';
  static const lock = '/lock';
  static const patients = '/patients';
  static const patientDetail = '/patients/:id';
  static const baseBilan = '/base-bilan';
  static const documents = '/documents';
  static const settings = '/settings';
}

final routerProvider = Provider<GoRouter>((ref) {
  final authNotifier = ref.watch(authNotifierProvider.notifier);

  return GoRouter(
    initialLocation: AppRoutes.lock,
    refreshListenable: authNotifier,
    redirect: (context, state) async {
      final authState = ref.read(authNotifierProvider);
      final hasPinSet = await ref.read(hasPinSetProvider.future);

      // Premier lancement : configurer le PIN
      if (!hasPinSet) {
        return AppRoutes.pinSetup;
      }

      // Non authentifié → écran de verrouillage
      if (!authState.isAuthenticated) {
        if (state.matchedLocation == AppRoutes.pinSetup) return null;
        // Session déjà ouverte puis verrouillée : on reste sur l'écran courant
        // (le verrouillage s'affiche par-dessus, voir VerrouillageSuperpose),
        // pour ne pas perdre les saisies en cours.
        if (authState.sessionOuverte) return null;
        return AppRoutes.lock;
      }

      // Authentifié sur lock/setup → patients
      if (state.matchedLocation == AppRoutes.lock ||
          state.matchedLocation == AppRoutes.pinSetup) {
        return AppRoutes.patients;
      }

      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.pinSetup,
        builder: (context, state) => const PinSetupScreen(),
      ),
      GoRoute(
        path: AppRoutes.lock,
        builder: (context, state) => const LockScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => AppShell(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.patients,
            builder: (context, state) => const PatientsScreen(),
            routes: [
              GoRoute(
                path: ':id',
                builder: (context, state) => PatientDetailScreen(
                  patientId: state.pathParameters['id']!,
                ),
              ),
            ],
          ),
          GoRoute(
            path: AppRoutes.documents,
            builder: (context, state) => const DocumentsScreen(),
          ),
          GoRoute(
            path: AppRoutes.baseBilan,
            builder: (context, state) => const BaseBilanScreen(),
          ),
          GoRoute(
            path: AppRoutes.settings,
            builder: (context, state) => const SettingsScreen(),
            routes: [
              GoRoute(
                path: 'tags',
                builder: (context, state) => const TagsSettingsScreen(),
              ),
              GoRoute(
                path: 'tags-bilan',
                builder: (context, state) => const TagsBilanSettingsScreen(),
              ),
              GoRoute(
                path: 'praticien',
                builder: (context, state) =>
                    const PraticienSettingsScreen(),
              ),
            ],
          ),
        ],
      ),
      // Détail score HORS du ShellRoute → plein écran, rail masqué
      GoRoute(
        path: '/base-bilan/scores/:uuid',
        builder: (context, state) => ScoreDetailScreen(
          scoreUuid: state.pathParameters['uuid']!,
        ),
      ),
      // Éditeur de modèle de bilan HORS du ShellRoute → plein écran, rail masqué
      GoRoute(
        path: '/base-bilan/modeles/:uuid',
        builder: (context, state) => TemplateDetailScreen(
          templateUuid: state.pathParameters['uuid']!,
        ),
      ),
      // Détail traitement HORS du ShellRoute → plein écran, rail masqué
      GoRoute(
        path: '/patients/:id/traitements/:traitementId',
        builder: (context, state) => TraitementDetailScreen(
          traitementId: state.pathParameters['traitementId']!,
          patientId: state.pathParameters['id']!,
        ),
      ),
      // Réalisation d'un bilan HORS du ShellRoute → plein écran, rail masqué
      GoRoute(
        path: '/patients/:id/traitements/:traitementId/bilans/:bilanUuid',
        builder: (context, state) => BilanDetailScreen(
          patientId: state.pathParameters['id']!,
          traitementId: state.pathParameters['traitementId']!,
          bilanUuid: state.pathParameters['bilanUuid']!,
        ),
      ),
    ],
  );
});
