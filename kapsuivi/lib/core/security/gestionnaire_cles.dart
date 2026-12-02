import 'dart:typed_data';

import 'encryption_service.dart';

/// Point d'accès **unique** aux clés de l'appareil (spec
/// `sauvegarde-restauration`, Requirement 16.2 et design §14.1).
///
/// La base, `MediaService`, l'export et la restauration obtiennent leurs clés
/// ici, jamais directement dans le secure storage. Aujourd'hui les deux clés
/// sont identiques (la clé maître de l'appareil) ; la séparation par HKDF et
/// l'enveloppement par le PIN (tâches S10 et S11 du plan sécurité) pourront
/// changer la dérivation sans toucher aux appelants.
class GestionnaireCles {
  /// [anciennesClesMedias] fournit les clés précédentes pendant une migration
  /// de clés (tâche S11) ; absent hors migration. Le déchiffrement les essaie
  /// après la clé courante (Requirement 16.5).
  GestionnaireCles(
    this._encryption, {
    Future<List<Uint8List>> Function()? anciennesClesMedias,
  }) : _anciennes = anciennesClesMedias;

  final EncryptionService _encryption;
  final Future<List<Uint8List>> Function()? _anciennes;

  /// Clé SQLCipher (32 octets). Crée la clé seulement à la première
  /// installation : si [baseExistante] est vrai et la clé absente, lève
  /// [CleDonneesAbsenteException] sans rien écrire (design §14.5).
  Future<Uint8List> clePourBase({required bool baseExistante}) async {
    final cle = await _encryption.getOrCreateDbKey(baseExistante: baseExistante);
    return Uint8List.fromList(cle);
  }

  /// Clé AES-GCM des fichiers `.enc` (32 octets). Ne crée jamais de clé : elle
  /// existe dès l'ouverture de la base.
  Future<Uint8List> clePourMedias() async {
    final cle = await _encryption.lireDbKeyExistante();
    return Uint8List.fromList(cle);
  }

  /// Clés à essayer pour **lire** un média : la courante en premier (rang 0),
  /// puis les précédentes pendant une migration. L'écriture n'utilise jamais
  /// que [clePourMedias].
  Future<List<Uint8List>> clesPourLectureMedias() async {
    return [
      await clePourMedias(),
      ...?await _anciennes?.call(),
    ];
  }
}
