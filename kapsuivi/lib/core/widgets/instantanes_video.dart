import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:video_player/video_player.dart';
import '../theme/app_colors.dart';
import '../utils/video_android.dart';
import 'app_form_modal.dart';
import 'recadrage_image.dart' show ImageChoisie;

/// Choix d'images **depuis une vidéo** de l'appareil (Android) : l'utilisateur
/// choisit une vidéo (la dernière choisie pour ce patient est reprise
/// automatiquement), la parcourt et capture les images qu'il veut garder.
///
/// Retourne les images capturées (JPEG), dans l'ordre de capture, ou null si
/// l'utilisateur annule. Au plus [max] images ; côté le plus long : [maxCote].
///
/// La vidéo n'est jamais copiée ni enregistrée ; son URI n'est gardé qu'en
/// mémoire ([derniereVideoProvider]) pour [patientUuid].
Future<List<ImageChoisie>?> choisirInstantanesVideo(
  BuildContext context,
  WidgetRef ref, {
  required String patientUuid,
  required int max,
  int maxCote = 1600,
}) async {
  if (max <= 0) return const [];
  final memoire = ref.read(derniereVideoProvider);
  var uri = memoire != null && memoire.patientUuid == patientUuid
      ? memoire.uri
      : null;
  if (uri == null) {
    uri = await VideoAndroid.choisir();
    if (uri == null) return null; // annulé
    ref.read(derniereVideoProvider.notifier).state =
        (patientUuid: patientUuid, uri: uri);
  }
  if (!context.mounted) return null;
  return showAppFormModal<List<ImageChoisie>>(
    context: context,
    title: 'Depuis une vidéo',
    maxWidth: 900,
    // Le lecteur gère sa propre hauteur.
    scrollable: false,
    body: (_) => InstantanesVideo(
      uriInitial: uri!,
      max: max,
      maxCote: maxCote,
      onVideoChoisie: (nouvelle) => ref
          .read(derniereVideoProvider.notifier)
          .state = (patientUuid: patientUuid, uri: nouvelle),
    ),
  );
}

/// Contenu du modal : lecteur, navigation image par image, capture, vignettes
/// des images retenues (retirables) et bouton « Terminer ».
class InstantanesVideo extends StatefulWidget {
  const InstantanesVideo({
    super.key,
    required this.uriInitial,
    required this.max,
    this.maxCote = 1600,
    this.onVideoChoisie,
  });

  final String uriInitial;
  final int max;
  final int maxCote;

  /// Appelé quand l'utilisateur remplace la vidéo (pour la mémoriser).
  final ValueChanged<String>? onVideoChoisie;

  @override
  State<InstantanesVideo> createState() => _InstantanesVideoState();
}

class _InstantanesVideoState extends State<InstantanesVideo> {
  /// Durée d'une image pour les boutons « image précédente / suivante » (la
  /// cadence réelle n'est pas connue : 30 images par seconde).
  static const Duration _pasImage = Duration(milliseconds: 33);
  static const Duration _pasSeconde = Duration(seconds: 1);

  late String _uri = widget.uriInitial;
  VideoPlayerController? _lecteur;
  bool _pret = false;
  String? _erreur;
  bool _capture = false;
  final List<Uint8List> _captures = [];

  /// Position pendant un glissement du curseur (null = suit la lecture).
  double? _glisse;

  @override
  void initState() {
    super.initState();
    _ouvrir();
  }

  @override
  void dispose() {
    _lecteur?.dispose();
    super.dispose();
  }

  Future<void> _ouvrir() async {
    final ancien = _lecteur;
    setState(() {
      _lecteur = null;
      _pret = false;
      _erreur = null;
    });
    // Libération de l'ancien lecteur en arrière-plan : le nouveau n'a pas à
    // l'attendre.
    if (ancien != null) unawaited(ancien.dispose());
    final lecteur = VideoPlayerController.contentUri(Uri.parse(_uri));
    try {
      await lecteur.initialize();
      await lecteur.setLooping(false);
    } catch (_) {
      // Sans attente : après un échec d'initialisation, dispose peut ne
      // jamais se terminer et bloquerait l'affichage du message.
      unawaited(lecteur.dispose());
      if (mounted) {
        setState(() => _erreur = 'Cette vidéo est illisible ou n\'est plus '
            'accessible. Choisissez-en une autre.');
      }
      return;
    }
    if (!mounted) {
      unawaited(lecteur.dispose());
      return;
    }
    setState(() {
      _lecteur = lecteur;
      _pret = true;
    });
  }

  Future<void> _changerVideo() async {
    final nouvelle = await VideoAndroid.choisir();
    if (nouvelle == null || !mounted) return;
    _uri = nouvelle;
    widget.onVideoChoisie?.call(nouvelle);
    await _ouvrir();
  }

  Duration get _duree => _lecteur?.value.duration ?? Duration.zero;

  Future<void> _aller(Duration cible) async {
    final l = _lecteur;
    if (l == null) return;
    final borne = Duration(
        milliseconds: cible.inMilliseconds.clamp(0, _duree.inMilliseconds));
    await l.pause();
    await l.seekTo(borne);
  }

  Future<void> _pas(Duration delta) async {
    final l = _lecteur;
    if (l == null) return;
    await _aller(l.value.position + delta);
  }

  Future<void> _basculerLecture() async {
    final l = _lecteur;
    if (l == null) return;
    if (l.value.isPlaying) {
      await l.pause();
    } else {
      // Relire depuis le début si on est à la fin.
      if (l.value.position >= _duree) await l.seekTo(Duration.zero);
      await l.play();
    }
  }

