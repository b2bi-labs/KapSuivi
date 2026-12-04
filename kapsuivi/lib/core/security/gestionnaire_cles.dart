import 'dart:typed_data';

import 'encryption_service.dart';

/// Point d'accès **unique** aux clés de l'appareil (spec
/// `sauvegarde-restauration`, Requirement 16.2 et design §14.1).
///
/// La base, `MediaService`, l'export et la restauration obtiennent leurs clés
/// ici, jamais directement dans le coffre. Il n'y a qu'**une** clé maître
/// (pas de sous-clés : décision de décembre 2026), disponible **seulement après
/// la saisie du PIN** (`EncryptionService.cleMaitre`). Les méthodes retournent
/// le **même exemplaire** que celui de la mémoire, sans copie : ne pas le
/// modifier ni le conserver.
class GestionnaireCles {
  GestionnaireCles(this._encryption);

  final EncryptionService _encryption;

  /// Clé SQLCipher (32 octets). Lève [CleVerrouilleeException] avant la saisie
  /// du PIN.
  Future<Uint8List> clePourBase() async => _encryption.cleMaitre;

  /// Clé des fichiers `.enc` (32 octets), la même que celle de la base.
  Future<Uint8List> clePourMedias() async => _encryption.cleMaitre;
}