import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import '../pass_sauvegarde.dart';
import 'flux_chiffre.dart';
import 'metadonnees_ksbak.dart';

/// Fichier `.ksbak` illisible, non conforme ou refusé.
class KsbakInvalideException implements Exception {
  const KsbakInvalideException(this.message);
  final String message;

  @override
  String toString() => 'Sauvegarde invalide : $message';
}

/// Marque ou version de format inconnue (fichier d'une autre application ou
/// d'une version plus récente).
class KsbakVersionInconnueException extends KsbakInvalideException {
  const KsbakVersionInconnueException(super.message);
}

/// Pass incorrect ou fichier altéré (le déchiffrement échoue : les deux cas ne
/// sont volontairement pas distingués).
class KsbakAltereException extends KsbakInvalideException {
  const KsbakAltereException(super.message);
}

/// Erreur à l'écriture (contenu d'une entrée différent de sa taille annoncée,
/// chemin refusé…).
class KsbakEcritureException implements Exception {
  const KsbakEcritureException(this.message);
  final String message;

  @override
  String toString() => 'Écriture de la sauvegarde impossible : $message';
}

/// En-tête en clair d'un fichier `.ksbak` :
/// `["KSBK" (4)][version (1)][longueur JSON (4, BE)][JSON]`.
///
/// Il n'expose que ce qui est nécessaire pour retrouver le pass et déchiffrer :
/// aucun nom, aucune date, aucun compteur. Ses octets complets servent de
/// donnée associée (authentifiée) à **chaque** message du corps.
class EnteteKsbak {
  const EnteteKsbak({
    required this.formatVersion,
    required this.passUuid,
    required this.sel,
    required this.tailleMessage,
    required this.octets,
  });

  final int formatVersion;
  final String passUuid;
  final Uint8List sel;

  /// Octets de clair par message du corps.
  final int tailleMessage;

  /// En-tête complet tel qu'écrit (donnée associée de chaque message).
  final Uint8List octets;
}

/// Entrée à écrire dans une sauvegarde.
class EntreeAEcrire {
  const EntreeAEcrire({
    required this.chemin,
    required this.tailleMax,
    required this.contenu,
  });

  /// Chemin dans l'archive (voir [CheminKsbak]).
  final String chemin;

  /// **Majorant** de la taille du contenu, en octets. La taille exacte n'a pas
  /// à être connue d'avance : le contenu est écrit par morceaux délimités (voir
  /// [FormatKsbak]), ce qui évite de déchiffrer deux fois chaque média juste
  /// pour le mesurer. La somme des majorants alimente le contrôle d'espace.
  final int tailleMax;

  /// Ouvre le contenu ; appelé une fois, au moment de l'écriture de l'entrée.
  final Stream<List<int>> Function() contenu;
}

/// Éléments produits par la lecture des entrées, dans l'ordre. Une entrée donne
/// [DebutEntreeKsbak], zéro ou plusieurs [OctetsEntreeKsbak], puis
/// [FinEntreeKsbak].
sealed class ElementKsbak {
  const ElementKsbak();
}

class ElementMetadonnees extends ElementKsbak {
  const ElementMetadonnees(this.metadonnees);
  final MetadonneesKsbak metadonnees;
}

class DebutEntreeKsbak extends ElementKsbak {
  const DebutEntreeKsbak(this.chemin);
  final String chemin;
}

class OctetsEntreeKsbak extends ElementKsbak {
  const OctetsEntreeKsbak(this.octets);
  final Uint8List octets;
}

class FinEntreeKsbak extends ElementKsbak {
  const FinEntreeKsbak();
}

/// Règles sur les chemins d'entrées (Requirement 7.7, design §3.3). Un chemin
/// est refusé s'il est absolu, contient `..`, `.`, un segment vide, `\`, `:`,
/// un caractère nul, ou sort de ces trois racines :
/// - `db/kapsuivi_db.sqlite` ;
/// - `media/<chemin relatif>.enc` ;
/// - `body_charts/<fichier>`.
class CheminKsbak {
  CheminKsbak._();

  static const base = 'db/kapsuivi_db.sqlite';
  static const _maxOctets = 1024;

