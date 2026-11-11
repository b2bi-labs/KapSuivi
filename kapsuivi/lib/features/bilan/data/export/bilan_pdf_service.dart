// ignore_for_file: prefer_initializing_formals
// (les paramètres nommés ne peuvent pas être des champs privés)
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/widgets.dart' as pw;
import '../../../../core/database/app_database.dart';
import '../../../../core/utils/media_service.dart';
import '../../../settings/data/repositories/praticien_repository.dart';
import '../models/annotation_body_chart.dart';
import '../repositories/bilan_repository.dart';
import 'aplatisseur_body_chart.dart';
import 'export_bilan_pdf.dart';

/// Génère le PDF d'un bilan et l'écrit **localement** (R10.6, R11.3).
///
/// Le fichier contient des données patient **en clair** : il sort du périmètre
/// chiffré. Il est donc écrit dans le dossier **temporaire** de l'application
/// (jamais dans Documents, ni partagé via `share_plus`), et les exports de plus
/// de [dureeConservation] sont supprimés à chaque nouvelle génération. L'envoi
/// se fait par l'outil MSSanté du praticien.
class BilanPdfService {
  BilanPdfService({
    required AppDatabase db,
    required MediaService media,
    required BilanRepository bilans,
    required PraticienRepository praticiens,
    this.dureeConservation = const Duration(hours: 24),
  })  : _db = db,
        _media = media,
        _bilans = bilans,
        _praticiens = praticiens;

  final AppDatabase _db;
  final MediaService _media;
  final BilanRepository _bilans;
  final PraticienRepository _praticiens;
  final Duration dureeConservation;

  static const _dossier = 'kapsuivi_exports';
  static const _polices = {
    'base': 'assets/fonts/Roboto-Regular.ttf',
    'bold': 'assets/fonts/Roboto-Bold.ttf',
    'italic': 'assets/fonts/Roboto-Italic.ttf',
    'boldItalic': 'assets/fonts/Roboto-BoldItalic.ttf',
  };

  /// Génère le PDF du bilan [bilanUuid] et retourne le fichier écrit. Lève une
  /// [StateError] si le bilan, son traitement ou son patient n'existent plus.
  Future<File> exporter(String bilanUuid, {String texteLibre = ''}) async {
    final charge = await _bilans.charger(bilanUuid);
    if (charge == null) throw StateError('Bilan introuvable.');
    final traitement = await (_db.select(_db.traitements)
          ..where((t) => t.uuid.equals(charge.bilan.traitementUuid)))
        .getSingleOrNull();
    if (traitement == null) throw StateError('Traitement introuvable.');
    final patient = await (_db.select(_db.patients)
          ..where((x) => x.uuid.equals(traitement.patientUuid)))
        .getSingleOrNull();
    if (patient == null) throw StateError('Patient introuvable.');

    final praticien = await _praticiens.get();
    final signature = await _media.loadSignature(praticien?.signaturePath);

    final octets = await genererBilanPdf(
      ContexteExportPdf(
        patient: patient,
        traitement: traitement,
        charge: charge,
        praticien: praticien,
        signature: signature,
        texteLibre: texteLibre,
        lireMedia: (id) => _media.readRelative(BilanRepository.cheminMedia(id)),
        aplatirBodyChart: _aplatir,
      ),
      theme: await _theme(),
    );

    final dossier = await _dossierExports();
    await _purger(dossier);
    final fichier = File(p.join(dossier.path, _nomFichier(patient, charge)));
    await fichier.writeAsBytes(octets, flush: true);
    return fichier;
  }

  // ── Internes ──────────────────────────────────────────────────────────────

  Future<Uint8List?> _aplatir(
      String? fondUuid, AnnotationBodyChart annotation) async {
    if (fondUuid == null) return null;
    final fond = await (_db.select(_db.fondsBodyChart)
          ..where((f) => f.uuid.equals(fondUuid)))
        .getSingleOrNull();
    if (fond == null) return null;
    final Uint8List? image;
    if (fond.origine == 'predefini') {
      try {
        image = (await rootBundle.load(fond.imagePath)).buffer.asUint8List();
      } catch (_) {
        return null;
      }
    } else {
      image = await _media.readUnencrypted(fond.imagePath);
    }
    if (image == null) return null;
    return aplatirBodyChart(fond: image, annotation: annotation);
  }

  Future<pw.ThemeData> _theme() async {
    Future<pw.Font> police(String cle) async =>
        pw.Font.ttf(await rootBundle.load(_polices[cle]!));
    return pw.ThemeData.withFont(
      base: await police('base'),
      bold: await police('bold'),
      italic: await police('italic'),
      boldItalic: await police('boldItalic'),
    );
  }

  Future<Directory> _dossierExports() async {
    final temp = await getTemporaryDirectory();
    final dossier = Directory(p.join(temp.path, _dossier));
    await dossier.create(recursive: true);
    return dossier;
  }

  /// Supprime les exports plus anciens que [dureeConservation].
  Future<void> _purger(Directory dossier) async {
    final limite = DateTime.now().subtract(dureeConservation);
    try {
      await for (final e in dossier.list()) {
        if (e is File && (await e.lastModified()).isBefore(limite)) {
          await e.delete();
        }
      }
    } catch (_) {
      // Nettoyage au mieux : jamais bloquant pour l'export.
    }
  }

  static String _nomFichier(Patient patient, ChargementBilan charge) {
    String sain(String s) =>
        s.trim().replaceAll(RegExp(r'[^A-Za-z0-9\-]+'), '_');
    final date = DateFormat('yyyy-MM-dd').format(charge.bilan.date);
    return 'Bilan_${sain(patient.nom)}_${sain(patient.prenom)}_$date.pdf';
  }
}

final bilanPdfServiceProvider = Provider<BilanPdfService>((ref) {
  return BilanPdfService(
    db: ref.watch(appDatabaseProvider),
    media: ref.watch(mediaServiceProvider),
    bilans: ref.watch(bilanRepositoryProvider),
    praticiens: ref.watch(praticienRepositoryProvider),
  );
});
