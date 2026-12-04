import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../constants/app_constants.dart';

/// Lecture / écriture du thème choisi (clair / sombre / système).
///
/// Réglage **propre à l'appareil** : stocké dans le secure storage, hors base,
/// et jamais synchronisé (spec synchronisation R10.3).
class ThemeModeStore {
  const ThemeModeStore();

  static const _storage = FlutterSecureStorage(
    // resetOnError à false : voir EncryptionService.
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
      resetOnError: false,
    ),
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
  );

  /// Thème enregistré, ou [ThemeMode.system] s'il n'y en a pas (ou si la
  /// lecture échoue : le thème ne doit jamais bloquer le démarrage).
  Future<ThemeMode> charger() async {
    try {
      final valeur = await _storage.read(key: AppConstants.keyThemeMode);
      return ThemeMode.values.firstWhere(
        (m) => m.name == valeur,
        orElse: () => ThemeMode.system,
      );
    } catch (_) {
      return ThemeMode.system;
    }
  }

  Future<void> enregistrer(ThemeMode mode) async {
    try {
      await _storage.write(key: AppConstants.keyThemeMode, value: mode.name);
    } catch (_) {
      // Non bloquant : le thème reste appliqué pour la session en cours.
    }
  }
}

/// Thème courant de l'application ; chaque changement est enregistré.
class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  ThemeModeNotifier(super.initial);

  final _store = const ThemeModeStore();

  Future<void> definir(ThemeMode mode) async {
    if (mode == state) return;
    state = mode;
    await _store.enregistrer(mode);
  }
}

/// Valeur initiale remplacée dans `main()` par le thème enregistré.
final themeModeProvider = StateNotifierProvider<ThemeModeNotifier, ThemeMode>(
  (_) => ThemeModeNotifier(ThemeMode.system),
);