  /// `null` si [chemin] est accepté, sinon la raison du refus.
  static String? erreur(String chemin) {
    if (chemin.isEmpty) return 'chemin vide';
    if (utf8.encode(chemin).length > _maxOctets) return 'chemin trop long';
    if (chemin.contains('\\')) return 'séparateur « \\ » interdit';
    if (chemin.contains('\u0000')) return 'caractère nul interdit';
    if (chemin.contains(':')) return 'caractère « : » interdit';
    if (chemin.startsWith('/')) return 'chemin absolu interdit';
    final segments = chemin.split('/');
    if (segments.any((s) => s.isEmpty || s == '.' || s == '..')) {
      return 'segment vide, « . » ou « .. » interdit';
    }
    if (chemin == base) return null;
    if (segments.first == 'media' && segments.length >= 2) {
      return chemin.endsWith('.enc') ? null : 'un média doit finir par .enc';
    }
    if (segments.first == 'body_charts' && segments.length == 2) return null;
    return 'racine non autorisée';
  }
}

/// Format de fichier `.ksbak` (sauvegarde chiffrée de l'instance). Spec
/// `sauvegarde-restauration`, Requirement 7 et design §3.
///
/// ```
/// fichier = en-tête (clair) ‖ corps chiffré
/// corps   = FluxChiffre( [lg métadonnées (4, BE)][métadonnées JSON]
///                        { [lg chemin (2)][chemin]
///                          { [lg morceau (4) > 0][morceau] }* [0 (4)] }* )
/// clé     = HKDF-SHA256(pass 16 octets, sel de l'en-tête)
/// ```
///
/// Le contenu d'une entrée est écrit par **morceaux délimités** (terminés par un
/// morceau de longueur 0) plutôt qu'avec une longueur annoncée : la taille d'un
/// média déchiffré n'est connue qu'en le déchiffrant, et le faire deux fois
/// doublerait le temps d'une sauvegarde. `tailleDonnees` des métadonnées est un
/// **majorant** : la lecture refuse un fichier dont le contenu cumulé le dépasse.
///
/// Le déchiffrement vérifie, dans cet ordre : marque et version, déchiffrement
/// du premier message (donc le pass), puis pour chaque entrée le chemin, la
/// délimitation du contenu, l'unicité, le cumul des tailles et la fin propre du
/// flux.
class FormatKsbak {
  FormatKsbak._();

  static const List<int> marque = [0x4B, 0x53, 0x42, 0x4B]; // « KSBK »
  static const versionFormat = 1;

  static const tailleMessageDefaut = FluxChiffre.tailleMessageDefaut;
  static const _tailleMessageMin = 1024;
  static const _tailleMessageMax = 16 << 20;
  static const _tailleEnteteMax = 4096;
  static const _tailleMetadonneesMax = 1 << 20;
  static const _tailleMorceauMax = 1 << 20;

  // ── En-tête ──────────────────────────────────────────────────────────────

  static Uint8List construireEntete({
    required String passUuid,
    required Uint8List sel,
    int tailleMessage = tailleMessageDefaut,
  }) {
    final json = utf8.encode(jsonEncode({
      'formatVersion': versionFormat,
      'passUuid': passUuid,
      'sel': base64Encode(sel),
      'tailleMessage': tailleMessage,
    }));
    final b = BytesBuilder(copy: false)
      ..add(marque)
      ..addByte(versionFormat)
      ..add(_u32(json.length))
      ..add(json);
    return b.takeBytes();
  }

  /// Lit l'en-tête au début du fichier. [ouvrir] ouvre le fichier à chaque
  /// appel (le fichier est relu plusieurs fois : en-tête, pass, entrées).
  static Future<EnteteKsbak> lireEntete(
    Stream<List<int>> Function() ouvrir,
  ) async {
    final tampon = BytesBuilder(copy: false);
    var attendu = 9; // marque + version + longueur
    Uint8List? complet;
    await for (final m in ouvrir()) {
      tampon.add(m);
      while (tampon.length >= attendu && complet == null) {
        final d = tampon.toBytes();
        if (attendu == 9) {
          _verifierMarque(d);
          final longueur = ByteData.sublistView(d, 5, 9).getUint32(0, Endian.big);
          if (longueur == 0 || longueur > _tailleEnteteMax) {
            throw const KsbakInvalideException('en-tête de taille invalide');
          }
          attendu = 9 + longueur;
        } else {
          complet = Uint8List.sublistView(d, 0, attendu);
        }
      }
      if (complet != null) break;
    }
    if (complet == null) {
      throw const KsbakInvalideException('fichier trop court');
    }
    return _decoderEntete(complet);
  }

  static void _verifierMarque(Uint8List d) {
    for (var i = 0; i < marque.length; i++) {
      if (d[i] != marque[i]) {
        throw const KsbakVersionInconnueException(
          'ce fichier n\'est pas une sauvegarde KapSuivi',
        );
      }
    }
    if (d[4] != versionFormat) {
      throw KsbakVersionInconnueException(
        'version de format ${d[4]} non prise en charge',
      );
    }
  }

