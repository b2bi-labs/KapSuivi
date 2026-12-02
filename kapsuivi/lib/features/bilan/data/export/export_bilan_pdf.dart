import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../../../../core/database/app_database.dart';
import '../models/agencement_bilan.dart';
import '../models/annotation_body_chart.dart';
import '../models/definition_champ.dart';
import '../models/echelle_definition.dart';
import '../models/score_definition.dart';
import '../models/template_definition.dart';
import '../models/valeur_champ.dart';
import '../repositories/bilan_repository.dart';
import 'annexe_score_pdf.dart';

/// Données nécessaires à l'export d'un bilan en PDF (R10, design §11).
///
/// Les accès disque ou base restent derrière deux rappels asynchrones : le
/// générateur reste testable sans plateforme.
class ContexteExportPdf {
  const ContexteExportPdf({
    required this.patient,
    required this.traitement,
    required this.charge,
    required this.lireMedia,
    required this.aplatirBodyChart,
    this.praticien,
    this.signature,
    this.texteLibre = '',
    this.annexesScores = false,
  });

  final Patient patient;
  final Traitement traitement;
  final ChargementBilan charge;
  final Praticien? praticien;

  /// Image de la signature (déjà déchiffrée), si elle existe.
  final Uint8List? signature;

  /// Texte libre inséré après l'en-tête praticien (R10.2).
  final String texteLibre;

  /// Détail de chaque score réalisé en **annexe** à la fin du PDF ; dans le
  /// corps, le score garde son rendu habituel suivi de « Score complet en
  /// annexe N ». Les annexes sont numérotées dans l'ordre du document.
  final bool annexesScores;

  /// Octets déchiffrés d'une photo de bilan, par `id` ; null si introuvable.
  final Future<Uint8List?> Function(String mediaId) lireMedia;

  /// Image (PNG) du fond [fondUuid] avec son calque d'annotation aplati ;
  /// null si le fond est introuvable (R10.4).
  final Future<Uint8List?> Function(
      String? fondUuid, AnnotationBodyChart annotation) aplatirBodyChart;
}

/// Informations obligatoires du praticien qui manquent à l'en-tête (R10.7).
List<String> problemesEntetePraticien(Praticien? p) => [
      if (p == null || p.nomPrenom.trim().isEmpty) 'le nom et prénom',
      if (p == null || p.profession.trim().isEmpty) 'la profession',
    ];

/// Génère le PDF d'un bilan : en-tête praticien, texte libre, signature,
/// patient, puis sections à la suite (R10.1–R10.5). Sont **exclus** les
/// éléments désactivés, invisibles PDF (eux-mêmes ou par un ancêtre) et les
/// champs vidéo.
///
/// [theme] : polices (par défaut Helvetica, sans accents hors Latin-1) ;
/// [compresser] faux pour inspecter le flux dans les tests.
Future<Uint8List> genererBilanPdf(
  ContexteExportPdf ctx, {
  pw.ThemeData? theme,
  bool compresser = true,
}) async {
  final rendu = _RenduPdf(ctx);
  final contenu = await rendu.construire();
  final doc = pw.Document(compress: compresser, theme: theme);
  doc.addPage(
    pw.MultiPage(
      // Limite par défaut : 20 pages. Un bilan long (photos, schémas) et une
      // page par annexe de score la dépassent aisément.
      maxPages: 300,
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.fromLTRB(40, 36, 40, 40),
      build: (_) => contenu,
      footer: (c) => pw.Container(
        alignment: pw.Alignment.centerRight,
        margin: const pw.EdgeInsets.only(top: 8),
        child: pw.Text(
          '${ctx.patient.nomAffichage} · Page ${c.pageNumber} / ${c.pagesCount}',
          style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey600),
        ),
      ),
    ),
  );
  return doc.save();
}

// ── Rendu ───────────────────────────────────────────────────────────────────

const _primaire = PdfColor.fromInt(0xFF005F73);
const _gris = PdfColors.grey600;

class _RenduPdf {
  _RenduPdf(this.ctx);

