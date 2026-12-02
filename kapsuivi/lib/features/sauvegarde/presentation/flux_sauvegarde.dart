import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemNavigator;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/security/encryption_service.dart';
import '../../../core/utils/media_service.dart';
import '../../../core/widgets/app_form_modal.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../data/format/format_ksbak.dart';
import '../data/format/metadonnees_ksbak.dart';
import '../data/pass_repository.dart';
import '../data/pass_sauvegarde.dart';
import '../data/recensement.dart';
import '../data/restauration_service.dart';
import 'formulaires_pass.dart';
import 'operation_sauvegarde.dart';
import 'pin_revalidation.dart';

/// Confirmation avant une opération sensible : explication courte et
/// avertissements ; **Annuler est le choix par défaut** (Requirement 5.1).
Future<bool> confirmerAvertissements(
  BuildContext context, {
  required String titre,
  required String explication,
  required List<String> avertissements,
  required String action,
}) async {
  final ok = await showAdaptiveDialog<bool>(
    context: context,
    builder: (c) => AlertDialog.adaptive(
      title: Text(titre),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(explication),
            const SizedBox(height: 12),
            for (final a in avertissements)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('• '),
                    Expanded(child: Text(a)),
                  ],
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          autofocus: true,
          onPressed: () => Navigator.pop(c, false),
          child: const Text('Annuler'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(c, true),
          child: Text(action),
        ),
      ],
    ),
  );
  return ok ?? false;
}

/// Ferme l'application après une restauration (la base restaurée s'ouvre au
/// lancement suivant). Android : retour au système ; ordinateur : sortie ; iOS
/// n'autorise pas la fermeture : l'utilisateur relance lui-même.
void quitterApplication() {
  if (Platform.isAndroid) {
    SystemNavigator.pop();
  } else if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    exit(0);
  }
}

// ── Clé de sauvegarde ───────────────────────────────────────────────────────

Future<void> ouvrirCleSauvegarde(BuildContext context, WidgetRef ref) async {
  if (!await demanderPin(context, titre: 'Clé de sauvegarde')) return;
  if (!context.mounted) return;
  await showAppFormModal<bool>(
    context: context,
    title: 'Clé de sauvegarde',
    maxWidth: 480,
    body: (_) => const CleSauvegardeForm(),
  );
}

// ── Export ──────────────────────────────────────────────────────────────────

Future<void> lancerExport(BuildContext context, WidgetRef ref) async {
  final ctrl = ref.read(operationSauvegardeProvider.notifier);
  if (ctrl.occupe) {
    await afficherProgression(context);
    return;
  }
  if (!await demanderPin(context, titre: 'Créer une sauvegarde')) return;
  if (!context.mounted) return;
  final continuer = await confirmerAvertissements(
    context,
    titre: 'Créer une sauvegarde',
    explication: 'La sauvegarde contient toutes les données de cet appareil.',
    avertissements: const [
      'Le fichier contient toutes les données patient.',
      'Il est chiffré avec votre pass : sans lui, il est irrécupérable.',
      'Conservez le pass séparément du fichier.',
    ],
    action: 'Continuer',
  );
  if (!continuer || !context.mounted) return;

  // Le pass doit être confirmé avant la première sauvegarde (Requirement 3).
  final passes = ref.read(passRepositoryProvider);
  await passes.obtenirOuGenerer();
  if (!await passes.estVerifie()) {
    if (!context.mounted) return;
    await showAppFormModal<bool>(
      context: context,
      title: 'Clé de sauvegarde',
      maxWidth: 480,
      body: (_) => const CleSauvegardeForm(),
    );
    if (!await passes.estVerifie()) {
      if (context.mounted) {
        showAppSnackBar(
          ScaffoldMessenger.of(context),
          'Sauvegarde annulée : le pass n\'est pas confirmé.',
          type: TypeMessage.info,
        );
      }
      return;
    }
  }
  if (!context.mounted) return;

  final futur = ctrl.exporter(desktop: MediaService.isDesktop);
  await afficherProgression(context, attente: futur);
}

// ── Import ──────────────────────────────────────────────────────────────────

