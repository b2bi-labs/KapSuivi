import 'dart:typed_data';

import 'package:crop_your_image/crop_your_image.dart';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import 'app_form_modal.dart';

/// Image choisie : octets et extension (minuscules, sans point).
typedef ImageChoisie = ({Uint8List octets, String ext});

/// Ce que l'utilisateur a décidé pour une image proposée au recadrage.
enum ActionRecadrage {
  /// Image recadrée ([ResultatRecadrage.octets]).
  recadree,

  /// Image gardée entière.
  entiere,

  /// Image gardée entière, ainsi que toutes les suivantes.
  toutesEntieres,

  /// Image écartée.
  ignoree,
}

class ResultatRecadrage {
  const ResultatRecadrage(this.action, [this.octets]);

  final ActionRecadrage action;

  /// Image recadrée (action [ActionRecadrage.recadree] seulement).
  final Uint8List? octets;
}

/// Propose de **recadrer** [image] dans un modal : zone de recadrage libre (ou
/// au [ratio] imposé, 1 pour un avatar), déplaçable et redimensionnable.
///
/// [suivantes] : nombre d'images encore à traiter après celle-ci ; au-delà de
/// zéro, le bouton « Garder toutes les suivantes entières » évite de répéter
/// l'opération. Fermer le modal (croix) écarte l'image.
///
/// [retouche] : recadrage d'une photo déjà enregistrée. Seuls « Annuler » et
/// « Recadrer » sont proposés (annuler laisse la photo telle quelle).
Future<ResultatRecadrage> recadrerImage(
  BuildContext context,
  Uint8List image, {
  double? ratio,
  int suivantes = 0,
  String titre = 'Recadrer la photo',
  bool retouche = false,
}) async {
  final resultat = await showAppFormModal<ResultatRecadrage>(
    context: context,
    title: titre,
    maxWidth: 760,
    // L'éditeur gère sa propre hauteur et ses gestes.
    scrollable: false,
    body: (_) => RecadrageImage(
        image: image, ratio: ratio, suivantes: suivantes, retouche: retouche),
  );
  return resultat ?? const ResultatRecadrage(ActionRecadrage.ignoree);
}

/// Propose le recadrage de chaque image de [images], l'une après l'autre.
/// Retourne les images retenues (recadrées ou entières), dans l'ordre.
Future<List<ImageChoisie>> recadrerSerie(
  BuildContext context,
  List<ImageChoisie> images, {
  double? ratio,
}) async {
  final retenues = <ImageChoisie>[];
  for (var i = 0; i < images.length; i++) {
    if (!context.mounted) break;
    final r = await recadrerImage(context, images[i].octets,
        ratio: ratio, suivantes: images.length - i - 1);
    switch (r.action) {
      case ActionRecadrage.recadree:
        retenues.add((octets: r.octets!, ext: images[i].ext));
      case ActionRecadrage.entiere:
        retenues.add(images[i]);
      case ActionRecadrage.toutesEntieres:
        retenues.addAll(images.skip(i));
        return retenues;
      case ActionRecadrage.ignoree:
        break;
    }
  }
  return retenues;
}

/// Contenu du modal de recadrage : l'image et ses boutons d'action.
class RecadrageImage extends StatefulWidget {
  const RecadrageImage({
    super.key,
    required this.image,
    this.ratio,
    this.suivantes = 0,
    this.retouche = false,
  });

  final Uint8List image;
  final double? ratio;
  final int suivantes;
  final bool retouche;

  @override
  State<RecadrageImage> createState() => _RecadrageImageState();
}

class _RecadrageImageState extends State<RecadrageImage> {
  final CropController _controleur = CropController();
  bool _prete = false;
  bool _enCours = false;
  String? _erreur;

  void _recadrer() {
    setState(() {
      _enCours = true;
      _erreur = null;
    });
    _controleur.crop();
  }

  void _resultat(CropResult r) {
    if (!mounted) return;
    switch (r) {
      case CropSuccess(:final croppedImage):
        Navigator.pop(context,
            ResultatRecadrage(ActionRecadrage.recadree, croppedImage));
      case CropFailure():
        setState(() {
          _enCours = false;
          _erreur = 'Impossible de recadrer cette image.';
        });
    }
  }

  void _terminer(ActionRecadrage action) =>
      Navigator.pop(context, ResultatRecadrage(action));

  @override
  Widget build(BuildContext context) {
    final hauteur = MediaQuery.sizeOf(context).height * 0.55;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: hauteur,
          child: Crop(
            image: widget.image,
            controller: _controleur,
            aspectRatio: widget.ratio,
            baseColor: Colors.black,
            maskColor: Colors.black54,
            progressIndicator: const Center(
                child: CircularProgressIndicator.adaptive()),
            onStatusChanged: (s) {
              if (s == CropStatus.ready && !_prete) {
                setState(() => _prete = true);
              }
            },
            onCropped: _resultat,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Déplacez ou redimensionnez le cadre, puis validez.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
        ),
        if (_erreur != null) ...[
          const SizedBox(height: 4),
          Text(_erreur!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.error)),
        ],
        Padding(
          padding: const EdgeInsets.all(12),
          child: Wrap(
            alignment: WrapAlignment.end,
            spacing: 8,
            runSpacing: 8,
            children: [
              TextButton(
                onPressed:
                    _enCours ? null : () => _terminer(ActionRecadrage.ignoree),
                child: Text(widget.retouche ? 'Annuler' : 'Ignorer cette photo'),
              ),
              if (widget.suivantes > 0)
                TextButton(
                  onPressed: _enCours
                      ? null
                      : () => _terminer(ActionRecadrage.toutesEntieres),
                  child: const Text('Garder toutes les suivantes entières'),
                ),
              if (!widget.retouche)
                OutlinedButton(
                  onPressed: _enCours
                      ? null
                      : () => _terminer(ActionRecadrage.entiere),
                  child: const Text('Garder entière'),
                ),
              FilledButton.icon(
                onPressed: _prete && !_enCours ? _recadrer : null,
                icon: _enCours
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.crop),
                label: const Text('Recadrer'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