  final ContexteExportPdf ctx;
  final List<pw.Widget> _sortie = [];

  /// Annexes de score, ajoutées après toutes les sections.
  final List<pw.Widget> _annexes = [];
  int _numeroAnnexe = 0;

  ChargementBilan get _charge => ctx.charge;

  Future<List<pw.Widget>> construire() async {
    _entete();
    for (final section in _charge.agencement.sections) {
      final visibles = section.elements.where(_exportable).toList();
      if (visibles.isEmpty) continue; // section sans contenu exportable
      _sortie.add(pw.SizedBox(height: 10));
      _sortie.add(pw.Container(
        width: double.infinity,
        padding: const pw.EdgeInsets.only(bottom: 3),
        decoration: const pw.BoxDecoration(
          border: pw.Border(bottom: pw.BorderSide(color: _primaire, width: 1)),
        ),
        child: pw.Text(
          section.titre.isEmpty ? 'Sans titre' : section.titre,
          style: pw.TextStyle(
              fontSize: 14, fontWeight: pw.FontWeight.bold, color: _primaire),
        ),
      ));
      for (final e in visibles) {
        await _element(e, niveau: 0);
      }
    }
    _sortie.addAll(_annexes);
    return _sortie;
  }

  // ── En-tête ───────────────────────────────────────────────────────────────