  static EnteteKsbak _decoderEntete(Uint8List octets) {
    try {
      final json = jsonDecode(utf8.decode(octets.sublist(9)));
      if (json is! Map) throw const FormatException('objet attendu');
      final version = json['formatVersion'];
      final uuid = json['passUuid'];
      final sel = json['sel'];
      final taille = json['tailleMessage'];
      if (version != versionFormat ||
          uuid is! String ||
          uuid.isEmpty ||
          uuid.length > 64 ||
          sel is! String ||
          taille is! int) {
        throw const FormatException('champs invalides');
      }
      final selOctets = base64Decode(sel);
      if (selOctets.length != 16) throw const FormatException('sel invalide');
      if (taille < _tailleMessageMin || taille > _tailleMessageMax) {
        throw const FormatException('taille de message invalide');
      }
      return EnteteKsbak(
        formatVersion: version as int,
        passUuid: uuid,
        sel: selOctets,
        tailleMessage: taille,
        octets: octets,
      );
    } on KsbakInvalideException {
      rethrow;
    } catch (e) {
      throw KsbakInvalideException('en-tête illisible ($e)');
    }
  }

  // ── Écriture ─────────────────────────────────────────────────────────────

  /// Produit le fichier : en-tête puis corps chiffré, en flux (mémoire bornée).
  /// `metadonnees.tailleDonnees` est recalculé d'après les [entrees].
  static Stream<Uint8List> ecrire({
    required PassSauvegarde pass,
    required String passUuid,
    required MetadonneesKsbak metadonnees,
    required List<EntreeAEcrire> entrees,
    Uint8List? sel,
    int tailleMessage = tailleMessageDefaut,
  }) async* {
    final vus = <String>{};
    var total = 0;
    for (final e in entrees) {
      final refus = CheminKsbak.erreur(e.chemin);
      if (refus != null) {
        throw KsbakEcritureException('« ${e.chemin} » : $refus');
      }
      if (!vus.add(e.chemin)) {
        throw KsbakEcritureException('« ${e.chemin} » en double');
      }
      if (e.tailleMax < 0) {
        throw KsbakEcritureException('« ${e.chemin} » : taille négative');
      }
      total += e.tailleMax;
    }
    final meta = metadonnees.avecTailleDonnees(total);
    yield* _ecrireBrut(
      pass: pass,
      passUuid: passUuid,
      sel: sel ?? _selAleatoire(),
      tailleMessage: tailleMessage,
      clair: _flux(meta, entrees),
    );
  }

  /// Assemble en-tête et corps chiffré à partir d'un flux en clair déjà formé.
  /// Réservé aux tests (fabrication de fichiers volontairement invalides).
  static Stream<Uint8List> ecrireBrutPourTests({
    required PassSauvegarde pass,
    required String passUuid,
    required Uint8List sel,
    required int tailleMessage,
    required Stream<List<int>> clair,
  }) =>
      _ecrireBrut(
        pass: pass,
        passUuid: passUuid,
        sel: sel,
        tailleMessage: tailleMessage,
        clair: clair,
      );

  static Stream<Uint8List> _ecrireBrut({
    required PassSauvegarde pass,
    required String passUuid,
    required Uint8List sel,
    required int tailleMessage,
    required Stream<List<int>> clair,
  }) async* {
    final entete = construireEntete(
      passUuid: passUuid,
      sel: sel,
      tailleMessage: tailleMessage,
    );
    yield entete;
    yield* FluxChiffre.chiffrer(
      clair,
      cle: FluxChiffre.deriverCle(pass.octets, sel),
      aad: entete,
      tailleMessage: tailleMessage,
    );
  }

  static Stream<List<int>> _flux(
    MetadonneesKsbak meta,
    List<EntreeAEcrire> entrees,
  ) async* {
    final m = meta.encode();
    yield _u32(m.length);
    yield m;
    var cumul = 0;
    for (final e in entrees) {
      final chemin = utf8.encode(e.chemin);
      yield _u16(chemin.length);
      yield chemin;
      var ecrits = 0;
      await for (final morceau in e.contenu()) {
        // Morceaux délimités, jamais plus grands que `_tailleMorceauMax`.
        for (var i = 0; i < morceau.length; i += _tailleMorceauMax) {
          final fin = min(i + _tailleMorceauMax, morceau.length);
          ecrits += fin - i;
          if (ecrits > e.tailleMax) {
            throw KsbakEcritureException(
              '« ${e.chemin} » : contenu plus grand que le majorant annoncé',
            );
          }
          yield _u32(fin - i);
          yield morceau.sublist(i, fin);
        }
      }
      cumul += ecrits;
      if (cumul > meta.tailleDonnees) {
        throw KsbakEcritureException('contenu cumulé supérieur à tailleDonnees');
      }
      yield _u32(0); // fin de l'entrée
    }
  }
  // ── Lecture ──────────────────────────────────────────────────────────────

