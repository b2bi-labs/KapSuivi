import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/security/encryption_service.dart';
import '../../auth/presentation/providers/auth_provider.dart';
import '../data/recensement.dart';
import '../data/restauration_service.dart';
import 'flux_sauvegarde.dart';
import 'operation_sauvegarde.dart';

/// Tant qu'une restauration réussie n'est ni confirmée ni annulée, n'affiche
/// que l'écran « Restauration à confirmer » **par-dessus** l'application, une
/// fois la session ouverte et déverrouillée (Requirement 9.1). L'application
/// reste montée mais masquée, inerte et sans focus ; il n'y a pas d'option
/// « plus tard ». Même principe que `VerrouillageSuperpose`, placé en dessous.
class ConfirmationRestaurationSuperposee extends ConsumerWidget {
  const ConfirmationRestaurationSuperposee({super.key, required this.child});

  final Widget? child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final enAttente = ref.watch(restaurationEnAttenteProvider);
    final auth = ref.watch(authNotifierProvider);
    final affiche = enAttente && auth.sessionOuverte && auth.isAuthenticated;

    return Stack(
      fit: StackFit.expand,
      children: [
        TickerMode(
          enabled: !affiche,
          child: ExcludeFocus(
            excluding: affiche,
            child: Offstage(
              offstage: affiche,
              child: child ?? const SizedBox.shrink(),
            ),
          ),
        ),
        if (affiche) const _CoucheConfirmation(),
      ],
    );
  }
}

/// Navigator propre : l'écran a besoin de boîtes de dialogue, et celui du
/// routeur n'est pas accessible à ce niveau.
class _CoucheConfirmation extends StatelessWidget {
  const _CoucheConfirmation();

  @override
  Widget build(BuildContext context) {
    return FocusScope(
      autofocus: true,
      child: PopScope(
        canPop: false,
        child: Navigator(
          onGenerateRoute: (_) => MaterialPageRoute<void>(
            builder: (_) => const EcranConfirmationRestauration(),
          ),
        ),
      ),
    );
  }
}

/// Règles de déblocage du bouton « Confirmer » (Requirement 9.3 à 9.5) :
/// - base non saine : jamais, seule l'annulation est possible ;
/// - compteurs identiques : disponible ;
/// - compteurs différents : disponible après reconnaissance explicite de l'écart.
bool confirmationPossible({
  required bool saine,
  required bool ecart,
  required bool ecartReconnu,
  required bool occupe,
}) {
  if (!saine || occupe) return false;
  return !ecart || ecartReconnu;
}

class EcranConfirmationRestauration extends ConsumerStatefulWidget {
  const EcranConfirmationRestauration({super.key});

  @override
  ConsumerState<EcranConfirmationRestauration> createState() =>
      _EcranConfirmationState();
}

class _EcranConfirmationState extends ConsumerState<EcranConfirmationRestauration> {
  RestaurationService? _service;
  VerificationRestauration? _verification;
  CompteursSauvegarde? _sauvegarde;
  String? _erreur;
  bool _ecartAccepte = false;
  bool _occupe = false;
  bool _annulee = false;

  @override
  void initState() {
    super.initState();
    _charger();
  }

  Future<void> _charger() async {
    try {
      final racine = await ref.read(racineSupportProvider.future);
      final service = RestaurationService(
        racineSupport: racine,
        chiffreur: ref.read(encryptionServiceProvider),
        schemaVersionCourant: AppDatabase.versionSchema,
      );
      final marqueur = await service.marqueur.lire();
      final verification = await service.verifier(ref.read(appDatabaseProvider));
      if (!mounted) return;
      setState(() {
        _service = service;
        _verification = verification;
        _sauvegarde = marqueur?.compteursSauvegarde == null
            ? null
            : CompteursSauvegarde.fromJson(marqueur!.compteursSauvegarde!);
      });
    } catch (e) {
      if (mounted) setState(() => _erreur = '$e');
    }
  }

  bool get _ecart =>
      _sauvegarde != null && _verification != null && _sauvegarde != _verification!.compteurs;

  bool get _peutConfirmer => _verification != null &&
      confirmationPossible(
        saine: _verification!.saine,
        ecart: _ecart,
        ecartReconnu: _ecartAccepte,
        occupe: _occupe,
      );

  Future<bool> _demander(String titre, String texte, String action) async {
    final ok = await showAdaptiveDialog<bool>(
      context: context,
      builder: (c) => AlertDialog.adaptive(
        title: Text(titre),
        content: Text(texte),
        actions: [
          TextButton(
            autofocus: true,
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Retour'),
          ),
          TextButton(onPressed: () => Navigator.pop(c, true), child: Text(action)),
        ],
      ),
    );
    return ok ?? false;
  }

  Future<void> _confirmer() async {
    final ok = await _demander(
      'Confirmer la restauration ?',
      'Les données précédentes de cet appareil seront supprimées '
          'définitivement. Cette action est irréversible.',
      'Confirmer',
    );
    if (!ok) return;
    setState(() => _occupe = true);
    try {
      await _service!.confirmer();
      await _service!.marqueur.acquitterResultat();
      ref.read(restaurationEnAttenteProvider.notifier).state = false;
    } catch (e) {
      if (mounted) setState(() => _erreur = '$e');
    } finally {
      if (mounted) setState(() => _occupe = false);
    }
  }

