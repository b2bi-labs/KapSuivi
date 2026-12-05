import 'dart:typed_data';

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart' show ImageSource;
import 'package:uuid/uuid.dart';
import '../../../../../core/utils/media_service.dart';
import '../../../../../core/widgets/app_form_modal.dart';
import '../../../../../core/widgets/app_snackbar.dart';
import '../../../../../core/widgets/instantanes_video.dart';
import '../../../../../core/widgets/recadrage_image.dart';
import '../../../../traitements/data/repositories/traitement_repository.dart';
import '../../../data/models/template_definition.dart';
import '../../../data/models/valeur_champ.dart';
import '../../../data/repositories/bilan_repository.dart';
import 'controleur_bilan.dart';

/// Octets déchiffrés d'une photo de bilan, par `id` (cache libéré avec la
/// dernière vignette affichée).
final photoBilanProvider =
    FutureProvider.autoDispose.family<Uint8List?, String>((ref, id) {
  return ref
      .watch(mediaServiceProvider)
      .readRelative(BilanRepository.cheminMedia(id));
});

/// Saisie d'un champ **photo** (R3.4, design §10.9) : grille de vignettes,
/// **4 photos au plus**. Les photos sont chiffrées dans `media/bilans/<id>.enc`
/// ; la valeur ne garde que `id` et `ext`. Écriture `discret`.
///
/// Un fichier n'est jamais modifié : une copie de bilan partage les mêmes
/// fichiers, et un fichier n'est supprimé que s'il n'est plus cité nulle part
/// ([ControleurBilan.retirerMedias]).
class PhotoSaisie extends ConsumerWidget {
  const PhotoSaisie({
    super.key,
    required this.controleur,
    required this.champ,
  });

  /// Nombre maximal de photos par champ.
  static const int maxPhotos = 4;

  final ControleurBilan controleur;
  final ChampModele champ;

  List<MediaRef> _courantes() {
    final v = controleur.valeurActuelle(champ.uuid);
    return v is ValeurMedias ? v.medias : const [];
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ValueListenableBuilder<ValeurChamp?>(
      valueListenable: controleur.valeur(champ.uuid),
      builder: (context, valeur, _) {
        final medias = valeur is ValeurMedias ? valeur.medias : const <MediaRef>[];
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (var i = 0; i < medias.length; i++)
              _Vignette(
                key: ValueKey('photo-${medias[i].id}'),
                media: medias[i],
                onOuvrir: () => _ouvrir(context, ref, i),
                onRetirer: () => _retirer(context, medias[i]),
              ),
            if (medias.length < maxPhotos)
              _Ajouter(
                restantes: maxPhotos - medias.length,
                onTap: () => _ajouter(context, ref),
              ),
          ],
        );
      },
    );
  }

  Future<void> _ajouter(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final choix = await MediaService.showSourcePicker(context,
        avecSuppression: false);
    if (choix.action != MediaPickerAction.camera &&
        choix.action != MediaPickerAction.gallery &&
        choix.action != MediaPickerAction.video) {
      return;
    }
    if (!context.mounted) return;
    final media = ref.read(mediaServiceProvider);
    try {
      final places = maxPhotos - _courantes().length;
      List<ImageChoisie> images;
      var tronque = false;
      if (choix.action == MediaPickerAction.video) {
        // Images extraites d'une vidéo de l'appareil (jamais copiée), pour le
        // patient de ce bilan.
        final patient = await ref
            .read(traitementRepositoryProvider)
            .patientUuidDe(controleur.traitementUuid);
        if (patient == null || !context.mounted) return;
        images = await choisirInstantanesVideo(context, ref,
                patientUuid: patient, max: places) ??
            const [];
      } else {
        final source = choix.action == MediaPickerAction.camera
            ? ImageSource.camera
            : ImageSource.gallery;
        final choisies = await media.choisirImages(source, max: places);
        images = choisies.images;
        tronque = choisies.tronque;
      }
      if (images.isEmpty || !context.mounted) return;
      final choisies = (images: images, tronque: tronque);
      final nouvelles = <MediaRef>[];
      for (final image in choisies.images) {
        final id = const Uuid().v4();
        await media.saveEncrypted(image.octets, BilanRepository.cheminMedia(id));
        nouvelles.add(MediaRef(id, image.ext));
      }
      // Valeur relue après l'attente : elle a pu changer entre-temps.
      final toutes = [..._courantes(), ...nouvelles].take(maxPhotos).toList();
      controleur.ecrire(champ.uuid, ValeurMedias(toutes));
      if (choisies.tronque) {
        showAppSnackBar(messenger,
            'Seules les $maxPhotos premières photos sont conservées.');
      }
    } catch (_) {
      showAppSnackBar(messenger, 'Impossible d\'ajouter la photo.',
          type: TypeMessage.erreur);
    }
  }

  Future<void> _retirer(BuildContext context, MediaRef m) async {
    final ok = await showAdaptiveDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog.adaptive(
        title: const Text('Retirer cette photo ?'),
        content: const Text('La photo sera retirée de ce bilan.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Annuler')),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Retirer'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final restantes = _courantes().where((x) => x.id != m.id).toList();
    controleur.ecrire(
        champ.uuid, restantes.isEmpty ? null : ValeurMedias(restantes));
    // Le fichier n'est supprimé qu'après l'écriture, et seulement s'il n'est
    // plus cité par une autre valeur (copie de bilan).
    await controleur.retirerMedias([m.id]);
  }

  /// Recadre une photo déjà enregistrée. Le fichier d'origine n'est jamais
  /// modifié (une copie de bilan peut le partager) : le résultat est un
  /// nouveau fichier qui remplace la référence, l'ancien n'est supprimé que
  /// s'il n'est plus cité nulle part.
  Future<void> _recadrer(
      BuildContext context, WidgetRef ref, MediaRef m) async {
    final messenger = ScaffoldMessenger.of(context);
    final media = ref.read(mediaServiceProvider);
    try {
      final octets =
          await media.readRelative(BilanRepository.cheminMedia(m.id));
      if (octets == null || !context.mounted) return;
      final r = await recadrerImage(context, octets, retouche: true);
      final recadree = r.octets;
      if (r.action != ActionRecadrage.recadree || recadree == null) return;
      final id = const Uuid().v4();
      await media.saveEncrypted(recadree, BilanRepository.cheminMedia(id));
      // Valeur relue après l'attente : elle a pu changer entre-temps.
      final courantes = _courantes();
      final i = courantes.indexWhere((x) => x.id == m.id);
      if (i < 0) {
        await controleur.retirerMedias([id]);
        return;
      }
      final maj = [...courantes];
      maj[i] = MediaRef(id, m.ext);
      controleur.ecrire(champ.uuid, ValeurMedias(maj));
      await controleur.retirerMedias([m.id]);
    } catch (_) {
      showAppSnackBar(messenger, 'Impossible de recadrer la photo.',
          type: TypeMessage.erreur);
    }
  }

  Future<void> _ouvrir(BuildContext context, WidgetRef ref, int index) {
    return showAppFormModal<void>(
      context: context,
      title: 'Photo',
      maxWidth: 900,
      // La visionneuse gère son propre défilement (PageView) : hauteur bornée.
      scrollable: false,
      body: (_) => SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.7,
        child: _Visionneuse(
          valeur: controleur.valeur(champ.uuid),
          indexInitial: index,
          onRecadrer: (m) => _recadrer(context, ref, m),
        ),
      ),
    );
  }
}

