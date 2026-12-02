import 'package:drift/drift.dart';

import '../database/app_database.dart';
import 'media_service.dart';

/// Famille d'un chemin de média, qui fixe sa racine.
enum RacineMedia {
  /// Média chiffré : relatif à `<Application Support>/media/`.
  chiffre,

  /// Fichier non chiffré : relatif à `<Application Support>/`.
  clair,
}

/// Convertit les chemins de médias **absolus** stockés en base par les anciennes
/// versions en chemins **relatifs** (spec sauvegarde-restauration, Requirement
/// 15.2 et 15.3), sans déplacer aucun fichier.
///
/// Idempotente : un chemin déjà relatif n'est pas touché. À exécuter à chaque
/// lancement (la requête ne porte que sur quelques lignes). La date de mise à
/// jour des lignes n'est pas modifiée : c'est une normalisation technique, pas
/// une édition de l'utilisateur.
class MigrationCheminsMedias {
  MigrationCheminsMedias(this._db);

  final AppDatabase _db;

  /// Convertit [chemin] en chemin relatif. Retourne `null` si [chemin] est déjà
  /// relatif (rien à faire) ou si sa racine ne peut pas être déterminée
  /// (chemin laissé tel quel : il reste lisible comme chemin absolu).
  ///
  /// [racineSupport] est le dossier Application Support **actuel** ; à défaut
  /// (ou si le chemin vient d'un autre emplacement, ex. profil renommé), la
  /// partie utile est repérée par ses dossiers connus : `media/`, `avatars/`,
  /// `signatures/`, `body_charts/`.
  static String? versRelatif(
    String chemin,
    RacineMedia racine, {
    String? racineSupport,
  }) {
    if (!MediaService.estCheminAbsolu(chemin)) return null;
    final n = MediaService.versCheminStocke(chemin);

    if (racineSupport != null) {
      final base = MediaService.versCheminStocke(racineSupport)
          .replaceFirst(RegExp(r'/+$'), '');
      if (n.startsWith('$base/')) {
        final reste = n.substring(base.length + 1);
        if (racine == RacineMedia.chiffre) {
          if (reste.startsWith('media/')) return reste.substring('media/'.length);
        } else {
          return reste;
        }
      }
    }

    final marqueurs = racine == RacineMedia.chiffre
        ? const ['/media/']
        : const ['/body_charts/'];
    for (final m in marqueurs) {
      final i = n.lastIndexOf(m);
      if (i < 0) continue;
      // `media/` est une racine à retirer ; `body_charts/` fait partie du chemin.
      return racine == RacineMedia.chiffre
          ? n.substring(i + m.length)
          : n.substring(i + 1);
    }
    if (racine == RacineMedia.chiffre) {
      for (final dossier in const ['avatars', 'signatures']) {
        final i = n.lastIndexOf('/$dossier/');
        if (i >= 0) return n.substring(i + 1);
      }
    }
    return null;
  }

  /// Convertit tous les chemins absolus de la base. Retourne le nombre de
  /// chemins convertis.
  Future<int> executer({String? racineSupport}) async {
    var converti = 0;
    await _db.transaction(() async {
      for (final p in await _db.select(_db.patients).get()) {
        final avatar = p.avatarPath;
        final rel = avatar == null
            ? null
            : versRelatif(avatar, RacineMedia.chiffre, racineSupport: racineSupport);
        if (rel == null) continue;
        await (_db.update(_db.patients)..where((t) => t.id.equals(p.id)))
            .write(PatientsCompanion(avatarPath: Value(rel)));
        converti++;
      }

      for (final p in await _db.select(_db.praticiens).get()) {
        final signature = p.signaturePath;
        final rel = signature == null
            ? null
            : versRelatif(signature, RacineMedia.chiffre,
                racineSupport: racineSupport);
        if (rel == null) continue;
        await (_db.update(_db.praticiens)..where((t) => t.id.equals(p.id)))
            .write(PraticiensCompanion(signaturePath: Value(rel)));
        converti++;
      }

      for (final f in await _db.select(_db.fondsBodyChart).get()) {
        // Les fonds prédéfinis pointent vers un asset (déjà relatif).
        if (f.origine != 'importe') continue;
        final rel = versRelatif(f.imagePath, RacineMedia.clair,
            racineSupport: racineSupport);
        if (rel == null) continue;
        await (_db.update(_db.fondsBodyChart)..where((t) => t.id.equals(f.id)))
            .write(FondsBodyChartCompanion(imagePath: Value(rel)));
        converti++;
      }
    });
    return converti;
  }
}
