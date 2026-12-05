import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../constants/app_constants.dart';
import 'service_orthographe.dart';

/// Lecture / écriture du réglage « correction orthographique ».
///
/// Réglage **propre à l'appareil** : stocké dans le secure storage, hors base,
/// et jamais synchronisé (spec synchronisation R10.3). Activé par défaut.
class OrthographeStore {
  const OrthographeStore();

  static const _storage = FlutterSecureStorage(
    // resetOnError à false : voir EncryptionService.
    aOptions: AndroidOptions(resetOnError: false),
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
  );

  /// Réglage enregistré (`true` s'il n'y en a pas, ou si la lecture échoue :
  /// il ne doit jamais bloquer le démarrage).
  Future<bool> charger() async {
    try {
      final valeur = await _storage.read(key: AppConstants.keyOrthographe);
      return valeur != '0';
    } catch (_) {
      return true;
    }
  }

  Future<void> enregistrer(bool actif) async {
    try {
      await _storage.write(
          key: AppConstants.keyOrthographe, value: actif ? '1' : '0');
    } catch (_) {
      // Non bloquant : le réglage reste appliqué pour la session en cours.
    }
  }
}

/// Correction orthographique active ou non ; chaque changement est enregistré
/// et appliqué au service.
class OrthographeNotifier extends StateNotifier<bool> {
  OrthographeNotifier(bool initial) : super(initial) {
    ServiceOrthographe.instance.actif = initial;
  }

  final _store = const OrthographeStore();

  Future<void> definir(bool actif) async {
    if (actif == state) return;
    state = actif;
    ServiceOrthographe.instance.actif = actif;
    await _store.enregistrer(actif);
  }
}

/// Valeur initiale remplacée dans `main()` par le réglage enregistré.
final orthographeActiveProvider =
    StateNotifierProvider<OrthographeNotifier, bool>(
  (_) => OrthographeNotifier(true),
);