class _Vignette extends ConsumerWidget {
  const _Vignette({
    super.key,
    required this.media,
    required this.onOuvrir,
    required this.onRetirer,
  });

  static const double taille = 96;

  final MediaRef media;
  final VoidCallback onOuvrir;
  final VoidCallback onRetirer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final octets = ref.watch(photoBilanProvider(media.id));
    return SizedBox(
      width: taille,
      height: taille,
      child: Stack(
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: InkWell(
                onTap: onOuvrir,
                child: octets.when(
                  data: (b) => b == null
                      ? const _Indisponible()
                      : Image.memory(b,
                          fit: BoxFit.cover,
                          cacheWidth: 240,
                          gaplessPlayback: true,
                          errorBuilder: (_, _, _) => const _Indisponible()),
                  loading: () => const Center(
                      child: CircularProgressIndicator.adaptive()),
                  error: (_, _) => const _Indisponible(),
                ),
              ),
            ),
          ),
          Positioned(
            top: 2,
            right: 2,
            child: IconButton(
              tooltip: 'Retirer la photo',
              iconSize: 16,
              visualDensity: VisualDensity.compact,
              style: IconButton.styleFrom(
                  backgroundColor: Colors.black54,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.square(26),
                  padding: EdgeInsets.zero),
              icon: const Icon(Icons.close),
              onPressed: onRetirer,
            ),
          ),
        ],
      ),
    );
  }
}

class _Indisponible extends StatelessWidget {
  const _Indisponible();

  @override
  Widget build(BuildContext context) => Container(
        color: Colors.grey.shade200,
        alignment: Alignment.center,
        child: Icon(Icons.broken_image_outlined, color: Colors.grey.shade500),
      );
}

class _Ajouter extends StatelessWidget {
  const _Ajouter({required this.restantes, required this.onTap});

  final int restantes;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Container(
        width: _Vignette.taille,
        height: _Vignette.taille,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey.shade400),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_a_photo_outlined, color: Colors.grey.shade600),
            const SizedBox(height: 4),
            Text('Ajouter',
                style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
            Text('($restantes max)',
                style: TextStyle(color: Colors.grey.shade500, fontSize: 11)),
          ],
        ),
      ),
    );
  }
}