  Future<void> _capturer() async {
    final l = _lecteur;
    if (l == null || _capture || _captures.length >= widget.max) return;
    setState(() {
      _capture = true;
      _erreur = null;
    });
    try {
      await l.pause();
      final position = await l.position ?? l.value.position;
      final octets = await VideoAndroid.instantane(_uri, position,
          maxCote: widget.maxCote);
      if (mounted) setState(() => _captures.add(octets));
    } catch (_) {
      if (mounted) {
        setState(() => _erreur = 'Impossible de capturer cette image.');
      }
    } finally {
      if (mounted) setState(() => _capture = false);
    }
  }

  static String _format(Duration d) {
    final ms = d.inMilliseconds;
    final minutes = ms ~/ 60000;
    final secondes = (ms % 60000) / 1000;
    return '$minutes:${secondes.toStringAsFixed(1).padLeft(4, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final complet = _captures.length >= widget.max;
    final hauteurVideo = MediaQuery.sizeOf(context).height * 0.42;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: hauteurVideo,
          child: ColoredBox(
            color: Colors.black,
            child: _pret
                ? Center(
                    child: AspectRatio(
                      aspectRatio: _lecteur!.value.aspectRatio,
                      child: VideoPlayer(_lecteur!),
                    ),
                  )
                : Center(
                    child: _erreur != null
                        ? Padding(
                            padding: const EdgeInsets.all(16),
                            child: Text(_erreur!,
                                textAlign: TextAlign.center,
                                style: const TextStyle(color: Colors.white)),
                          )
                        : const CircularProgressIndicator.adaptive(),
                  ),
          ),
        ),
        if (_pret) _commandes(context),
        if (_pret && _erreur != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(_erreur!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.error)),
          ),
        const SizedBox(height: 8),
        _vignettes(context),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              TextButton.icon(
                onPressed: _capture ? null : _changerVideo,
                icon: const Icon(Icons.video_library_outlined),
                label: const Text('Changer de vidéo'),
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  OutlinedButton.icon(
                    onPressed:
                        _pret && !_capture && !complet ? _capturer : null,
                    icon: _capture
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.photo_camera_outlined),
                    label: Text(complet
                        ? 'Maximum atteint (${widget.max})'
                        : 'Capturer cette image'),
                  ),
                  FilledButton(
                    onPressed: _captures.isEmpty || _capture
                        ? null
                        : () => Navigator.pop(context, [
                              for (final o in _captures) (octets: o, ext: 'jpg'),
                            ]),
                    child: Text(_captures.isEmpty
                        ? 'Terminer'
                        : 'Terminer (${_captures.length})'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _commandes(BuildContext context) {
    final l = _lecteur!;
    return ValueListenableBuilder<VideoPlayerValue>(
      valueListenable: l,
      builder: (context, valeur, _) {
        final total = valeur.duration.inMilliseconds;
        final position = (_glisse ?? valeur.position.inMilliseconds.toDouble())
            .clamp(0.0, total <= 0 ? 1.0 : total.toDouble());
        return Column(
          children: [
            Row(
              children: [
                IconButton(
                  tooltip: valeur.isPlaying ? 'Pause' : 'Lecture',
                  icon: Icon(
                      valeur.isPlaying ? Icons.pause : Icons.play_arrow),
                  onPressed: _basculerLecture,
                ),
                Expanded(
                  child: Slider(
                    min: 0,
                    max: total <= 0 ? 1.0 : total.toDouble(),
                    value: position,
                    onChanged: (v) => setState(() => _glisse = v),
                    onChangeEnd: (v) async {
                      await _aller(Duration(milliseconds: v.round()));
                      if (mounted) setState(() => _glisse = null);
                    },
                  ),
                ),
                Text(
                  '${_format(Duration(milliseconds: position.round()))} / '
                  '${_format(valeur.duration)}',
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            ),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 4,
              children: [
                _boutonPas('−1 s', 'Reculer d\'une seconde', -_pasSeconde),
                _boutonPas('−1 image', 'Image précédente', -_pasImage),
                _boutonPas('+1 image', 'Image suivante', _pasImage),
                _boutonPas('+1 s', 'Avancer d\'une seconde', _pasSeconde),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _boutonPas(String libelle, String infobulle, Duration delta) =>
      Tooltip(
        message: infobulle,
        child: TextButton(
          onPressed: _capture ? null : () => _pas(delta),
          child: Text(libelle),
        ),
      );

  Widget _vignettes(BuildContext context) {
    if (_captures.isEmpty) {
      return Text(
        'Placez la vidéo sur l\'image voulue puis capturez-la '
        '(${widget.max} au plus).',
        textAlign: TextAlign.center,
        style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
      );
    }
    return SizedBox(
      height: 84,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: _captures.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) => SizedBox(
          width: 84,
          height: 84,
          child: Stack(
            children: [
              Positioned.fill(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.memory(_captures[i],
                      key: ValueKey('capture-$i-${_captures[i].length}'),
                      fit: BoxFit.cover,
                      cacheWidth: 200,
                      gaplessPlayback: true),
                ),
              ),
              Positioned(
                top: 2,
                right: 2,
                child: IconButton(
                  tooltip: 'Retirer cette image',
                  iconSize: 16,
                  visualDensity: VisualDensity.compact,
                  style: IconButton.styleFrom(
                      backgroundColor: Colors.black54,
                      foregroundColor: Colors.white,
                      minimumSize: const Size.square(26),
                      padding: EdgeInsets.zero),
                  icon: const Icon(Icons.close),
                  onPressed: () => setState(() => _captures.removeAt(i)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
