// ignore_for_file: prefer_initializing_formals
// (les paramètres nommés ne peuvent pas être des champs privés)
import 'dart:typed_data';

import 'package:drift/drift.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:pdf/widgets.dart' as pw;
import '../../../../core/database/app_database.dart';
import '../../../../core/utils/media_service.dart';
import '../../../settings/data/repositories/praticien_repository.dart';
import '../models/annotation_body_chart.dart';
import '../repositories/bilan_repository.dart';
import 'aplatisseur_body_chart.dart';
import 'export_bilan_pdf.dart';

/// PDF généré en mémoire : contenu et nom de fichier proposé.
class PdfGenere {
  const PdfGenere({required this.octets, required this.nomFichier});

  final Uint8List octets;
  final String nomFichier;
}

/// Génère le PDF d'un bilan **en mémoire** (R10.6, R11.3).
///
/// Le PDF contient des données patient **en clair** : il sort du périmètre
/// chiffré. Le service n'écrit donc **aucun fichier** (ni temporaire) ; c'est
/// l'[EnregistreurPdf] qui l'écrit à l'emplacement choisi par le praticien
/// (sélecteur de fichier), sans `share_plus`. L'envoi se fait par l'outil
/// MSSanté du praticien.
class BilanPdfService {
  BilanPdfService({
    required AppDatabase db,
    required MediaService media,
    required BilanRepository bilans,
    required PraticienRepository praticiens,
  })  : _db = db,
        _media = media,
        _bilans = bilans,
        _praticiens = praticiens;

  final AppDatabase _db;
  final MediaService _media;
  final BilanRepository _bilans;
  final PraticienRepository _praticiens;

  static const _polices = {
    'base': 'assets/fonts/Roboto-Regular.ttf',
    'bold': 'assets/fonts/Roboto-Bold.ttf',
    'italic': 'assets/fonts/Roboto-Italic.ttf',
    'boldItalic': 'assets/fonts/Roboto-BoldItalic.ttf',
  };

  /// Génère le PDF du bilan [bilanUuid]. Lève une [StateError] si le bilan,
  /// son traitement ou son patient n'existent plus.
  Future<PdfGenere> generer(
    String bilanUuid, {
    String texteLibre = '',
    bool annexesScores = false,
    bool ignorerChampsVides = false,
  }) async {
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
        annexesScores: annexesScores,
        ignorerChampsVides: ignorerChampsVides,
        lireMedia: (id) => _media.readRelative(BilanRepository.cheminMedia(id)),
        aplatirBodyChart: _aplatir,
      ),
      theme: await _theme(),
    );

    return PdfGenere(
      octets: octets,
      nomFichier: _nomFichier(patient, charge),
    );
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

  /// Nom proposé : `NOM_Prénom_TitreDuBilan_date.pdf`. Les accents sont
  /// conservés ; seuls les caractères interdits dans un nom de fichier sont
  /// retirés et les espaces deviennent `_`.
  static String _nomFichier(Patient patient, ChargementBilan charge) {
    String sain(String s) => s
        .replaceAll(RegExp(r'[\\/:*?"<>|\x00-\x1f]'), '')
        .trim()
        .replaceAll(RegExp(r'\s+'), '_');
    var titre = sain(charge.bilan.titre);
    if (titre.length > 60) titre = titre.substring(0, 60);
    final date = DateFormat('yyyy-MM-dd').format(charge.bilan.date);
    final morceaux = [
      sain(patient.nom),
      sain(patient.prenom),
      if (titre.isNotEmpty) titre,
      date,
    ];
    return '${morceaux.join('_')}.pdf';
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
