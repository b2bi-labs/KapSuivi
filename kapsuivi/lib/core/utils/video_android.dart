import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Vidéo de l'appareil dont on extrait des images (Android seulement). Rien
/// n'est copié ni enregistré : la vidéo reste dans la galerie, lue par son URI
/// `content://`. Canal natif `fr.kapsuivi/video` (`VideoCanal.kt`).
class VideoAndroid {
  const VideoAndroid._();

  static const MethodChannel _canal = MethodChannel('fr.kapsuivi/video');

  /// L'option « Depuis une vidéo » n'existe que sur Android.
  static bool get disponible => !kIsWeb && Platform.isAndroid;

  /// Ouvre le sélecteur de vidéos du système. Retourne l'URI choisi, ou null si
  /// l'utilisateur annule.
  static Future<String?> choisir() => _canal.invokeMethod<String>('choisir');

  /// Image (JPEG) de la vidéo [uri] à [position], côté le plus long ramené à
  /// [maxCote] pixels. Lève une [PlatformException] si la vidéo est illisible
  /// ou plus accessible.
  static Future<Uint8List> instantane(
    String uri,
    Duration position, {
    int maxCote = 1600,
    int qualite = 88,
  }) async {
    final octets = await _canal.invokeMethod<Uint8List>('instantane', {
      'uri': uri,
      'positionUs': position.inMicroseconds,
      'maxCote': maxCote,
      'qualite': qualite,
    });
    if (octets == null) {
      throw PlatformException(code: 'INSTANTANE', message: 'Image vide.');
    }
    return octets;
  }
}

/// Dernière vidéo choisie, **en mémoire seulement** (jamais écrite, ni elle ni
/// son URI) : reprise automatiquement tant que l'on reste sur le même patient,
/// oubliée à la fermeture de l'application.
typedef VideoMemorisee = ({String patientUuid, String uri});

final derniereVideoProvider = StateProvider<VideoMemorisee?>((ref) => null);
