import 'package:code_assets/code_assets.dart';
import 'package:hooks/hooks.dart';
import 'package:native_toolchain_c/native_toolchain_c.dart';

/// Compile Hunspell 1.7.2 (C++) et la couche C `kap_hunspell.cpp` en
/// bibliothèque dynamique embarquée, pour Android, Windows (et les autres
/// cibles Flutter).
void main(List<String> args) async {
  await build(args, (input, output) async {
    if (!input.config.buildCodeAssets) return;

    final builder = CBuilder.library(
      name: 'kapsuivi_orthographe',
      // Identifiant de l'asset : doit correspondre à `lib/src/hunspell_natif.dart`.
      assetName: 'src/hunspell_natif.dart',
      language: Language.cpp,
      std: 'c++11',
      sources: [
        'src/kap_hunspell.cpp',
        'src/hunspell/affentry.cxx',
        'src/hunspell/affixmgr.cxx',
        'src/hunspell/csutil.cxx',
        'src/hunspell/filemgr.cxx',
        'src/hunspell/hashmgr.cxx',
        'src/hunspell/hunspell.cxx',
        'src/hunspell/hunzip.cxx',
        'src/hunspell/phonet.cxx',
        'src/hunspell/replist.cxx',
        'src/hunspell/suggestmgr.cxx',
      ],
      includes: ['src'],
      // HUNSPELL_STATIC : pas de décoration d'export dans les en-têtes de
      // Hunspell ; seules les fonctions `kap_*` sont exportées.
      defines: {'HUNSPELL_STATIC': null},
      // MSVC : active les exceptions C++ (utilisées par la bibliothèque standard).
      flags: [if (input.config.code.targetOS == OS.windows) '/EHsc'],
      // Android : la bibliothèque C++ standard est liée statiquement. Par défaut
      // (`c++_shared`), il faudrait embarquer `libc++_shared.so`, absent de l'APK :
      // `dlopen failed: library "libc++_shared.so" not found`.
      cppLinkStdLib:
          input.config.code.targetOS == OS.android ? 'c++_static' : null,
      optimizationLevel: OptimizationLevel.o2,
    );
    await builder.run(input: input, output: output);
  });
}