Future<void> lancerImport(BuildContext context, WidgetRef ref) async {
  final ctrl = ref.read(operationSauvegardeProvider.notifier);
  if (ctrl.occupe) {
    await afficherProgression(context);
    return;
  }
  final messenger = ScaffoldMessenger.of(context);
  if (!await demanderPin(context, titre: 'Restaurer une sauvegarde')) return;
  if (!context.mounted) return;
  final continuer = await confirmerAvertissements(
    context,
    titre: 'Restaurer une sauvegarde',
    explication: 'Cette opération remplace les données de cet appareil.',
    avertissements: const [
      'Toutes les données de cet appareil seront remplacées.',
      'Elles sont mises de côté et rétablies automatiquement si la restauration échoue.',
      'Tous les appairages de synchronisation seront révoqués.',
      'Le PIN de cet appareil est conservé ; le pass devra être revérifié.',
      'L\'application se fermera à la fin : relancez-la pour confirmer.',
    ],
    action: 'Choisir le fichier',
  );
  if (!continuer) return;

  final choix = await FilePicker.pickFiles(
    dialogTitle: 'Choisir une sauvegarde KapSuivi',
  );
  final chemin = choix?.files.single.path;
  if (chemin == null || !context.mounted) return;
  Stream<List<int>> ouvrir() => File(chemin).openRead();

  try {
    final entete = await FormatKsbak.lireEntete(ouvrir);
    if (!context.mounted) return;
    final trouve = await _obtenirPass(context, ref, ouvrir, entete);
    if (trouve == null || !context.mounted) return;

    final accepte = await showAppFormModal<bool>(
      context: context,
      title: 'Sauvegarde à restaurer',
      maxWidth: 480,
      body: (_) => RecapSauvegardeForm(meta: trouve.meta),
    );
    if (accepte != true || !context.mounted) return;

    final futur = ctrl.restaurer(ouvrir: ouvrir, pass: trouve.pass);
    await afficherProgression(context, attente: futur);
  } on KsbakInvalideException catch (e) {
    showAppSnackBar(messenger, e.message, type: TypeMessage.erreur);
  } on SchemaPlusRecentException catch (e) {
    showAppSnackBar(messenger, '$e', type: TypeMessage.erreur);
  } on EspaceInsuffisantException catch (e) {
    showAppSnackBar(messenger, '$e', type: TypeMessage.erreur);
  } catch (e) {
    showAppSnackBar(messenger, 'Fichier illisible : $e', type: TypeMessage.erreur);
  } finally {
    unawaited(FilePicker.clearTemporaryFiles().catchError((_) => null));
  }
}

/// Pass local si l'uuid de l'en-tête coïncide, sinon saisie ou scan. Retourne
/// le pass qui déchiffre le fichier et ses métadonnées, ou `null` si abandon.
Future<({PassSauvegarde pass, MetadonneesKsbak meta})?> _obtenirPass(
  BuildContext context,
  WidgetRef ref,
  Stream<List<int>> Function() ouvrir,
  EnteteKsbak entete,
) async {
  final racine = await ref.read(racineSupportProvider.future);
  final service = RestaurationService(
    racineSupport: racine,
    chiffreur: ref.read(encryptionServiceProvider),
    schemaVersionCourant: AppDatabase.versionSchema,
  );

  final local = await ref.read(passRepositoryProvider).lire();
  if (local != null && local.uuid == entete.passUuid) {
    final pass = PassSauvegarde.depuisSecret(local.secret);
    try {
      return (pass: pass, meta: await service.examiner(ouvrir, pass));
    } on KsbakAltereException {
      // Le pass local ne convient pas : on le demande.
    }
  }

  var nouvelEssai = false;
  while (context.mounted) {
    final saisi = await showAppFormModal<PassSauvegarde>(
      context: context,
      title: 'Pass de la sauvegarde',
      maxWidth: 480,
      body: (_) => SaisiePassForm(
        message: nouvelEssai
            ? 'Pass incorrect ou fichier altéré. Vérifiez le pass et réessayez.'
            : null,
      ),
    );
    if (saisi == null) return null;
    try {
      return (pass: saisi, meta: await service.examiner(ouvrir, saisi));
    } on KsbakAltereException {
      nouvelEssai = true;
    }
  }
  return null;
}

// ── Récapitulatif et progression ────────────────────────────────────────────

class RecapSauvegardeForm extends StatelessWidget {
  const RecapSauvegardeForm({super.key, required this.meta});

  final MetadonneesKsbak meta;

  @override
  Widget build(BuildContext context) {
    final d = meta.dateCreation.toLocal();
    String deux(int n) => n.toString().padLeft(2, '0');
    final c = meta.compteurs;
    Widget ligne(String k, String v) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(
            children: [
              Expanded(flex: 2, child: Text(k)),
              Expanded(flex: 3, child: Text(v, style: const TextStyle(fontWeight: FontWeight.w600))),
            ],
          ),
        );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ligne('Date', '${deux(d.day)}/${deux(d.month)}/${d.year} ${deux(d.hour)}:${deux(d.minute)}'),
        ligne('Praticien', meta.nomPraticien.isEmpty ? '—' : meta.nomPraticien),
        ligne('Appareil', meta.nomAppareil),
        ligne('Version', meta.appVersion),
        const Divider(),
        ligne('Patients', '${c.patients}'),
        ligne('Traitements', '${c.traitements}'),
        ligne('Bilans', '${c.bilans}'),
        ligne('Modèles', '${c.modeles}'),
        ligne('Scores', '${c.scores}'),
        ligne('Fonds de body chart', '${c.fonds}'),
        ligne('Médias', '${c.medias}'),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Restaurer'),
        ),
        TextButton(
          autofocus: true,
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Annuler'),
        ),
      ],
    );
  }
}

