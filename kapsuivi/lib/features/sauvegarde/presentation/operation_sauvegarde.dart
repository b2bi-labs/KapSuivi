import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../../core/database/app_database.dart';
import '../../../core/security/encryption_service.dart';
import '../../../core/security/gestionnaire_cles.dart';
import '../../../core/utils/enregistrement_fichier.dart';
import '../../settings/data/repositories/praticien_repository.dart';
import '../data/export_service.dart';
import '../data/format/format_ksbak.dart';
import '../data/marqueur.dart';
import '../data/pass_repository.dart';
import '../data/pass_sauvegarde.dart';
import '../data/restauration_service.dart';
import 'notificateur_progression.dart';

enum TypeOperation { export, restauration }

enum PhaseOperation { inactive, enCours, terminee, echec }

/// État publié d'une opération longue (Requirement 13.2) : l'écran qui l'a lancée
/// peut disparaître (verrouillage, fermeture du modal), l'état reste lisible.
class EtatOperation {
  const EtatOperation({
    this.type,
    this.phase = PhaseOperation.inactive,
    this.etape = '',
    this.progression,
    this.message = '',
    this.debut,
    this.resultatExport,
  });

  const EtatOperation.inactive() : this();

  final TypeOperation? type;
  final PhaseOperation phase;
  final String etape;

  /// De 0 à 1, `null` si indéterminée.
  final double? progression;
  final String message;
  final DateTime? debut;
  final ResultatExport? resultatExport;

  bool get enCours => phase == PhaseOperation.enCours;

  String get titre => switch (type) {
        TypeOperation.export => 'Sauvegarde KapSuivi',
        TypeOperation.restauration => 'Restauration KapSuivi',
        null => 'KapSuivi',
      };
}

final racineSupportProvider =
    FutureProvider<Directory>((_) => getApplicationSupportDirectory());

/// Vrai tant qu'une restauration réussie attend la décision de l'utilisateur.
/// Initialisé au lancement (`main.dart`) d'après `reprendreAuLancement`.
final restaurationEnAttenteProvider = StateProvider<bool>((_) => false);

final notificateurProvider = Provider<NotificateurProgression>(
  (_) => NotificateurLocal(),
);

/// Dernier résultat enregistré (échec, annulation, réussite), à afficher puis à
/// acquitter (Requirement 10.5).
final resultatRestaurationProvider =
    FutureProvider.autoDispose<ResultatRestauration?>((ref) async {
  final racine = await ref.watch(racineSupportProvider.future);
  return MarqueurOperation(racine).lireResultat();
});

final operationSauvegardeProvider =
    StateNotifierProvider<OperationSauvegardeController, EtatOperation>(
  (ref) => OperationSauvegardeController(ref),
);

/// Exécute exports et restaurations **indépendamment de l'écran** qui les a
/// lancés et publie leur état (Requirement 13). Les notifications de
/// progression s'abonnent à cet état.
class OperationSauvegardeController extends StateNotifier<EtatOperation> {
  OperationSauvegardeController(this._ref) : super(const EtatOperation.inactive());

  final Ref _ref;
  DateTime _derniereNotification = DateTime.fromMillisecondsSinceEpoch(0);

  bool get occupe => state.enCours;

  /// Oublie le résultat affiché (l'utilisateur l'a consulté).
  void acquitter() {
    if (!state.enCours) state = const EtatOperation.inactive();
  }

  // ── Export ───────────────────────────────────────────────────────────────

  /// Crée une sauvegarde. Sur desktop l'emplacement est choisi avant de
  /// commencer et le fichier est écrit en flux ; sur mobile le sélecteur exige
  /// les octets en mémoire (prototype P3 : une très grosse sauvegarde peut
  /// dépasser la mémoire disponible).
  Future<void> exporter({bool desktop = true}) async {
    if (occupe) return;
    final racine = await _ref.read(racineSupportProvider.future);
    final enc = _ref.read(encryptionServiceProvider);
    final cles = GestionnaireCles(enc);
    final passes = _ref.read(passRepositoryProvider);
    final nom = _nomFichier();

    File? destination;
    if (desktop) {
      // `saveFile` exige des octets et écrit lui-même : on lui donne un fichier
      // vide à l'emplacement choisi, que l'export remplit ensuite en flux.
      final uri = await FilePicker.saveFile(
        dialogTitle: 'Enregistrer la sauvegarde',
        fileName: nom,
        bytes: Uint8List(0),
      );
      if (uri == null) return; // annulé
      var chemin = uri.toFilePath();
      if (!chemin.toLowerCase().endsWith('.ksbak')) {
        await File(chemin).rename('$chemin.ksbak');
        chemin = '$chemin.ksbak';
      }
      destination = File(chemin);
    }

    _demarrer(TypeOperation.export, 'Préparation de la copie de la base');
    try {
      final praticien = await _ref.read(praticienRepositoryProvider).get();
      final tmp = ExportService.dossierTemporaireParDefaut(
        await getTemporaryDirectory(),
      );
      final service = ExportService(
        racineSupport: racine,
        dossierTemporaire: tmp,
        passes: passes,
        cleBase: () => cles.clePourBase(),
        cleMedias: cles.clePourMedias,
      );
      final nomPraticien = praticien?.nomPrenom ?? '';
      final nomAppareil = _nomAppareil();
      void suivi(int ecrits, int total) => _maj(
            'Écriture de la sauvegarde',
            total == 0 ? null : (ecrits / total).clamp(0.0, 1.0),
          );

      final ResultatExport r;
      if (destination != null) {
        r = await service.exporterVersFichier(
          destination,
          nomPraticien: nomPraticien,
          nomAppareil: nomAppareil,
          progression: suivi,
        );
      } else {
        final b = BytesBuilder(copy: false);
        r = await service.exporter(
          nomPraticien: nomPraticien,
          nomAppareil: nomAppareil,
          progression: suivi,
          relire: () => Stream.value(b.toBytes()),
          ecrire: (flux) async {
            await for (final m in flux) {
              b.add(m);
            }
          },
        );
        _maj('Enregistrement du fichier', null);
        final chemin = await enregistrerAvecSelecteur(
          titre: 'Enregistrer la sauvegarde',
          nomFichier: nom,
          octets: b.takeBytes(),
          extension: '.ksbak',
          desktop: false,
        );
        if (chemin == null) {
          await _terminer(PhaseOperation.echec, 'Enregistrement annulé.');
          return;
        }
      }
      state = EtatOperation(
        type: TypeOperation.export,
        phase: PhaseOperation.terminee,
        etape: 'Terminé',
        progression: 1,
        message: r.complet
            ? 'Sauvegarde créée et vérifiée.'
            : 'Sauvegarde créée et vérifiée, avec des avertissements.',
        debut: state.debut,
        resultatExport: r,
      );
      await _notifierFin(erreur: false);
    } on PassNonVerifieException catch (e) {
      await _terminer(PhaseOperation.echec, '$e');
    } catch (e) {
      await _terminer(PhaseOperation.echec, 'Échec de la sauvegarde : $e');
    }
  }