  /// Vérifie le pass en ne déchiffrant que le **premier** message, et en
  /// retourne les métadonnées (Requirement 8.4). Lève [KsbakAltereException]
  /// (« pass incorrect ou fichier altéré ») sans rien révéler de plus.
  static Future<MetadonneesKsbak> lireMetadonnees(
    Stream<List<int>> Function() ouvrir,
    EnteteKsbak entete,
    PassSauvegarde pass,
  ) async {
    final cle = FluxChiffre.deriverCle(pass.octets, entete.sel);
    // Premier message = tailleMessage + 16 octets ; un octet de plus indique
    // qu'il n'est pas le dernier.
    final limite = entete.tailleMessage + FluxChiffre.tailleEtiquette + 1;
    final corps = _limiter(_corps(ouvrir, entete.octets.length), limite);
    try {
      await for (final premier in FluxChiffre.dechiffrer(
        corps,
        cle: cle,
        aad: entete.octets,
        tailleMessage: entete.tailleMessage,
      )) {
        return _metadonneesDe(premier);
      }
    } on FluxAltereException {
      throw const KsbakAltereException('pass incorrect ou fichier altéré');
    }
    throw const KsbakAltereException('pass incorrect ou fichier altéré');
  }

  static MetadonneesKsbak _metadonneesDe(Uint8List premier) {
    if (premier.length < 4) {
      throw const KsbakInvalideException('métadonnées absentes');
    }
    final longueur =
        ByteData.sublistView(premier, 0, 4).getUint32(0, Endian.big);
    if (longueur == 0 ||
        longueur > _tailleMetadonneesMax ||
        4 + longueur > premier.length) {
      throw const KsbakInvalideException(
        'métadonnées hors du premier message',
      );
    }
    return MetadonneesKsbak.decode(Uint8List.sublistView(premier, 4, 4 + longueur));
  }

  /// Lit tout le fichier en flux. Émet [ElementMetadonnees], puis, pour chaque
  /// entrée, début / octets / fin. Contrôle chemins, tailles, doublons et somme
  /// des tailles ; lève [KsbakInvalideException] (ou [KsbakAltereException] si
  /// l'authentification échoue, y compris par troncature) au premier défaut.
  ///
  /// Le consommateur doit traiter les éléments dans l'ordre (écrire chaque
  /// entrée sur disque au fil de l'eau) ; rien n'est gardé en mémoire.
  static Stream<ElementKsbak> lireEntrees(
    Stream<List<int>> Function() ouvrir,
    EnteteKsbak entete,
    PassSauvegarde pass,
  ) async* {
    final cle = FluxChiffre.deriverCle(pass.octets, entete.sel);
    final parseur = _Parseur();
    try {
      await for (final m in FluxChiffre.dechiffrer(
        _corps(ouvrir, entete.octets.length),
        cle: cle,
        aad: entete.octets,
        tailleMessage: entete.tailleMessage,
      )) {
        for (final e in parseur.pousser(m)) {
          yield e;
        }
      }
    } on FluxAltereException {
      throw const KsbakAltereException('pass incorrect ou fichier altéré');
    }
    parseur.terminer();
  }

  // ── Utilitaires ──────────────────────────────────────────────────────────

  /// Corps du fichier : tout ce qui suit l'en-tête.
  static Stream<List<int>> _corps(
    Stream<List<int>> Function() ouvrir,
    int saut,
  ) async* {
    var reste = saut;
    await for (final m in ouvrir()) {
      if (reste >= m.length) {
        reste -= m.length;
        continue;
      }
      yield reste == 0 ? m : m.sublist(reste);
      reste = 0;
    }
  }

  /// Les [n] premiers octets de [source], puis arrêt.
  static Stream<List<int>> _limiter(Stream<List<int>> source, int n) async* {
    var reste = n;
    await for (final m in source) {
      if (m.length >= reste) {
        yield m.sublist(0, reste);
        return;
      }
      reste -= m.length;
      yield m;
    }
  }

  static Uint8List _selAleatoire() {
    final r = Random.secure();
    return Uint8List.fromList(List<int>.generate(16, (_) => r.nextInt(256)));
  }

