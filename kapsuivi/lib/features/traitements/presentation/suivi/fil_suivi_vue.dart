import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/widgets/app_form_modal.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../data/repositories/suivi_repository.dart';
import '../../domain/fil_suivi.dart';
import 'barre_saisie.dart';
import 'bulles.dart';
import 'modifier_note_form.dart';

/// Le **fil** de l'onglet Suivi (spec `suivi`, R2 à R4) : notes envoyées (à
/// droite) et événements reçus (à gauche), du plus ancien au plus récent, puis
/// la barre de saisie. Le fil défile vers le bas à l'arrivée d'un message.
class FilSuiviVue extends ConsumerStatefulWidget {
  const FilSuiviVue({
    super.key,
    required this.traitementUuid,
    required this.onOuvrirBilan,
    required this.onOuvrirCourbes,
  });

  final String traitementUuid;

  /// Clic sur un événement de bilan : ouvre le bilan (R3.4).
  final ValueChanged<String> onOuvrirBilan;

  /// Clic sur un événement de mesure : ouvre le panneau des courbes sur le champ
  /// (R3.4). Reçoit l'événement (lignée et libellé).
  final ValueChanged<EvenementMesure> onOuvrirCourbes;

  @override
  ConsumerState<FilSuiviVue> createState() => _FilSuiviVueState();
}

class _FilSuiviVueState extends ConsumerState<FilSuiviVue> {
  final _defilement = ScrollController();
  int _nombre = -1; // -1 : fil pas encore affiché

  @override
  void dispose() {
    _defilement.dispose();
    super.dispose();
  }

  /// Descend en bas du fil après le prochain affichage.
  void _descendre({required bool animer}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_defilement.hasClients) return;
      final bas = _defilement.position.maxScrollExtent;
      if (animer) {
        _defilement.animateTo(bas,
            duration: const Duration(milliseconds: 200), curve: Curves.easeOut);
      } else {
        _defilement.jumpTo(bas);
      }
    });
  }

  Future<void> _modifier(NoteFil note) {
    return showAppFormModal<void>(
      context: context,
      title: 'Modifier la note',
      body: (_) => ModifierNoteForm(
          traitementUuid: widget.traitementUuid, note: note),
    );
  }

  Future<void> _supprimer(NoteFil note) async {
    final messenger = ScaffoldMessenger.of(context);
    final confirme = await showAdaptiveDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog.adaptive(
        title: const Text('Supprimer cette note ?'),
        content: Text(note.photoId == null
            ? 'La note sera supprimée définitivement.'
            : 'La note et sa photo seront supprimées définitivement.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Annuler')),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (confirme != true) return;
    try {
      await ref.read(suiviRepositoryProvider).supprimerNote(note.uuid);
    } catch (_) {
      showAppSnackBar(messenger, 'Impossible de supprimer la note.',
          type: TypeMessage.erreur);
    }
  }

  @override
  Widget build(BuildContext context) {
    final fil = ref.watch(filSuiviProvider(widget.traitementUuid));

    // Premier affichage : directement en bas ; ensuite, seulement si un message
    // arrive (une suppression ou une modification ne déplace pas la lecture).
    ref.listen(filSuiviProvider(widget.traitementUuid), (_, suivant) {
      final items = suivant.valueOrNull;
      if (items == null) return;
      if (_nombre == -1) {
        _descendre(animer: false);
      } else if (items.length > _nombre) {
        _descendre(animer: true);
      }
      _nombre = items.length;
    });

    return Column(
      children: [
        Expanded(
          child: fil.when(
            loading: () =>
                const Center(child: CircularProgressIndicator.adaptive()),
            error: (_, _) =>
                const Center(child: Text('Une erreur est survenue.')),
            data: (items) {
              if (_nombre == -1) {
                // Cas où le flux a déjà une valeur au premier build.
                _nombre = items.length;
                _descendre(animer: false);
              }
              if (items.isEmpty) return const _FilVide();
              // Un séparateur de jour devant le premier message de chaque
              // journée (jour civil local).
              final maintenant = DateTime.now();
              final lignes = <Object>[];
              for (var i = 0; i < items.length; i++) {
                if (i == 0 || !memeJourCivil(items[i - 1].date, items[i].date)) {
                  lignes.add(items[i].date);
                }
                lignes.add(items[i]);
              }
              return ListView.separated(
                controller: _defilement,
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                itemCount: lignes.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, i) => switch (lignes[i]) {
                  final DateTime jour => SeparateurJour(
                      key: ValueKey(
                          'jour-${jour.toLocal().toIso8601String().substring(0, 10)}'),
                      date: jour,
                      maintenant: maintenant,
                    ),
                  final NoteFil n => BulleNote(
                      key: ValueKey(n.cle),
                      note: n,
                      onModifier: () => _modifier(n),
                      onSupprimer: () => _supprimer(n),
                    ),
                  final EvenementBilan e => BulleEvenement(
                      key: ValueKey(e.cle),
                      evenement: e,
                      onTap: () => widget.onOuvrirBilan(e.bilanUuid),
                    ),
                  final EvenementMesure e => BulleEvenement(
                      key: ValueKey(e.cle),
                      evenement: e,
                      onTap: () => widget.onOuvrirCourbes(e),
                    ),
                  _ => const SizedBox.shrink(),
                },
              );
            },
          ),
        ),
        BarreSaisie(traitementUuid: widget.traitementUuid),
      ],
    );
  }
}

class _FilVide extends StatelessWidget {
  const _FilVide();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.forum_outlined, size: 56, color: Colors.grey.shade300),
            const SizedBox(height: 12),
            Text('Aucun message',
                style: TextStyle(color: Colors.grey.shade500, fontSize: 15)),
            const SizedBox(height: 4),
            Text(
              'Vos notes et les événements du traitement apparaissent ici',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade400, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}
