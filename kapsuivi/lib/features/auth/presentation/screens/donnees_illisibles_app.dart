import 'dart:io' show Directory, exit;

import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemNavigator;
import 'package:path_provider/path_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/reinitialisation_donnees.dart';

/// Écran affiché quand les données ne peuvent pas être ouvertes. Aucune donnée
/// n'est modifiée ni supprimée sans action explicite. Deux situations :
///  - la base chiffrée existe mais **sa clé est introuvable** sur l'appareil
///    (`CleDonneesAbsenteException`) ;
///  - la base **n'a pas pu être ouverte** avec la clé (`BaseIllisibleException` :
///    fichier endommagé, ou clé qui ne lui correspond pas).
///
/// Dans les deux cas la récupération est la même : repartir de zéro puis
/// importer une sauvegarde `.ksbak` depuis les Paramètres. Sous **Windows**,
/// réinstaller l'application ne supprime pas ses données ; sous **Android**,
/// supprimer les données passe par les réglages du système. L'écran propose donc
/// sur ces deux plateformes un bouton **« Réinitialiser les données »**, après un
/// avertissement et une confirmation explicite (voir [ReinitialisationDonnees]).
class DonneesIllisiblesApp extends StatelessWidget {
  const DonneesIllisiblesApp({
    super.key,
    this.baseIllisible = false,
    this.detail,
    this.dossierDonnees,
    this.peutReinitialiser,
    this.reinitialiser,
    this.quitter,
  });

  /// Vrai si la clé existe mais n'ouvre pas la base.
  final bool baseIllisible;

  /// Message technique de l'erreur d'ouverture (affiché en petit).
  final String? detail;

  /// Dossier des données de l'application (Application Support).
  final String? dossierDonnees;

  /// Propose la réinitialisation. Par défaut : sous Windows et Android (voir
  /// [reinitialisationDisponible]), quand le dossier des données est connu.
  final bool? peutReinitialiser;

  /// Plateformes où la réinitialisation est proposée : Windows et Android.
  static bool reinitialisationDisponible(TargetPlatform plateforme) =>
      plateforme == TargetPlatform.windows ||
      plateforme == TargetPlatform.android;

  /// Action de réinitialisation (injectable pour les tests). Par défaut :
  /// [ReinitialisationDonnees] sur [dossierDonnees].
  final Future<ResultatReinitialisation> Function()? reinitialiser;

  /// Ferme l'application (injectable pour les tests). Par défaut : retour au
  /// système sous Android, `exit(0)` ailleurs.
  final void Function()? quitter;

  static void _quitterParDefaut() {
    if (defaultTargetPlatform == TargetPlatform.android) {
      SystemNavigator.pop();
    } else {
      exit(0);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'KapSuivi',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      home: _Ecran(
        baseIllisible: baseIllisible,
        detail: detail,
        dossierDonnees: dossierDonnees,
        peutReinitialiser: (peutReinitialiser ??
                reinitialisationDisponible(defaultTargetPlatform)) &&
            dossierDonnees != null,
        reinitialiser: reinitialiser ?? _reinitialiserParDefaut,
        quitter: quitter ?? _quitterParDefaut,
      ),
    );
  }

  Future<ResultatReinitialisation> _reinitialiserParDefaut() async {
    Directory? temporaire;
    try {
      temporaire = await getTemporaryDirectory();
    } catch (_) {}
    return ReinitialisationDonnees(
      racineSupport: Directory(dossierDonnees!),
      dossierTemporaire: temporaire,
    ).executer();
  }
}

enum _Phase { attente, enCours, termine, echec }

class _Ecran extends StatefulWidget {
  const _Ecran({
    required this.baseIllisible,
    required this.detail,
    required this.dossierDonnees,
    required this.peutReinitialiser,
    required this.reinitialiser,
    required this.quitter,
  });

  final bool baseIllisible;
  final String? detail;
  final String? dossierDonnees;
  final bool peutReinitialiser;
  final Future<ResultatReinitialisation> Function() reinitialiser;
  final void Function() quitter;

  @override
  State<_Ecran> createState() => _EcranState();
}

class _EcranState extends State<_Ecran> {
  _Phase _phase = _Phase.attente;
  List<String> _echecs = const [];

  Future<void> _demander() async {
    final confirme = await showAdaptiveDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog.adaptive(
        title: const Text('Tout supprimer ?'),
        content: const Text(
          'Toutes les données de KapSuivi sur cet appareil vont être '
          'supprimées définitivement : patients, traitements, bilans, photos, '
          'réglages et code PIN.\n\n'
          'Cette action est irréversible. Seule la restauration d\'une '
          'sauvegarde .ksbak (avec sa fiche de pass) permettra de récupérer '
          'vos données. Sans sauvegarde, elles seront perdues.',
        ),
        actions: [
          TextButton(
            key: const Key('annuler-reinitialisation'),
            autofocus: true,
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Annuler'),
          ),
          TextButton(
            key: const Key('confirmer-reinitialisation'),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Tout supprimer'),
          ),
        ],
      ),
    );
    if (confirme != true || !mounted) return;

