import 'dart:ffi';

import 'package:ffi/ffi.dart';

// Liaisons vers `src/kap_hunspell.cpp`. L'asset natif est compilé par
// `hook/build.dart` (identifiant `package:kapsuivi_orthographe/src/hunspell_natif.dart`).

@Native<Pointer<Void> Function(Pointer<Utf8>, Pointer<Utf8>)>(
    symbol: 'kap_hunspell_creer')
external Pointer<Void> _creer(Pointer<Utf8> aff, Pointer<Utf8> dic);

@Native<Void Function(Pointer<Void>)>(symbol: 'kap_hunspell_detruire')
external void _detruire(Pointer<Void> h);

@Native<Int Function(Pointer<Void>, Pointer<Utf8>)>(
    symbol: 'kap_hunspell_valide')
external int _valide(Pointer<Void> h, Pointer<Utf8> mot);

@Native<Pointer<Utf8> Function(Pointer<Void>, Pointer<Utf8>, Int)>(
    symbol: 'kap_hunspell_suggere')
external Pointer<Utf8> _suggere(Pointer<Void> h, Pointer<Utf8> mot, int max);

@Native<Void Function(Pointer<Utf8>)>(symbol: 'kap_hunspell_liberer')
external void _liberer(Pointer<Utf8> p);

@Native<Int Function(Pointer<Void>, Pointer<Utf8>, Pointer<Utf8>)>(
    symbol: 'kap_hunspell_ajouter')
external int _ajouter(Pointer<Void> h, Pointer<Utf8> mot, Pointer<Utf8> exemple);

/// Interface minimale d'un dictionnaire (permet de tester la logique de
/// vérification sans bibliothèque native).
abstract interface class Dictionnaire {
  /// `true` si le mot est correct.
  bool valide(String mot);

  /// Suggestions de correction, la meilleure en premier.
  List<String> suggere(String mot, {int max = 5});

  /// Ajoute un mot en mémoire. Avec [exemple], il reçoit les mêmes règles de
  /// flexion (pluriel, féminin) que ce mot déjà connu.
  bool ajouter(String mot, {String? exemple});
}

/// Hunspell natif. Un exemplaire n'est utilisable que depuis l'isolate qui l'a
/// créé (Hunspell n'est pas thread-safe).
final class HunspellNatif implements Dictionnaire {
  HunspellNatif._(this._h);

  Pointer<Void>? _h;

  /// Ouvre un dictionnaire (fichiers `.aff` et `.dic` en UTF-8).
  /// Renvoie `null` si Hunspell ne peut pas le charger.
  static HunspellNatif? ouvrir({required String aff, required String dic}) {
    return using((arena) {
      final h = _creer(aff.toNativeUtf8(allocator: arena),
          dic.toNativeUtf8(allocator: arena));
      return h == nullptr ? null : HunspellNatif._(h);
    });
  }

  @override
  bool valide(String mot) {
    final h = _h;
    if (h == null) return true;
    return using((arena) => _valide(h, mot.toNativeUtf8(allocator: arena))) != 0;
  }

  @override
  List<String> suggere(String mot, {int max = 5}) {
    final h = _h;
    if (h == null) return const [];
    return using((arena) {
      final p = _suggere(h, mot.toNativeUtf8(allocator: arena), max);
      if (p == nullptr) return const <String>[];
      try {
        final texte = p.toDartString();
        return texte.isEmpty ? const <String>[] : texte.split('\n');
      } finally {
        _liberer(p);
      }
    });
  }

  @override
  bool ajouter(String mot, {String? exemple}) {
    final h = _h;
    if (h == null) return false;
    return using((arena) {
      final m = mot.toNativeUtf8(allocator: arena);
      final e = (exemple == null || exemple.isEmpty)
          ? nullptr.cast<Utf8>()
          : exemple.toNativeUtf8(allocator: arena);
      return _ajouter(h, m, e) == 0;
    });
  }

  /// Libère le dictionnaire natif.
  void fermer() {
    final h = _h;
    if (h == null) return;
    _h = null;
    _detruire(h);
  }
}