  static Uint8List _u16(int v) =>
      (ByteData(2)..setUint16(0, v, Endian.big)).buffer.asUint8List();
  static Uint8List _u32(int v) =>
      (ByteData(4)..setUint32(0, v, Endian.big)).buffer.asUint8List();
}

enum _Etat {
  longueurMeta,
  meta,
  longueurChemin,
  chemin,
  longueurMorceau,
  morceau,
}

/// Analyse le flux en clair, par morceaux de n'importe quelle taille.
class _Parseur {
  _Etat _etat = _Etat.longueurMeta;
  Uint8List _tampon = Uint8List(0);
  int _besoin = 4;

  MetadonneesKsbak? _meta;
  String? _chemin;
  int _restant = 0;
  int _cumul = 0;
  final Set<String> _vus = {};

  List<ElementKsbak> pousser(Uint8List morceau) {
    if (morceau.isNotEmpty) {
      final b = Uint8List(_tampon.length + morceau.length)
        ..setRange(0, _tampon.length, _tampon)
        ..setRange(_tampon.length, _tampon.length + morceau.length, morceau);
      _tampon = b;
    }
    final sortie = <ElementKsbak>[];
    while (true) {
      if (_etat == _Etat.morceau) {
        if (_restant == 0) {
          _etat = _Etat.longueurMorceau;
          _besoin = 4;
          continue;
        }
        if (_tampon.isEmpty) break;
        final n = min(_restant, _tampon.length);
        sortie.add(OctetsEntreeKsbak(Uint8List.sublistView(_tampon, 0, n)));
        _tampon = Uint8List.sublistView(_tampon, n);
        _restant -= n;
        continue;
      }
      if (_tampon.length < _besoin) break;
      final conso = _besoin;
      final d = Uint8List.sublistView(_tampon, 0, conso);
      final bd = ByteData.sublistView(d);
      switch (_etat) {
        case _Etat.longueurMeta:
          final n = bd.getUint32(0, Endian.big);
          if (n == 0 || n > FormatKsbak._tailleMetadonneesMax) {
            throw const KsbakInvalideException('métadonnées de taille invalide');
          }
          _etat = _Etat.meta;
          _besoin = n;
        case _Etat.meta:
          _meta = MetadonneesKsbak.decode(d);
          sortie.add(ElementMetadonnees(_meta!));
          _etat = _Etat.longueurChemin;
          _besoin = 2;
        case _Etat.longueurChemin:
          final n = bd.getUint16(0, Endian.big);
          if (n == 0 || n > 1024) {
            throw const KsbakInvalideException('longueur de chemin invalide');
          }
          _etat = _Etat.chemin;
          _besoin = n;
        case _Etat.chemin:
          final String chemin;
          try {
            chemin = utf8.decode(d);
          } on FormatException {
            throw const KsbakInvalideException('chemin non UTF-8');
          }
          final refus = CheminKsbak.erreur(chemin);
          if (refus != null) {
            throw KsbakInvalideException('chemin « $chemin » refusé : $refus');
          }
          if (!_vus.add(chemin)) {
            throw KsbakInvalideException('chemin « $chemin » en double');
          }
          _chemin = chemin;
          sortie.add(DebutEntreeKsbak(chemin));
          _etat = _Etat.longueurMorceau;
          _besoin = 4;
        case _Etat.longueurMorceau:
          final n = bd.getUint32(0, Endian.big);
          if (n == 0) {
            sortie.add(const FinEntreeKsbak());
            _etat = _Etat.longueurChemin;
            _besoin = 2;
          } else {
            if (n > FormatKsbak._tailleMorceauMax) {
              throw KsbakInvalideException(
                'morceau trop grand dans « $_chemin »',
              );
            }
            if (_cumul + n > _meta!.tailleDonnees) {
              throw const KsbakInvalideException(
                'contenu supérieur à la taille annoncée dans les métadonnées',
              );
            }
            _cumul += n;
            _restant = n;
            _etat = _Etat.morceau;
            _besoin = 0;
          }
        case _Etat.morceau:
          break;
      }
      _tampon = Uint8List.sublistView(_tampon, conso);
    }
    return sortie;
  }

  /// À appeler à la fin du flux : la dernière entrée doit être terminée.
  void terminer() {
    if (_meta == null) {
      throw const KsbakInvalideException('métadonnées absentes');
    }
    if (_etat != _Etat.longueurChemin || _tampon.isNotEmpty) {
      throw const KsbakInvalideException('fichier tronqué ou entrée incomplète');
    }
  }
}