Future<void> afficherProgression(BuildContext context, {Future<void>? attente}) {
  return showAppFormModal<void>(
    context: context,
    title: 'Sauvegarde et restauration',
    maxWidth: 480,
    body: (_) => ProgressionOperationForm(attente: attente),
  );
}

/// État de l'opération en cours ou terminée. Le fermer ne l'interrompt pas
/// (Requirement 13) : elle continue et sa notification reste.
class ProgressionOperationForm extends ConsumerStatefulWidget {
  const ProgressionOperationForm({super.key, this.attente});

  /// Fin de l'opération ; si elle se termine sans avoir rien démarré (choix de
  /// l'emplacement annulé), le formulaire se ferme.
  final Future<void>? attente;

  @override
  ConsumerState<ProgressionOperationForm> createState() => _ProgressionState();
}

class _ProgressionState extends ConsumerState<ProgressionOperationForm> {
  @override
  void initState() {
    super.initState();
    widget.attente?.whenComplete(() {
      if (!mounted) return;
      if (ref.read(operationSauvegardeProvider).phase == PhaseOperation.inactive) {
        Navigator.of(context).pop();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final etat = ref.watch(operationSauvegardeProvider);
    final theme = Theme.of(context);

    if (etat.phase == PhaseOperation.inactive) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Text('En attente du choix de l\'emplacement…'),
      );
    }

    final r = etat.resultatExport;
    final restaureOk = etat.type == TypeOperation.restauration &&
        etat.phase == PhaseOperation.terminee;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(etat.titre, style: theme.textTheme.titleMedium),
        const SizedBox(height: 12),
        if (etat.enCours) ...[
          Text(etat.etape),
          const SizedBox(height: 8),
          LinearProgressIndicator(value: etat.progression),
          const SizedBox(height: 12),
          Text(
            'Vous pouvez fermer cette fenêtre : l\'opération continue.',
            style: theme.textTheme.bodySmall,
          ),
        ] else ...[
          Row(
            children: [
              Icon(
                etat.phase == PhaseOperation.echec
                    ? Icons.error_outline
                    : Icons.check_circle_outline,
                color: etat.phase == PhaseOperation.echec
                    ? theme.colorScheme.error
                    : theme.colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Expanded(child: Text(etat.message)),
            ],
          ),
          if (r != null && !r.complet) ...[
            const SizedBox(height: 12),
            _Avertissements(
              titre: 'Fichiers absents du disque (non sauvegardés)',
              lignes: r.manquants,
            ),
            _Avertissements(
              titre: 'Médias illisibles (sauvegardés vides)',
              lignes: r.illisibles,
            ),
            _Avertissements(titre: 'Références ignorées', lignes: r.anomalies),
          ],
          if (r != null) ...[
            const SizedBox(height: 8),
            Text(_resume(r.compteurs), style: theme.textTheme.bodySmall),
          ],
        ],
        const SizedBox(height: 16),
        if (restaureOk)
          FilledButton(
            onPressed: quitterApplication,
            child: Text(Platform.isIOS ? 'Terminé' : 'Fermer l\'application'),
          )
        else
          FilledButton(
            onPressed: () {
              ref.read(operationSauvegardeProvider.notifier).acquitter();
              Navigator.of(context).pop();
            },
            child: Text(etat.enCours ? 'Masquer' : 'Fermer'),
          ),
      ],
    );
  }

  String _resume(CompteursSauvegarde c) =>
      '${c.patients} patient(s), ${c.traitements} traitement(s), ${c.bilans} bilan(s), '
      '${c.modeles} modèle(s), ${c.medias} média(s).';
}

class _Avertissements extends StatelessWidget {
  const _Avertissements({required this.titre, required this.lignes});

  final String titre;
  final List<String> lignes;

  @override
  Widget build(BuildContext context) {
    if (lignes.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$titre (${lignes.length})',
              style: const TextStyle(fontWeight: FontWeight.w600)),
          for (final l in lignes.take(5))
            Text('• $l', style: Theme.of(context).textTheme.bodySmall),
          if (lignes.length > 5)
            Text('… et ${lignes.length - 5} autre(s)',
                style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}