    setState(() => _phase = _Phase.enCours);
    try {
      final r = await widget.reinitialiser();
      if (!mounted) return;
      setState(() {
        _echecs = r.echecs;
        _phase = r.complet ? _Phase.termine : _Phase.echec;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _echecs = ['$e'];
        _phase = _Phase.echec;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: _phase == _Phase.termine ? _termine() : _principal(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _termine() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.check_circle_outline, size: 40),
        const SizedBox(height: 16),
        const Text(
          'Données réinitialisées',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 12),
        const Text(
          'Toutes les données ont été supprimées. Fermez KapSuivi puis '
          'relancez-le : l\'application repartira de zéro. Choisissez un '
          'nouveau PIN, puis ouvrez Paramètres, Importer une sauvegarde pour '
          'restaurer vos données depuis votre fichier .ksbak.',
        ),
        const SizedBox(height: 20),
        FilledButton(
          key: const Key('quitter'),
          onPressed: widget.quitter,
          child: const Text('Quitter KapSuivi'),
        ),
      ],
    );
  }

  Widget _principal() {
    final baseIllisible = widget.baseIllisible;
    final detail = widget.detail;
    final peut = widget.peutReinitialiser;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.lock_outline, size: 40),
        const SizedBox(height: 16),
        Text(
          baseIllisible ? 'Base endommagée' : 'Données illisibles',
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 12),
        Text(
          baseIllisible
              ? 'La base de données n\'a pas pu être ouverte : le fichier est '
                  'endommagé, ou la clé de cet appareil ne lui correspond '
                  'pas. KapSuivi n\'a rien modifié ni supprimé.'
              : 'La base de données est présente, mais la clé qui la protège '
                  'est introuvable sur cet appareil. KapSuivi n\'a rien '
                  'modifié ni supprimé.',
        ),
        const SizedBox(height: 12),
        const Text(
          'Fermez et relancez l\'application : un incident passager est '
          'possible. Si ce message revient, vos données ne sont récupérables '
          'que par une sauvegarde .ksbak.',
        ),
        const SizedBox(height: 12),
        const Text(
          'Pour restaurer :',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 4),
        Text(
          peut
              ? '1. Munissez-vous du fichier .ksbak et de la fiche du pass de '
                  'sauvegarde.\n'
                  '2. Réinitialisez les données avec le bouton ci-dessous.\n'
                  '3. Relancez KapSuivi, choisissez un nouveau PIN, puis '
                  'ouvrez Paramètres, Importer une sauvegarde.\n'
              : '1. Munissez-vous du fichier .ksbak et de la fiche du pass de '
                  'sauvegarde.\n'
                  '2. Désinstallez KapSuivi puis réinstallez-le.\n'
                  '3. Choisissez un nouveau PIN, puis ouvrez Paramètres, '
                  'Importer une sauvegarde.\n',
        ),
        const Text(
          'Ne supprimez rien avant d\'avoir vérifié que vous avez la '
          'sauvegarde et son pass : sans eux, les données ne peuvent pas être '
          'récupérées.',
        ),
        if (peut) ...[
          const SizedBox(height: 20),
          const Divider(),
          const SizedBox(height: 8),
          Text(
            'Repartir de zéro',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 4),
          const Text(
            'Supprime toutes les données de KapSuivi sur cet appareil. '
            'Irréversible : seule la restauration d\'une sauvegarde les '
            'récupérera.',
          ),
          const SizedBox(height: 12),
          if (_phase == _Phase.enCours)
            const Row(
              children: [
                SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator.adaptive(strokeWidth: 2),
                ),
                SizedBox(width: 12),
                Text('Suppression en cours…'),
              ],
            )
          else
            OutlinedButton.icon(
              key: const Key('reinitialiser'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.error,
                side: const BorderSide(color: AppColors.error),
              ),
              onPressed: _demander,
              icon: const Icon(Icons.delete_forever_outlined),
              label: const Text('Réinitialiser les données…'),
            ),
          if (_phase == _Phase.echec) ...[
            const SizedBox(height: 12),
            Text(
              'Certains éléments n\'ont pas pu être supprimés (fichier '
              'utilisé par un autre programme ?). Fermez les autres '
              'programmes et réessayez : ${_echecs.join(', ')}.',
              key: const Key('echec-reinitialisation'),
              style: const TextStyle(color: AppColors.error),
            ),
          ],
        ],
        // Le chemin n'a d'intérêt que sous Windows (dossier visible de
        // l'utilisateur) ; sous Android il est interne à l'application.
        if (peut &&
            widget.dossierDonnees != null &&
            defaultTargetPlatform == TargetPlatform.windows) ...[
          const SizedBox(height: 12),
          const Text('Dossier de données :'),
          SelectableText(
            widget.dossierDonnees!,
            style: const TextStyle(fontFamily: 'monospace'),
          ),
        ],
        if (detail != null && detail.isNotEmpty) ...[
          const SizedBox(height: 16),
          SelectableText(
            detail,
            style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
          ),
        ],
      ],
    );
  }
}
