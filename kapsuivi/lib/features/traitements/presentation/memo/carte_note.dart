import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/orthographe/champ_orthographe.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_form_modal.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../data/repositories/traitement_repository.dart';
import 'carte_memo.dart';

/// Carte **Note** (spec `memo-suivi`, R5) : la note libre du traitement
/// (`traitements.notes_libres`). Toujours affichée, même vide, car elle est le
/// point d'entrée de la saisie (R3.4). Un clic ouvre l'édition dans un modal.
class CarteNote extends ConsumerWidget {
  const CarteNote({
    super.key,
    required this.traitementUuid,
    required this.note,
  });

  final String traitementUuid;

  /// Note enregistrée ; null ou vide = aucune.
  final String? note;

  bool get _vide => note == null || note!.trim().isEmpty;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return CarteMemo(
      titre: 'NOTE',
      icone: Icons.sticky_note_2_outlined,
      couleur: AppColors.accent,
      onTap: () => ouvrirEditionNote(context,
          traitementUuid: traitementUuid, note: note),
      action: const Icon(Icons.edit_outlined, size: 18, color: AppColors.accent),
      child: _vide
          ? Text('Touchez pour ajouter une note sur ce traitement',
              style: theme.textTheme.bodyMedium?.copyWith(
                  fontStyle: FontStyle.italic, color: Colors.grey.shade500))
          : Text(note!.trim(),
              maxLines: 8,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium),
    );
  }
}

/// Ouvre l'édition de la note dans un modal. Fermer sans valider annule la
/// modification (R5.2).
Future<void> ouvrirEditionNote(
  BuildContext context, {
  required String traitementUuid,
  required String? note,
}) {
  return showAppFormModal<void>(
    context: context,
    title: 'Note du traitement',
    body: (_) => NoteForm(traitementUuid: traitementUuid, initiale: note),
  );
}

/// Formulaire de la note : champ multiligne et bouton **Valider**, seul moyen
/// d'enregistrer. Pas de sauvegarde automatique.
class NoteForm extends ConsumerStatefulWidget {
  const NoteForm({super.key, required this.traitementUuid, this.initiale});

  final String traitementUuid;
  final String? initiale;

  @override
  ConsumerState<NoteForm> createState() => _NoteFormState();
}

class _NoteFormState extends ConsumerState<NoteForm> {
  late final _texte = ControleurOrthographe(text: widget.initiale ?? '');
  bool _enregistrement = false;

  @override
  void dispose() {
    _texte.dispose();
    super.dispose();
  }

  Future<void> _valider() async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _enregistrement = true);
    try {
      await ref
          .read(traitementRepositoryProvider)
          .updateNotesLibres(widget.traitementUuid, _texte.text);
      navigator.pop();
    } catch (_) {
      if (!mounted) return;
      setState(() => _enregistrement = false);
      showAppSnackBar(messenger, 'Impossible d\'enregistrer la note.',
          type: TypeMessage.erreur);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ChampOrthographe(
          child: TextField(
            controller: _texte,
            autofocus: true,
            minLines: 5,
            maxLines: 12,
            // Multiligne : Entrée insère un saut de ligne (règle design.md).
            keyboardType: TextInputType.multiline,
            textInputAction: TextInputAction.newline,
            textCapitalization: TextCapitalization.sentences,
            contextMenuBuilder: menuContextuelOrthographe,
            decoration: const InputDecoration(
              hintText: 'Rappels, précautions, éléments à garder en tête…',
              alignLabelWithHint: true,
            ),
          ),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: _enregistrement ? null : _valider,
          icon: const Icon(Icons.check),
          label: const Text('Valider'),
        ),
      ],
    );
  }
}
