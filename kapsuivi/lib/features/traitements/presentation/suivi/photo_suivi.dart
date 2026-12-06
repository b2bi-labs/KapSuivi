import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/widgets/app_form_modal.dart';
import '../../data/repositories/suivi_repository.dart';

/// Photo d'une note de suivi : déchiffrée **en mémoire** à l'affichage
/// ([photoSuiviProvider]), jamais écrite en clair. Vignette de [largeur] ×
/// [hauteur] ; un clic l'ouvre en grand dans un modal (si [ouvrable]).
class PhotoSuivi extends ConsumerWidget {
  const PhotoSuivi({
    super.key,
    required this.photoId,
    this.largeur = 200,
    this.hauteur = 150,
    this.ouvrable = true,
  });

  final String photoId;
  final double largeur;
  final double hauteur;
  final bool ouvrable;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final photo = ref.watch(photoSuiviProvider(photoId));
    final contenu = photo.when(
      loading: () => const Center(
          child: SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator.adaptive(strokeWidth: 2))),
      error: (_, _) => const _Indisponible(),
      data: (octets) => octets == null
          ? const _Indisponible()
          : Image.memory(
              octets,
              fit: BoxFit.cover,
              gaplessPlayback: true,
              // Vignette : décodée à sa taille d'affichage seulement.
              cacheWidth: (largeur * 2).round(),
              errorBuilder: (_, _, _) => const _Indisponible(),
            ),
    );
    final vignette = ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: SizedBox(
        width: largeur,
        height: hauteur,
        child: ColoredBox(color: Colors.grey.shade200, child: contenu),
      ),
    );
    if (!ouvrable) return vignette;
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      mouseCursor: SystemMouseCursors.click,
      onTap: () => _ouvrir(context, ref),
      child: vignette,
    );
  }

  Future<void> _ouvrir(BuildContext context, WidgetRef ref) {
    return showAppFormModal<void>(
      context: context,
      title: 'Photo',
      maxWidth: 900,
      // La visionneuse gère son zoom : hauteur bornée, sans défilement.
      scrollable: false,
      body: (ctx) => SizedBox(
        height: MediaQuery.sizeOf(ctx).height * 0.7,
        child: Consumer(builder: (context, ref, _) {
          final octets = ref.watch(photoSuiviProvider(photoId)).valueOrNull;
          if (octets == null) return const _Indisponible();
          return InteractiveViewer(
            maxScale: 5,
            child: Center(child: Image.memory(octets, fit: BoxFit.contain)),
          );
        }),
      ),
    );
  }
}

class _Indisponible extends StatelessWidget {
  const _Indisponible();

  @override
  Widget build(BuildContext context) => Center(
        child: Icon(Icons.broken_image_outlined, color: Colors.grey.shade500),
      );
}