  Future<void> _annuler() async {
    final ok = await _demander(
      'Annuler la restauration ?',
      'Les données restaurées seront abandonnées et l\'état précédent de '
          'cet appareil sera rétabli. L\'application se fermera.',
      'Annuler la restauration',
    );
    if (!ok) return;
    setState(() => _occupe = true);
    try {
      // La base restaurée est en service : on la ferme avant de la remplacer.
      await ref.read(appDatabaseProvider).close();
      await _service!.annuler();
      if (mounted) setState(() => _annulee = true);
    } catch (e) {
      if (mounted) setState(() => _erreur = '$e');
    } finally {
      if (mounted) setState(() => _occupe = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Restauration à confirmer')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: _annulee
                ? _Fin(onQuitter: quitterApplication)
                : ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      Text(
                        'Vérifiez que les données restaurées sont complètes avant de '
                        'supprimer l\'état précédent. Tant que vous n\'avez pas décidé, '
                        'l\'application reste sur cet écran.',
                        style: theme.textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 16),
                      if (_erreur != null)
                        Text(_erreur!, style: TextStyle(color: theme.colorScheme.error))
                      else if (_verification == null)
                        const Center(child: CircularProgressIndicator.adaptive())
                      else ...[
                        _Tableau(sauvegarde: _sauvegarde, base: _verification!.compteurs),
                        const SizedBox(height: 12),
                        _Controle(
                          ok: _verification!.integrite,
                          texte: 'Intégrité de la base',
                        ),
                        _Controle(
                          ok: _verification!.cles,
                          texte: 'Cohérence des liens entre données',
                        ),
                        if (!_verification!.saine)
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              'La base restaurée n\'est pas saine : la confirmation est '
                              'impossible. Annulez pour retrouver vos données précédentes.',
                              style: TextStyle(color: theme.colorScheme.error),
                            ),
                          )
                        else if (_ecart)
                          CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            controlAffinity: ListTileControlAffinity.leading,
                            value: _ecartAccepte,
                            onChanged: (v) => setState(() => _ecartAccepte = v ?? false),
                            title: const Text(
                              'Je constate un écart entre la sauvegarde et la base '
                              'restaurée et je veux confirmer malgré tout.',
                            ),
                          ),
                      ],
                      const SizedBox(height: 20),
                      FilledButton(
                        onPressed: _peutConfirmer ? _confirmer : null,
                        child: const Text('Confirmer la restauration'),
                      ),
                      const SizedBox(height: 8),
                      OutlinedButton(
                        onPressed: _occupe || _service == null ? null : _annuler,
                        child: const Text('Annuler et revenir à l\'état précédent'),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class _Tableau extends StatelessWidget {
  const _Tableau({required this.sauvegarde, required this.base});

  final CompteursSauvegarde? sauvegarde;
  final CompteursSauvegarde base;

  @override
  Widget build(BuildContext context) {
    final s = sauvegarde?.toJson();
    final b = base.toJson();
    const noms = {
      'patients': 'Patients',
      'traitements': 'Traitements',
      'bilans': 'Bilans',
      'modeles': 'Modèles',
      'scores': 'Scores',
      'fonds': 'Fonds de body chart',
      'medias': 'Médias',
    };
    final erreur = Theme.of(context).colorScheme.error;
    return Table(
      columnWidths: const {0: FlexColumnWidth(2), 1: FlexColumnWidth(1), 2: FlexColumnWidth(1)},
      children: [
        const TableRow(children: [
          Text(''),
          Text('Sauvegarde', style: TextStyle(fontWeight: FontWeight.w600)),
          Text('Base restaurée', style: TextStyle(fontWeight: FontWeight.w600)),
        ]),
        for (final e in noms.entries)
          TableRow(children: [
            Padding(padding: const EdgeInsets.symmetric(vertical: 3), child: Text(e.value)),
            Text(s == null ? '—' : '${s[e.key]}'),
            Text(
              '${b[e.key]}',
              style: s != null && s[e.key] != b[e.key]
                  ? TextStyle(color: erreur, fontWeight: FontWeight.w700)
                  : null,
            ),
          ]),
      ],
    );
  }
}

class _Controle extends StatelessWidget {
  const _Controle({required this.ok, required this.texte});

  final bool ok;
  final String texte;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return Row(
      children: [
        Icon(ok ? Icons.check_circle_outline : Icons.error_outline,
            color: ok ? c.primary : c.error, size: 20),
        const SizedBox(width: 8),
        Text(texte),
      ],
    );
  }
}

class _Fin extends StatelessWidget {
  const _Fin({required this.onQuitter});

  final VoidCallback onQuitter;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.undo, size: 40),
          const SizedBox(height: 12),
          const Text(
            'Restauration annulée. L\'état précédent est rétabli ; '
            'relancez l\'application.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: onQuitter, child: const Text('Fermer l\'application')),
        ],
      ),
    );
  }
}