/// Visionneuse des photos d'un champ, dans `showAppFormModal` : défilement de
/// l'une à l'autre par **balayage** ou par les **boutons** gauche / droite,
/// pincement pour zoomer. Le balayage est suspendu tant que la photo est
/// zoomée (le glissement déplace alors l'image).
class _Visionneuse extends StatefulWidget {
  const _Visionneuse({
    required this.valeur,
    required this.indexInitial,
    required this.onRecadrer,
  });

  /// Valeur du champ : la liste suit les retraits et les recadrages.
  final ValueListenable<ValeurChamp?> valeur;
  final int indexInitial;
  final Future<void> Function(MediaRef) onRecadrer;

  @override
  State<_Visionneuse> createState() => _VisionneuseState();
}

class _VisionneuseState extends State<_Visionneuse> {
  late final PageController _pages =
      PageController(initialPage: widget.indexInitial);
  late int _index = widget.indexInitial;
  bool _zoomee = false;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _aller(int index) {
    _pages.animateToPage(index,
        duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ValeurChamp?>(
      valueListenable: widget.valeur,
      builder: (context, v, _) =>
          _contenu(context, v is ValeurMedias ? v.medias : const []),
    );
  }

  Widget _contenu(BuildContext context, List<MediaRef> medias) {
    final n = medias.length;
    if (n == 0) return const Center(child: Text('Aucune photo.'));
    final index = _index.clamp(0, n - 1);
    return Column(
      children: [
        Expanded(
          child: Stack(
            alignment: Alignment.center,
            children: [
              // La souris ne fait pas défiler une PageView par défaut : on
              // l'autorise (les boutons restent le moyen principal au bureau).
              ScrollConfiguration(
                behavior: ScrollConfiguration.of(context).copyWith(
                  dragDevices: {
                    PointerDeviceKind.touch,
                    PointerDeviceKind.mouse,
                    PointerDeviceKind.stylus,
                    PointerDeviceKind.trackpad,
                  },
                ),
                child: PageView.builder(
                  controller: _pages,
                  itemCount: n,
                  physics: _zoomee
                      ? const NeverScrollableScrollPhysics()
                      : const PageScrollPhysics(),
                  onPageChanged: (i) => setState(() {
                    _index = i;
                    _zoomee = false;
                  }),
                  itemBuilder: (_, i) => _PagePhoto(
                    key: ValueKey(medias[i].id),
                    media: medias[i],
                    onZoom: (z) {
                      if (z != _zoomee && i == index) {
                        setState(() => _zoomee = z);
                      }
                    },
                  ),
                ),
              ),
              if (n > 1) ...[
                Align(
                  alignment: Alignment.centerLeft,
                  child: _FlecheNavigation(
                    icone: Icons.chevron_left,
                    tooltip: 'Photo précédente',
                    onPressed: index > 0 ? () => _aller(index - 1) : null,
                  ),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: _FlecheNavigation(
                    icone: Icons.chevron_right,
                    tooltip: 'Photo suivante',
                    onPressed:
                        index < n - 1 ? () => _aller(index + 1) : null,
                  ),
                ),
              ],
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 16,
            children: [
              if (n > 1)
                Text('${index + 1} / $n',
                    style: TextStyle(color: Colors.grey.shade600)),
              OutlinedButton.icon(
                onPressed: () => widget.onRecadrer(medias[index]),
                icon: const Icon(Icons.crop),
                label: const Text('Recadrer'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FlecheNavigation extends StatelessWidget {
  const _FlecheNavigation({
    required this.icone,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icone;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
        tooltip: tooltip,
        icon: Icon(icone),
        iconSize: 32,
        style: IconButton.styleFrom(
          backgroundColor: Colors.black45,
          foregroundColor: Colors.white,
          disabledBackgroundColor: Colors.black12,
          disabledForegroundColor: Colors.white38,
        ),
        onPressed: onPressed,
      );
}

/// Une photo zoomable ; signale quand elle est agrandie.
class _PagePhoto extends ConsumerStatefulWidget {
  const _PagePhoto({super.key, required this.media, required this.onZoom});

  final MediaRef media;
  final ValueChanged<bool> onZoom;

  @override
  ConsumerState<_PagePhoto> createState() => _PagePhotoState();
}

class _PagePhotoState extends ConsumerState<_PagePhoto> {
  final TransformationController _transfo = TransformationController();

  @override
  void initState() {
    super.initState();
    _transfo.addListener(
        () => widget.onZoom(_transfo.value.getMaxScaleOnAxis() > 1.01));
  }

  @override
  void dispose() {
    _transfo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final octets = ref.watch(photoBilanProvider(widget.media.id));
    return octets.when(
      data: (b) => b == null
          ? const Center(child: Text('Photo introuvable.'))
          : InteractiveViewer(
              transformationController: _transfo,
              maxScale: 5,
              child: Center(child: Image.memory(b, fit: BoxFit.contain)),
            ),
      loading: () => const Center(child: CircularProgressIndicator.adaptive()),
      error: (_, _) => const Center(child: Text('Photo illisible.')),
    );
  }
}
