import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/orthographe/champ_orthographe.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../data/repositories/suivi_repository.dart';
import 'choisir_photos.dart';

/// Barre de saisie du fil (spec `suivi`, R4) : bouton **+** (menu Photo /
/// Prise de mesure), champ multiligne et bouton d'envoi.
///
/// - L'envoi exige du texte ou une photo (R4.5).
/// - Plusieurs photos s'envoient comme **plusieurs messages** (R4.4) : le texte
///   saisi accompagne la première, les suivantes partent seules, dans l'ordre.
/// - **Prise de mesure** est visible mais sans action (R4.9) : elle relève des
///   prises de valeur hors bilan, à spécifier.
class BarreSaisie extends ConsumerStatefulWidget {
  const BarreSaisie({super.key, required this.traitementUuid});

  final String traitementUuid;

  @override
  ConsumerState<BarreSaisie> createState() => _BarreSaisieState();
}

class _BarreSaisieState extends ConsumerState<BarreSaisie> {
  final _texte = ControleurOrthographe();
  final List<Uint8List> _photos = [];
  bool _envoi = false;

  @override
  void initState() {
    super.initState();
    _texte.addListener(_surChangement);
  }

  @override
  void dispose() {
    _texte.removeListener(_surChangement);
    _texte.dispose();
    super.dispose();
  }

  // Le bouton d'envoi suit la présence de texte.
  void _surChangement() => setState(() {});

  bool get _peutEnvoyer =>
      !_envoi && (_texte.text.trim().isNotEmpty || _photos.isNotEmpty);

  Future<void> _ajouterPhotos() async {
    final choisies = await choisirPhotosSuivi(context, ref,
        traitementUuid: widget.traitementUuid,
        max: photosMaxParEnvoi - _photos.length);
    if (!mounted || choisies.isEmpty) return;
    setState(() => _photos.addAll(choisies));
  }

  Future<void> _envoyer() async {
    if (!_peutEnvoyer) return;
    final messenger = ScaffoldMessenger.of(context);
    final repo = ref.read(suiviRepositoryProvider);
    final texte = _texte.text;
    final photos = [..._photos];
    setState(() => _envoi = true);
    try {
      if (photos.isEmpty) {
        await repo.envoyerNote(widget.traitementUuid, texte: texte);
      } else {
        // Le texte accompagne la première photo, chaque autre photo est un
        // message distinct (R4.4).
        await repo.envoyerNote(widget.traitementUuid,
            texte: texte, photo: photos.first);
        for (final p in photos.skip(1)) {
          await repo.envoyerNote(widget.traitementUuid, photo: p);
        }
      }
      if (!mounted) return;
      _texte.clear();
      setState(() {
        _photos.clear();
        _envoi = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _envoi = false);
      showAppSnackBar(messenger, 'Impossible d\'envoyer la note.',
          type: TypeMessage.erreur);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.surface,
      elevation: 3,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_photos.isNotEmpty)
                SizedBox(
                  height: 76,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _photos.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, i) => _PhotoEnAttente(
                      key: ObjectKey(_photos[i]),
                      octets: _photos[i],
                      onRetirer: () => setState(() => _photos.removeAt(i)),
                    ),
                  ),
                ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  PopupMenuButton<String>(
                    tooltip: 'Ajouter',
                    icon: const Icon(Icons.add_circle_outline),
                    onSelected: (v) {
                      if (v == 'photo') _ajouterPhotos();
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(
                        value: 'photo',
                        child: ListTile(
                          leading: Icon(Icons.add_a_photo_outlined),
                          title: Text('Photo'),
                        ),
                      ),
                      // Visible, sans action (spec suivi R4.9).
                      PopupMenuItem(
                        value: 'mesure',
                        enabled: false,
                        child: ListTile(
                          enabled: false,
                          leading: Icon(Icons.straighten_outlined),
                          title: Text('Prise de mesure'),
                          subtitle: Text('Bientôt disponible'),
                        ),
                      ),
                    ],
                  ),
                  Expanded(
                    child: ChampOrthographe(
                      child: TextField(
                        controller: _texte,
                        minLines: 1,
                        maxLines: 5,
                        // Multiligne : Entrée insère un saut de ligne.
                        keyboardType: TextInputType.multiline,
                        textInputAction: TextInputAction.newline,
                        textCapitalization: TextCapitalization.sentences,
                        contextMenuBuilder: menuContextuelOrthographe,
                        decoration: const InputDecoration(
                          hintText: 'Écrire une note…',
                          isDense: true,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  IconButton.filled(
                    tooltip: 'Envoyer',
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.accent,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: _peutEnvoyer ? _envoyer : null,
                    icon: _envoi
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator.adaptive(
                                strokeWidth: 2))
                        : const Icon(Icons.send),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Miniature d'une photo choisie, pas encore envoyée, avec sa croix de retrait.
class _PhotoEnAttente extends StatelessWidget {
  const _PhotoEnAttente({super.key, required this.octets, required this.onRetirer});

  final Uint8List octets;
  final VoidCallback onRetirer;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.memory(octets,
              width: 72, height: 72, fit: BoxFit.cover, cacheWidth: 144),
        ),
        Positioned(
          top: -6,
          right: -6,
          child: InkWell(
            onTap: onRetirer,
            customBorder: const CircleBorder(),
            child: Tooltip(
              message: 'Retirer la photo',
              child: Container(
                decoration: const BoxDecoration(
                    color: Colors.black54, shape: BoxShape.circle),
                padding: const EdgeInsets.all(2),
                child: const Icon(Icons.close, size: 14, color: Colors.white),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
