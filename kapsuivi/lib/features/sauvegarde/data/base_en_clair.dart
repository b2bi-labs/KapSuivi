import 'dart:io';
import 'dart:typed_data';

import 'package:sqlite3/common.dart' show InMemoryFileSystem;
import 'package:sqlite3/sqlite3.dart' as sql;

/// Base de données **en clair** reçue du flux d'une sauvegarde pendant une
/// restauration, avant d'être rechiffrée avec la clé de l'appareil (spec
/// `securite-cles`, tâche 1.9).
///
/// Elle vit **uniquement en mémoire** (système de fichiers virtuel
/// `InMemoryFileSystem` de `sqlite3`) : aucun fichier en clair n'est écrit sur le
/// disque. Au-delà de [seuilMemoire] octets, elle passe par [fichierRepli] (le
/// contenu déjà reçu y est écrit), supprimé dans tous les cas par [liberer] et
/// nettoyé à la reprise après coupure.
///
/// Usage : [commencer], puis [ajouter] pour chaque morceau, [terminer],
/// [chiffrerVers], et toujours [liberer] (dans un `finally`).
class BaseEnClair {
  BaseEnClair({
    required this.fichierRepli,
    this.seuilMemoire = seuilMemoireDefaut,
  });

  /// 256 Mio, comme l'instantané de l'export.
  static const seuilMemoireDefaut = 256 << 20;

  static const _chemin = '/clair.sqlite';

  /// Fichier utilisé seulement si la base dépasse [seuilMemoire].
  final File fichierRepli;
  final int seuilMemoire;

  InMemoryFileSystem? _vfs;
  String? _nomVfs;
  List<int>? _tampon;
  IOSink? _sortie;
  bool _surDisque = false;

  /// Vrai si la base a dépassé le seuil et se trouve dans [fichierRepli].
  bool get surDisque => _surDisque;

  /// Prépare la réception : crée le fichier en mémoire.
  Future<void> commencer() async {
    final nom = 'ksbak-restauration-${DateTime.now().microsecondsSinceEpoch}';
    final vfs = InMemoryFileSystem(name: nom);
    sql.sqlite3.registerVirtualFileSystem(vfs);
    _vfs = vfs;
    _nomVfs = nom;
    // L'ouverture d'une base crée le fichier (vide) dans le système virtuel.
    sql.sqlite3.open(_chemin, vfs: nom).close();
    _tampon = vfs.fileData[_chemin];
  }

  /// Ajoute un morceau du contenu.
  Future<void> ajouter(List<int> octets) async {
    final sortie = _sortie;
    if (sortie != null) {
      sortie.add(octets);
      return;
    }
    final tampon = _tampon!;
    tampon.addAll(octets);
    if (tampon.length > seuilMemoire) await _basculerSurDisque();
  }

  Future<void> _basculerSurDisque() async {
    final tampon = _tampon!;
    await fichierRepli.parent.create(recursive: true);
    final sortie = fichierRepli.openWrite();
    const morceau = 1 << 20;
    for (var i = 0; i < tampon.length; i += morceau) {
      final fin = i + morceau < tampon.length ? i + morceau : tampon.length;
      sortie.add(tampon.sublist(i, fin));
    }
    _effacerMemoire();
    _sortie = sortie;
    _surDisque = true;
  }

  /// Fin de la réception : le contenu est complet.
  Future<void> terminer() async {
    final sortie = _sortie;
    if (sortie != null) {
      await sortie.close();
      _sortie = null;
    }
  }

  /// Écrit dans [destination] une base chiffrée avec [cle] (hexadécimal brut,
  /// `PRAGMA key`) contenant les mêmes données, avec le même `user_version`.
  /// `ATTACH` avec clé vide puis `sqlcipher_export` (prototype P1).
  Future<void> chiffrerVers(File destination, Uint8List cle) async {
    final String cibleAttach;
    final sql.Database lecture;
    if (_surDisque) {
      lecture = sql.sqlite3.open(fichierRepli.path);
      cibleAttach = fichierRepli.path.replaceAll("'", "''");
    } else {
      lecture = sql.sqlite3.open(_chemin, vfs: _nomVfs);
      cibleAttach = 'file:$_chemin?vfs=$_nomVfs';
    }
    final int version;
    try {
      version = lecture.select('PRAGMA user_version;').single.values.single as int;
    } finally {
      lecture.close();
    }

    // `uri: true` : l'ATTACH peut désigner le système de fichiers en mémoire
    // (`file:…?vfs=`). Un chemin ordinaire reste un chemin.
    final neuf = sql.sqlite3.open(destination.path, uri: true);
    try {
      neuf.execute("PRAGMA key = \"x'${_hex(cle)}'\";");
      neuf.execute('PRAGMA temp_store = MEMORY;');
      neuf.execute("ATTACH DATABASE '$cibleAttach' AS plaintext KEY '';");
      neuf.select("SELECT sqlcipher_export('main', 'plaintext');");
      neuf.execute('PRAGMA main.user_version = $version;');
      neuf.execute('DETACH DATABASE plaintext;');
    } finally {
      neuf.close();
    }
  }

  /// Libère la base en clair : mémoire écrasée de zéros, système de fichiers
  /// virtuel retiré, fichier de repli supprimé. Idempotente ; à appeler dans
  /// tous les cas.
  Future<void> liberer() async {
    try {
      await _sortie?.close();
    } catch (_) {}
    _sortie = null;
    _effacerMemoire();
    final vfs = _vfs;
    if (vfs != null) {
      try {
        sql.sqlite3.unregisterVirtualFileSystem(vfs);
      } catch (_) {}
      _vfs = null;
    }
    try {
      if (await fichierRepli.exists()) await fichierRepli.delete();
    } catch (_) {}
  }

  void _effacerMemoire() {
    final vfs = _vfs;
    if (vfs == null) return;
    for (final tampon in vfs.fileData.values) {
      tampon?.fillRange(0, tampon.length, 0);
    }
    vfs.fileData.clear();
    _tampon = null;
  }

  static String _hex(List<int> b) =>
      b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();
}
