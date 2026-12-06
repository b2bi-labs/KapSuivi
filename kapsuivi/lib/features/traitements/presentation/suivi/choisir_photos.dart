import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart' show ImageSource;
import '../../../../core/utils/media_service.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/instantanes_video.dart';
import '../../../../core/widgets/recadrage_image.dart' show ImageChoisie;
import '../../data/repositories/traitement_repository.dart';

/// Nombre maximal de photos en attente dans la barre de saisie.
const int photosMaxParEnvoi = 10;

/// Propose la source (caméra, galerie, image extraite d'une vidéo sur Android),
/// puis renvoie les octets des images choisies (**1600 px, qualité 85**, comme
/// les photos de bilan, spec `suivi` R5.2). Liste vide si l'utilisateur
/// annule. Les images extraites d'une vidéo concernent le patient du
/// traitement [traitementUuid] ; la vidéo n'est jamais copiée.
Future<List<Uint8List>> choisirPhotosSuivi(
  BuildContext context,
  WidgetRef ref, {
  required String traitementUuid,
  required int max,
}) async {
  if (max <= 0) return const [];
  final messenger = ScaffoldMessenger.of(context);
  final choix =
      await MediaService.showSourcePicker(context, avecSuppression: false);
  if (choix.action != MediaPickerAction.camera &&
      choix.action != MediaPickerAction.gallery &&
      choix.action != MediaPickerAction.video) {
    return const [];
  }
  if (!context.mounted) return const [];
  try {
    List<ImageChoisie> images;
    var tronque = false;
    if (choix.action == MediaPickerAction.video) {
      final patient = await ref
          .read(traitementRepositoryProvider)
          .patientUuidDe(traitementUuid);
      if (patient == null || !context.mounted) return const [];
      images = await choisirInstantanesVideo(context, ref,
              patientUuid: patient, max: max) ??
          const [];
    } else {
      final source = choix.action == MediaPickerAction.camera
          ? ImageSource.camera
          : ImageSource.gallery;
      final choisies =
          await ref.read(mediaServiceProvider).choisirImages(source, max: max);
      images = choisies.images;
      tronque = choisies.tronque;
    }
    if (tronque) {
      showAppSnackBar(messenger, 'Seules les $max premières photos sont gardées.');
    }
    return [for (final i in images) i.octets];
  } catch (_) {
    showAppSnackBar(messenger, 'Impossible d\'ajouter la photo.',
        type: TypeMessage.erreur);
    return const [];
  }
}
