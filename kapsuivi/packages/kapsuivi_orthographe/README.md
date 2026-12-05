# kapsuivi_orthographe

Correcteur orthographique **local** de KapSuivi : Hunspell 1.7.2 compilé dans
l'application par un hook de build (`hook/build.dart`, `native_toolchain_c`),
appelé par `dart:ffi`. Aucune donnée ne quitte l'appareil.

## Contenu

| Élément | Rôle |
|---|---|
| `src/hunspell/` | Sources de Hunspell 1.7.2, **non modifiées** (voir `licences/`) |
| `src/kap_hunspell.cpp` | Couche C : créer, vérifier, suggérer, ajouter un mot |
| `hook/build.dart` | Compile le tout (Android, Windows, autres cibles Flutter) |
| `lib/src/hunspell_natif.dart` | Liaisons FFI + interface `Dictionnaire` |
| `lib/src/jetons.dart` | Découpage d'un texte en mots, mots ignorés (sigles, chiffres, adresses), élisions |
| `lib/src/verificateur_texte.dart` | Mots erronés d'un texte, suggestions, termes d'appoint, préfixes combinants |
| `lib/src/moteur_orthographe.dart` | Isolate dédié : Hunspell n'est pas thread-safe et les suggestions coûtent ~100 ms |

Le dictionnaire (Dicollecte) et la liste de termes d'appoint ne sont pas dans
ce paquet : ils sont dans `assets/orthographe/` de l'application, qui les passe
au moteur.

## Règles de vérification

- Ignorés : mots avec chiffres, lettres seules, mots tout en majuscules
  (sigles), mots d'une adresse (courriel, lien).
- Élision : si « l'épaule » est inconnu, le mot après l'apostrophe est jugé
  seul et seul lui est souligné.
- Composés : « ilio-lombaire » est accepté si « ilio » figure dans les
  `@combinantes` de la liste d'appoint et si « lombaire » est un mot correct.
- Suggestions, dans l'ordre : accents restaurés (« reeducation » → « rééducation »),
  apostrophe oubliée (« lépaule » → « l'épaule »), puis Hunspell. Budget de
  400 ms par vérification ; les suggestions non calculées le sont ensuite en
  arrière-plan et servent à la vérification suivante.

## Licences

- Hunspell : triple licence MPL 1.1 / GPL 2+ / LGPL 2.1+. Textes dans
  `licences/`. Le code est compilé tel quel, en bibliothèque dynamique.
  **À faire valider avant toute diffusion** : choix de la licence retenue et
  mentions à fournir dans l'application.
- Dicollecte (dictionnaire français) : MPL 2.0, textes dans
  `assets/orthographe/`.

## Mise à jour de Hunspell

Remplacer le contenu de `src/hunspell/` par `src/hunspell/*.{cxx,hxx,h}` de la
nouvelle version, vérifier que `hook/build.dart` liste les mêmes `.cxx`, puis
compiler pour Android et Windows et relancer `tool/banc_orthographe`.

## Piège Android : bibliothèque C++ standard

`hook/build.dart` lie `c++_static` sur Android. Avec le défaut (`c++_shared`),
la bibliothèque exige `libc++_shared.so`, absent de l'APK, et le chargement
échoue au démarrage (`dlopen failed: library "libc++_shared.so" not found`) : le
correcteur est alors silencieusement désactivé. Contrôle après un build :
`llvm-readelf -d libkapsuivi_orthographe.so` ne doit lister que `libdl.so` et
`libc.so` comme dépendances (`NEEDED`).