  void _entete() {
    final p = ctx.praticien;
    final lignesPraticien = <String>[
      if (p?.adresse != null && p!.adresse!.trim().isNotEmpty)
        ...p.adresse!.trim().split('\n'),
      if (_rempli(p?.telephone)) 'Tél. : ${p!.telephone}',
      if (_rempli(p?.messagerieSecurisee)) 'MSSanté : ${p!.messagerieSecurisee}',
      if (_rempli(p?.courriel)) 'Courriel : ${p!.courriel}',
      if (_rempli(p?.numeroAdeli)) 'N° ADELI : ${p!.numeroAdeli}',
      if (_rempli(p?.numeroRpps)) 'N° RPPS : ${p!.numeroRpps}',
    ];
    final naissance = DateFormat('dd/MM/yyyy').format(ctx.patient.dateNaissance);
    // Praticien à gauche, patient en haut à droite (sous une ligne « Patient : »).
    _sortie.add(pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Expanded(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              if (p != null && p.nomPrenom.trim().isNotEmpty)
                pw.Text(p.nomPrenom,
                    style: pw.TextStyle(
                        fontSize: 13, fontWeight: pw.FontWeight.bold)),
              if (p != null && p.profession.trim().isNotEmpty)
                pw.Text(p.profession, style: const pw.TextStyle(fontSize: 10)),
              for (final l in lignesPraticien)
                pw.Text(l,
                    style: const pw.TextStyle(fontSize: 9, color: _gris)),
            ],
          ),
        ),
        pw.SizedBox(width: 16),
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text('Patient :',
                style: const pw.TextStyle(fontSize: 9, color: _gris)),
            pw.Text(ctx.patient.nomAffichage,
                style: pw.TextStyle(
                    fontSize: 11, fontWeight: pw.FontWeight.bold)),
            pw.Text('Né(e) le $naissance',
                style: const pw.TextStyle(fontSize: 10)),
          ],
        ),
      ],
    ));

    // Texte libre, puis signature : sans texte, pas de signature (R10.2).
    if (ctx.texteLibre.trim().isNotEmpty) {
      _sortie.add(pw.SizedBox(height: 10));
      _sortie.add(pw.Text(ctx.texteLibre.trim(),
          style: const pw.TextStyle(fontSize: 10)));
      final signature = _image(ctx.signature);
      if (signature != null) {
        _sortie.add(pw.SizedBox(height: 8));
        _sortie.add(pw.SizedBox(height: 50, child: signature));
      }
    }

    _sortie.add(pw.SizedBox(height: 12));
    _sortie.add(pw.Divider(color: PdfColors.grey400, height: 1));
    _sortie.add(pw.SizedBox(height: 8));

    // Traitement et bilan.
    _sortie.add(pw.Text('Traitement : ${ctx.traitement.titre}',
        style: const pw.TextStyle(fontSize: 10)));
    _sortie.add(pw.SizedBox(height: 10));
    _sortie.add(pw.Text(_charge.bilan.titre,
        style: pw.TextStyle(
            fontSize: 18, fontWeight: pw.FontWeight.bold, color: _primaire)));
    _sortie.add(pw.Text(
        'Bilan du ${DateFormat('dd/MM/yyyy').format(_charge.bilan.date)}',
        style: const pw.TextStyle(fontSize: 10, color: _gris)));
  }

  static bool _rempli(String? s) => s != null && s.trim().isNotEmpty;

  pw.Widget? _image(Uint8List? octets, {pw.BoxFit fit = pw.BoxFit.contain}) {
    if (octets == null) return null;
    try {
      return pw.Image(pw.MemoryImage(octets), fit: fit);
    } catch (_) {
      return null; // format non pris en charge (autre que JPEG / PNG)
    }
  }

  // ── Éléments ──────────────────────────────────────────────────────────────

  /// Exporté ? Un élément désactivé ou invisible PDF est exclu avec tout son
  /// contenu ; un champ vidéo l'est toujours (R10.5).
  bool _visible(ElementBilan e, {bool enCase = false}) {
    if (!enCase && (e.desactive || e.invisiblePdf)) return false;
    if (e is ChampBilan) {
      final d = _charge.definitions[e.ligneeUuid];
      if (d == null || d.type == TypeChamp.video) return false;
    }
    return true;
  }

  /// Apporte du contenu à l'export ? Un élément visible ([_visible]) mais
  /// **vide** est omis, titre compris : un bloc dont aucun champ ni texte n'est
  /// exporté (tous désactivés, invisibles PDF ou vidéo, ou blocs eux-mêmes
  /// vides), un tableau ou des colonnes sans aucune case exportée. Une section
  /// n'est affichée que si l'un de ses éléments l'est. Un champ sans valeur
  /// reste exporté (« — ») : il n'est pas vide au sens de l'export.
  bool _exportable(ElementBilan e) {
    if (!_visible(e)) return false;
    return switch (e) {
      ChampBilan() || TexteBilan() => true,
      BlocBilan b => b.elements.any(_exportable),
      TableauBilan t => t.cases.any((ligne) => ligne.any((c) =>
          c is TexteBilan || (c is ChampBilan && _visible(c, enCase: true)))),
      ColonnesBilan c => c.colonnes.any((col) => col.any(_exportable)),
    };
  }

  Future<void> _element(ElementBilan e, {required int niveau}) async {
    final retrait = niveau * 10.0;
    switch (e) {
      case ChampBilan c:
        final w = await _champ(c, avecLibelle: true);
        if (w != null) _ajouter(w, retrait);
      case TexteBilan t:
        _ajouter(
          pw.Text(
            t.contenu,
            style: pw.TextStyle(
              fontSize: 10,
              fontWeight: t.gras ? pw.FontWeight.bold : null,
              fontStyle: t.italique ? pw.FontStyle.italic : null,
            ),
          ),
          retrait,
        );
      case BlocBilan b:
        _ajouter(_titre(b.titre, niveau), retrait);
        for (final enfant in b.elements.where(_exportable)) {
          await _element(enfant, niveau: niveau + 1);
        }
      case TableauBilan t:
        if (t.titre.isNotEmpty) _ajouter(_titre(t.titre, niveau), retrait);
        _ajouter(await _tableau(t), retrait);
      case ColonnesBilan c:
        if (c.titre.isNotEmpty) _ajouter(_titre(c.titre, niveau), retrait);
        _ajouter(await _colonnes(c), retrait);
    }
  }

  void _ajouter(pw.Widget w, double retrait) {
    _sortie.add(pw.Padding(
      padding: pw.EdgeInsets.only(left: retrait, top: 4, bottom: 2),
      child: w,
    ));
  }

  pw.Widget _titre(String titre, int niveau) {
    const tailles = [12.0, 11.0, 10.5];
    return pw.Text(
      titre.isEmpty ? 'Sans titre' : titre,
      style: pw.TextStyle(
        fontSize: tailles[niveau.clamp(0, 2)],
        fontWeight: pw.FontWeight.bold,
        color: _primaire,
      ),
    );
  }

  Future<pw.Widget> _tableau(TableauBilan t) async {
    final lignes = <pw.TableRow>[];
    for (final ligne in t.cases) {
      final cellules = <pw.Widget>[];
      for (final c in ligne) {
        pw.Widget contenu = pw.SizedBox();
        if (c is ChampBilan && _visible(c, enCase: true)) {
          contenu = await _champ(c, avecLibelle: false) ?? pw.SizedBox();
        } else if (c is TexteBilan) {
          contenu = pw.Text(c.contenu, style: const pw.TextStyle(fontSize: 9));
        }
        cellules.add(pw.Padding(
            padding: const pw.EdgeInsets.all(4), child: contenu));
      }
      lignes.add(pw.TableRow(
          verticalAlignment: pw.TableCellVerticalAlignment.middle,
          children: cellules));
    }
    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey500, width: 0.5),
      children: lignes,
    );
  }

  Future<pw.Widget> _colonnes(ColonnesBilan c) async {
    final colonnes = <pw.Widget>[];
    for (final colonne in c.colonnes) {
      final contenu = <pw.Widget>[];
      for (final e in colonne.where(_visible)) {
        if (e is ChampBilan) {
          final w = await _champ(e, avecLibelle: true);
          if (w != null) {
            contenu.add(pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 4), child: w));
          }
        } else if (e is TexteBilan) {
          contenu.add(pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 4),
              child: pw.Text(e.contenu,
                  style: const pw.TextStyle(fontSize: 10))));
        }
      }
      colonnes.add(pw.Expanded(
        child: pw.Padding(
          padding: const pw.EdgeInsets.only(right: 8),
          child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: contenu),
        ),
      ));
    }
    return pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start, children: colonnes);
  }

  // ── Champs ────────────────────────────────────────────────────────────────

  Future<pw.Widget?> _champ(ChampBilan c, {required bool avecLibelle}) async {
    final d = _charge.definitions[c.ligneeUuid];
    if (d == null || d.type == TypeChamp.video) return null;
    final valeur = _charge.valeurs[c.ligneeUuid];
    // Choix compact : réponse à la suite du libellé.
    if (avecLibelle && d.champ.compact) return _choixCompact(d, valeur);
    final contenu = await _contenu(d, valeur);
    if (!avecLibelle) return contenu;
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(d.libelle,
            style: pw.TextStyle(
                fontSize: 10,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.grey800)),
        pw.SizedBox(height: 2),
        contenu,
      ],
    );
  }

  pw.Widget _texte(String s, {double taille = 10}) =>
      pw.Text(s, style: pw.TextStyle(fontSize: taille));

  pw.Widget _vide() =>
      pw.Text('—', style: const pw.TextStyle(fontSize: 10, color: _gris));

  Future<pw.Widget> _contenu(DefinitionChamp d, ValeurChamp? v) async {
    final champ = d.champ;
    switch (d.type) {
      case TypeChamp.texteCourt:
      case TypeChamp.texteLong:
        final t = v is ValeurTexte ? v.texte.trim() : '';
        return t.isEmpty ? _vide() : _texte(t);
      case TypeChamp.mesure:
        if (v is! ValeurNombre || v.valeur == null) return _vide();
        final unite = champ.unite;
        return _texte(
            '${formatNombre(v.valeur!)}${unite == null ? '' : ' $unite'}');
      case TypeChamp.echelle:
        return _echelle(champ, v);
      case TypeChamp.choixUnique:
      case TypeChamp.listeDeroulante:
        return _choix(champ, v);
      case TypeChamp.choixMultiple:
        return _choixMultiple(champ, v);
      case TypeChamp.photo:
        return await _photos(v);
      case TypeChamp.bodyChart:
        return await _bodyChart(champ, v);
      case TypeChamp.score:
        return _score(d, v);
      case TypeChamp.video:
        return pw.SizedBox(); // exclu en amont
    }
  }

  pw.Widget _echelle(ChampModele champ, ValeurChamp? v) {
    if (v is! ValeurNombre) return _vide();
    final precision = (v.precision ?? '').trim();
    if (v.valeur == null) {
      return precision.isEmpty ? _vide() : _texte(precision);
    }
    final plage = EchelleOps.plageDe(champ.echellePlages, v.valeur!);
    final couleur = plage == null
        ? PdfColors.black
        : PdfColor.fromInt(couleurLisible(plage.couleur, 0xFFFFFFFF));
    final unite = champ.unite;
    final texte = '${formatNombre(v.valeur!)}${unite == null ? '' : ' $unite'}'
        '${plage?.libelle == null ? '' : ' · ${plage!.libelle}'}';
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Row(mainAxisSize: pw.MainAxisSize.min, children: [
          if (plage != null)
            pw.Container(
              width: 8,
              height: 8,
              margin: const pw.EdgeInsets.only(right: 5),
              decoration: pw.BoxDecoration(
                  color: PdfColor.fromInt(plage.couleur),
                  shape: pw.BoxShape.circle),
            ),
          pw.Text(texte,
              style: pw.TextStyle(
                  fontSize: 10,
                  fontWeight: pw.FontWeight.bold,
                  color: couleur)),
        ]),
        if (precision.isNotEmpty) _texte(precision, taille: 9),
      ],
    );
  }

  /// Réponse d'un choix unique / liste déroulante en texte (option choisie et
  /// précision) ; null si aucune.
  String? _reponseChoix(ChampModele champ, ValeurChamp? v) {
    if (v is! ValeurChoix || v.option == null) return null;
    final options = champ.options;
    if (v.option! < 0 || v.option! >= options.length) return null;
    final base = (v.texte ?? '').trim().isNotEmpty
        ? v.texte!.trim()
        : options[v.option!].libelle;
    final precision = (v.precision ?? '').trim();
    return precision.isEmpty ? base : '$base — $precision';
  }

  /// Réponse d'un choix multiple sur une ligne (options séparées par une
  /// virgule) ; null si aucune.
  String? _reponseChoixMultiple(ChampModele champ, ValeurChamp? v) {
    if (v is! ValeurChoixMultiple || v.options.isEmpty) return null;
    final options = champ.options;
    final reponses = <String>[];
    for (final o in v.options) {
      if (o.option < 0 || o.option >= options.length) continue;
      final precision = (o.precision ?? '').trim();
      reponses.add(
          '${options[o.option].libelle}${precision.isEmpty ? '' : ' — $precision'}');
    }
    return reponses.isEmpty ? null : reponses.join(', ');
  }

  pw.Widget _choix(ChampModele champ, ValeurChamp? v) {
    final r = _reponseChoix(champ, v);
    return r == null ? _vide() : _texte(r);
  }

  /// Choix **compact** : libellé puis réponse sur la **même ligne** si la
  /// place suffit, sinon la réponse passe à la ligne (`Wrap`).
  pw.Widget _choixCompact(DefinitionChamp d, ValeurChamp? v) {
    final champ = d.champ;
    final reponse = d.type == TypeChamp.choixMultiple
        ? _reponseChoixMultiple(champ, v)
        : _reponseChoix(champ, v);
    return pw.Wrap(
      spacing: 6,
      runSpacing: 2,
      crossAxisAlignment: pw.WrapCrossAlignment.center,
      children: [
        pw.Text('${d.libelle} :',
            style: pw.TextStyle(
                fontSize: 10,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.grey800)),
        reponse == null ? _vide() : _texte(reponse),
      ],
    );
  }

  pw.Widget _choixMultiple(ChampModele champ, ValeurChamp? v) {
    if (v is! ValeurChoixMultiple || v.options.isEmpty) return _vide();
    final options = champ.options;
    final lignes = <pw.Widget>[];
    for (final o in v.options) {
      if (o.option < 0 || o.option >= options.length) continue;
      final precision = (o.precision ?? '').trim();
      lignes.add(_texte(
          '• ${options[o.option].libelle}${precision.isEmpty ? '' : ' — $precision'}'));
    }
    if (lignes.isEmpty) return _vide();
    return pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start, children: lignes);
  }

  Future<pw.Widget> _photos(ValeurChamp? v) async {
    if (v is! ValeurMedias || v.medias.isEmpty) return _vide();
    final images = <pw.Widget>[];
    for (final m in v.medias) {
      final image = _image(await ctx.lireMedia(m.id));
      images.add(pw.SizedBox(
        width: 150,
        height: 150,
        child: image ??
            pw.Center(
                child: pw.Text('(photo indisponible)',
                    style: const pw.TextStyle(fontSize: 8, color: _gris))),
      ));
    }
    return pw.Wrap(spacing: 6, runSpacing: 6, children: images);
  }

  Future<pw.Widget> _bodyChart(ChampModele champ, ValeurChamp? v) async {
    final valeur = v is ValeurBodyChart ? v : null;
    final fond = valeur?.fondUuid ?? champ.fondUuid;
    final annotation = AnnotationBodyChart.fromJson(valeur?.annotation) ??
        const AnnotationBodyChart();
    final image = _image(await ctx.aplatirBodyChart(fond, annotation));
    if (image == null) {
      return pw.Text('(schéma indisponible)',
          style: const pw.TextStyle(fontSize: 9, color: _gris));
    }
    return pw.SizedBox(width: 260, child: image);
  }

  pw.Widget _score(DefinitionChamp d, ValeurChamp? v) {
    final score = d.scoreFige;
    if (score == null) {
      return pw.Text('Score indisponible',
          style: const pw.TextStyle(fontSize: 10, color: _gris));
    }
    if (v is! ValeurScore) return _vide();
    final lignes = <pw.Widget>[];
    for (final r in score.resultats) {
      final valeur = v.resultats[r.id];
      lignes.add(pw.Row(
        mainAxisSize: pw.MainAxisSize.min,
        children: [
          pw.Text('${r.libelle.isEmpty ? r.id : r.libelle} : ',
              style: const pw.TextStyle(fontSize: 10)),
          pw.Text(valeur == null ? '—' : r.formater(valeur),
              style:
                  pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
        ],
      ));
    }
    final interp = v.interpretation;
    if (interp != null && interp.texte.isNotEmpty) {
      final couleur = interp.couleur == null
          ? PdfColors.black
          : PdfColor.fromInt(couleurLisible(interp.couleur!, 0xFFFFFFFF));
      lignes.add(pw.SizedBox(height: 2));
      lignes.add(pw.Text(interp.texte,
          style: pw.TextStyle(
              fontSize: 10, fontWeight: pw.FontWeight.bold, color: couleur)));
    }
    if (v.commentaire.trim().isNotEmpty) {
      lignes.add(pw.SizedBox(height: 2));
      lignes.add(pw.Text(v.commentaire.trim(),
          style: pw.TextStyle(fontSize: 9, fontStyle: pw.FontStyle.italic)));
    }
    if (ctx.annexesScores && v.saisie.isNotEmpty) {
      // Rendu inchangé + renvoi ; le détail est rangé en fin de document.
      final numero = ++_numeroAnnexe;
      lignes.add(pw.SizedBox(height: 2));
      lignes.add(pw.Text('Score complet en annexe $numero',
          style: pw.TextStyle(
              fontSize: 8, fontStyle: pw.FontStyle.italic, color: _gris)));
      _annexes.addAll(construireAnnexeScore(
        numero: numero,
        titre: d.libelle,
        score: score,
        valeur: v,
      ));
    }
    return pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start, children: lignes);
  }
}