  // ── Restauration ─────────────────────────────────────────────────────────

  /// Restaure la sauvegarde [ouvrir] (déjà examinée avec [pass]). À la fin
  /// l'application doit se fermer : la base restaurée s'ouvre au lancement
  /// suivant, où la confirmation est demandée.
  Future<void> restaurer({
    required Stream<List<int>> Function() ouvrir,
    required PassSauvegarde pass,
  }) async {
    if (occupe) return;
    final racine = await _ref.read(racineSupportProvider.future);
    final enc = _ref.read(encryptionServiceProvider);
    final cles = GestionnaireCles(enc);
    final service = RestaurationService(
      racineSupport: racine,
      schemaVersionCourant: AppDatabase.versionSchema,
    );

    _demarrer(TypeOperation.restauration, 'Préparation des données');
    try {
      final cleBase = await cles.clePourBase();
      final cleMedias = await cles.clePourMedias();
      await service.preparer(
        ouvrir: ouvrir,
        pass: pass,
        cleBase: cleBase,
        cleMedias: cleMedias,
        progression: (traites, total) => _maj(
          'Préparation des données',
          total == 0 ? null : (traites / total).clamp(0.0, 0.95),
        ),
      );
      _maj('Remplacement des données', null);
      final db = _ref.read(appDatabaseProvider);
      await service.basculer(fermerBase: db.close);
      state = EtatOperation(
        type: TypeOperation.restauration,
        phase: PhaseOperation.terminee,
        etape: 'Terminé',
        progression: 1,
        message: 'Restauration effectuée. L\'application va se fermer ; '
            'relancez-la pour vérifier et confirmer.',
        debut: state.debut,
      );
      await _notifierFin(erreur: false);
    } on KsbakInvalideException catch (e) {
      await _terminer(PhaseOperation.echec, e.message);
    } catch (e) {
      await _terminer(PhaseOperation.echec, 'Échec de la restauration : $e');
    }
  }

  // ── Interne ──────────────────────────────────────────────────────────────

  void _demarrer(TypeOperation type, String etape) {
    state = EtatOperation(
      type: type,
      phase: PhaseOperation.enCours,
      etape: etape,
      debut: DateTime.now(),
    );
    unawaited(_ref.read(notificateurProvider).debut(state.titre, etape));
  }

  void _maj(String etape, double? progression) {
    if (!state.enCours) return;
    state = EtatOperation(
      type: state.type,
      phase: PhaseOperation.enCours,
      etape: etape,
      progression: progression,
      debut: state.debut,
    );
    // Au plus une mise à jour de notification par seconde.
    final maintenant = DateTime.now();
    if (maintenant.difference(_derniereNotification) >= const Duration(seconds: 1)) {
      _derniereNotification = maintenant;
      unawaited(
        _ref.read(notificateurProvider).progression(state.titre, etape, progression),
      );
    }
  }

  Future<void> _terminer(PhaseOperation phase, String message) async {
    state = EtatOperation(
      type: state.type,
      phase: phase,
      etape: phase == PhaseOperation.echec ? 'Échec' : 'Terminé',
      message: message,
      debut: state.debut,
    );
    await _notifierFin(erreur: phase == PhaseOperation.echec);
  }

  Future<void> _notifierFin({required bool erreur}) =>
      _ref.read(notificateurProvider).fin(
            state.titre,
            erreur ? 'Opération échouée.' : 'Opération terminée.',
            erreur: erreur,
          );

  String _nomFichier() {
    final d = DateTime.now();
    String deux(int n) => n.toString().padLeft(2, '0');
    return 'KapSuivi-${d.year}${deux(d.month)}${deux(d.day)}-${deux(d.hour)}${deux(d.minute)}.ksbak';
  }

  String _nomAppareil() {
    final plateforme = Platform.isAndroid
        ? 'Android'
        : Platform.isWindows
            ? 'Windows'
            : Platform.isIOS
                ? 'iOS'
                : Platform.operatingSystem;
    return '$plateforme · ${Platform.localHostname}';
  }
}
