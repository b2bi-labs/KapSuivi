import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/orthographe/champ_orthographe.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../data/repositories/suivi_repository.dart';
import '../../domain/fil_suivi.dart';
import 'choisir_photos.dart';
import 'photo_suivi.dart';

/// Formulaire de **modification** d'une note envoyée (spec `suivi`, R4.6) : le
/// texte, et la photo (remplacée ou retirée). La note garde sa place dans le
/// fil. Elle doit conserver du texte ou une photo (R4.5).
class ModifierNoteForm extends ConsumerStatefulWidget {
  const ModifierNoteForm({
    super.key,
    required this.traitementUuid,
    required this.note,
  });

  final String traitementUuid;
  final NoteFil note;

  @override
  ConsumerState<ModifierNoteForm> createState() => _ModifierNoteFormState();
}

class _ModifierNoteFormState extends ConsumerState<ModifierNoteForm> {
  late final _texte = ControleurOrthographe(text: widget.note.texte ?? '');

  /// Nouvelle photo choisie (remplace l'actuelle).
  Uint8List? _nouvellePhoto;

  /// La photo actuelle est retirée.
  bool _retiree = false;
  bool _enregistrement = false;

  @override
  void initState() {
    super.initState();
    _texte.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _texte.dispose();
    super.dispose();
  }

  bool get _aPhoto =>
      _nouvellePhoto != null || (widget.note.photoId != null && !_retiree);

  /// Au moins du texte ou une photo (R4.5).
  bool get _valide => _texte.text.trim().isNotEmpty || _aPhoto;

  Future<void> _remplacer() async {
    final choisies = await choisirPhotosSuivi(context, ref,
        traitementUuid: widget.traitementUuid, max: 1);
    if (!mounted || choisies.isEmpty) return;
    setState(() {
      _nouvellePhoto = choisies.first;
      _retiree = false;
    });
  }

  Future<void> _enregistrer() async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _enregistrement = true);
    try {
      await ref.read(suiviRepositoryProvider).modifierNote(
            widget.note.uuid,
            texte: _texte.text,
            nouvellePhoto: _nouvellePhoto,
            retirerPhoto: _retiree && _nouvellePhoto == null,
          );
      navigator.pop();
    } catch (_) {
      if (!mounted) return;
      setState(() => _enregistrement = false);
      showAppSnackBar(messenger, 'Impossible de modifier la note.',
          type: TypeMessage.erreur);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_nouvellePhoto != null)
          Align(
            alignment: Alignment.centerLeft,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.memory(_nouvellePhoto!,
                  width: 200, height: 150, fit: BoxFit.cover, cacheWidth: 400),
            ),
          )
        else if (widget.note.photoId != null && !_retiree)
          Align(
            alignment: Alignment.centerLeft,
            child: PhotoSuivi(photoId: widget.note.photoId!, ouvrable: false),
          ),
        if (_aPhoto || widget.note.photoId != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Wrap(
              spacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: _remplacer,
                  icon: const Icon(Icons.swap_horiz),
                  label: Text(_aPhoto ? 'Remplacer la photo' : 'Ajouter une photo'),
                ),
                if (_aPhoto)
                  OutlinedButton.icon(
                    onPressed: () => setState(() {
                      _nouvellePhoto = null;
                      _retiree = true;
                    }),
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Retirer la photo'),
                  ),
              ],
            ),
          )
        else
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              onPressed: _remplacer,
              icon: const Icon(Icons.add_a_photo_outlined),
              label: const Text('Ajouter une photo'),
            ),
          ),
        const SizedBox(height: 12),
        ChampOrthographe(
          child: TextField(
            controller: _texte,
            autofocus: true,
            minLines: 3,
            maxLines: 10,
            keyboardType: TextInputType.multiline,
            textInputAction: TextInputAction.newline,
            textCapitalization: TextCapitalization.sentences,
            contextMenuBuilder: menuContextuelOrthographe,
            decoration: const InputDecoration(hintText: 'Texte de la note'),
          ),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: _valide && !_enregistrement ? _enregistrer : null,
          icon: const Icon(Icons.check),
          label: const Text('Enregistrer'),
        ),
      ],
    );
  }
}
