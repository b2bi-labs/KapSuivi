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
    this.ignorerChampsVides = false,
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

  /// Omet les champs sans valeur (au lieu de « — »). Un bloc, un tableau ou
  /// une section qui n'a plus aucun contenu est omis à son tour.
  final bool ignorerChampsVides;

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
  bool garderTitres = true,
}) async {
  // Les titres sont gardés avec l'élément qui les suit (jamais de saut de page
  // juste après un titre). Un groupe plus haut qu'une page ne peut pas être
  // placé : dans ce cas rare, on regénère sans regroupement plutôt que
  // d'échouer. [garderTitres] faux : pas de regroupement (tests).
  if (!garderTitres) {
    return _assembler(ctx, theme, compresser, garderTitres: false);
  }
  try {
    return await _assembler(ctx, theme, compresser, garderTitres: true);
  } catch (_) {
    return _assembler(ctx, theme, compresser, garderTitres: false);
  }
}

Future<Uint8List> _assembler(
  ContexteExportPdf ctx,
  pw.ThemeData? theme,
  bool compresser, {
  required bool garderTitres,
}) async {
  final rendu = _RenduPdf(ctx);
  final contenu = await rendu.construire(garderTitres: garderTitres);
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

/// Léger retrait à gauche des champs (hors textes fixes et blocs).
const double _retraitChamp = 8;

class _RenduPdf {
  _RenduPdf(this.ctx);

  final ContexteExportPdf ctx;
  final List<pw.Widget> _sortie = [];

  /// Indices de [_sortie] qui sont des **titres** (bilan, section, bloc…) : ils
  /// sont gardés avec l'élément qui les suit.
  final Set<int> _titres = {};

  /// Indices d'éléments trop volumineux pour être regroupés avec le titre qui
  /// les précède (un groupe doit tenir sur une page).
  final Set<int> _volumineux = {};

  /// Annexes de score, ajoutées après toutes les sections.
  final List<pw.Widget> _annexes = [];
  int _numeroAnnexe = 0;

  ChargementBilan get _charge => ctx.charge;

  /// Garde titres et éléments entiers sur une page (voir [_groupes]).
  bool _garder = true;

  Future<List<pw.Widget>> construire({bool garderTitres = true}) async {
    _garder = garderTitres;
    _entete();
    for (final section in _charge.agencement.sections) {
      final visibles = section.elements.where(_exportable).toList();
      if (visibles.isEmpty) continue; // section sans contenu exportable
      _ajouterBrut(pw.SizedBox(height: 10), titre: true);
      _ajouterBrut(
        pw.Container(
          width: double.infinity,
          padding: const pw.EdgeInsets.only(bottom: 3),
          decoration: const pw.BoxDecoration(
            border:
                pw.Border(bottom: pw.BorderSide(color: _primaire, width: 1)),
          ),
          child: pw.Text(
            section.titre.isEmpty ? 'Sans titre' : section.titre,
            style: pw.TextStyle(
                fontSize: 14, fontWeight: pw.FontWeight.bold, color: _primaire),
          ),
        ),
        titre: true,
      );
      for (final e in visibles) {
        await _element(e, niveau: 0);
      }
    }
    return [
      if (garderTitres) ..._groupes() else ..._sortie,
      ..._annexes,
    ];
  }

  void _ajouterBrut(pw.Widget w,
      {bool titre = false, bool volumineux = false}) {
    if (titre) _titres.add(_sortie.length);
    if (volumineux) _volumineux.add(_sortie.length);
    _sortie.add(w);
  }

  /// Regroupe chaque suite de titres avec l'élément qui la suit, en un bloc
  /// insécable : la page ne change jamais entre un titre et son contenu.
  List<pw.Widget> _groupes() {
    final out = <pw.Widget>[];
    var i = 0;
    while (i < _sortie.length) {
      if (!_titres.contains(i)) {
        out.add(_sortie[i++]);
        continue;
      }
      final groupe = <pw.Widget>[];
      while (i < _sortie.length && _titres.contains(i)) {
        groupe.add(_sortie[i++]);
      }
      if (i < _sortie.length && !_volumineux.contains(i)) {
        groupe.add(_sortie[i++]);
      }
      out.add(groupe.length == 1
          ? groupe.first
          : pw.Inseparable(
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                mainAxisSize: pw.MainAxisSize.min,
                children: groupe,
              ),
            ));
    }
    return out;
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
          style: const pw.TextStyle(fontSize: 10),
          textAlign: pw.TextAlign.justify));
      final signature = _image(ctx.signature);
      if (signature != null) {
        _sortie.add(pw.SizedBox(height: 8));
        _sortie.add(pw.SizedBox(height: 50, child: signature));
      }
    }

    _sortie.add(pw.SizedBox(height: 12));
    _sortie.add(pw.Divider(color: PdfColors.grey400, height: 1));
    _sortie.add(pw.SizedBox(height: 8));

    // Bilan : titre et sous-titre (le nom du traitement n'est pas repris).
    _ajouterBrut(
        pw.Text(_charge.bilan.titre,
            style: pw.TextStyle(
                fontSize: 18,
                fontWeight: pw.FontWeight.bold,
                color: _primaire)),
        titre: true);
    _ajouterBrut(
        pw.Text(
            'Bilan du ${DateFormat('dd/MM/yyyy').format(_charge.bilan.date)}',
            style: const pw.TextStyle(fontSize: 10, color: _gris)),
        titre: true);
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
  ///
  /// [pourCible] : évaluation du contenu d'un bloc ou tableau **cible d'un
  /// lien** ([_cibleExportee]) ; les textes liés n'y comptent pas comme contenu
  /// (ils suivent une autre cible : cela évite toute boucle de liens).
  bool _exportable(ElementBilan e, {bool pourCible = false}) {
    if (e is TexteBilan) return _texteAffiche(e, pourCible: pourCible);
    if (!_visible(e)) return false;
    return switch (e) {
      ChampBilan c => _renseigne(c),
      TexteBilan() => true,
      BlocBilan b => b.elements.any((x) => _exportable(x, pourCible: pourCible)),
      TableauBilan t => t.cases.any((ligne) => ligne.any((c) =>
          (c is TexteBilan &&
              _texteAffiche(c, enCase: true, pourCible: pourCible)) ||
          (c is ChampBilan && _visible(c, enCase: true) && _renseigne(c)))),
      ColonnesBilan c => c.colonnes.any(
          (col) => col.any((x) => _exportable(x, pourCible: pourCible))),
    };
  }

  /// Éléments de l'agencement par uuid, avec leurs états effectifs.
  late final Map<String, NoeudBilan> _noeuds = {
    for (final n in _charge.agencement.parcourir()) n.element.uuid: n,
  };

  /// Un texte fixe est-il imprimé ? Non lié : son attribut « invisible PDF »
  /// (ignoré en case de tableau, où seuls ceux du tableau comptent). Lié à un
  /// champ, bloc ou tableau : il suit l'impression de sa cible. Une cible
  /// introuvable est traitée comme l'absence de lien.
  bool _texteAffiche(TexteBilan t,
      {bool enCase = false, bool pourCible = false}) {
    final lie = t.lieA;
    if (lie != null && _noeuds.containsKey(lie)) {
      return !pourCible && _cibleExportee(lie);
    }
    return enCase || !t.invisiblePdf;
  }

  /// La cible d'un lien figure-t-elle dans le PDF ? Non si elle (ou un
  /// ancêtre) est désactivée ou invisible PDF, si c'est une vidéo, ou si elle
  /// n'est pas exportée parce que vide (option « champs non remplis »).
  bool _cibleExportee(String uuid) {
    final n = _noeuds[uuid]!;
    if (n.desactiveEffectif || n.invisiblePdfEffectif) return false;
    return switch (n.element) {
      ChampBilan c => () {
          final d = _charge.definitions[c.ligneeUuid];
          return d != null && d.type != TypeChamp.video && _renseigne(c);
        }(),
      final e => _exportable(e, pourCible: true),
    };
  }

  /// Faux si l'option « ignorer les champs vides » est active et que le champ
  /// n'a pas de valeur.
  bool _renseigne(ChampBilan c) {
    if (!ctx.ignorerChampsVides) return true;
    final d = _charge.definitions[c.ligneeUuid];
    if (d == null) return true;
    final v = _charge.valeurs[c.ligneeUuid];
    switch (d.type) {
      case TypeChamp.texteCourt:
      case TypeChamp.texteLong:
        return v is ValeurTexte && v.texte.trim().isNotEmpty;
      case TypeChamp.mesure:
        return v is ValeurNombre &&
            (v.valeur != null || (v.precision ?? '').trim().isNotEmpty);
      case TypeChamp.echelle:
        return v is ValeurNombre &&
            (v.valeur != null || (v.precision ?? '').trim().isNotEmpty);
      case TypeChamp.choixUnique:
      case TypeChamp.listeDeroulante:
        return _reponseChoix(d.champ, v) != null;
      case TypeChamp.choixMultiple:
        return _reponseChoixMultiple(d.champ, v) != null;
      case TypeChamp.photo:
        return v is ValeurMedias && v.medias.isNotEmpty;
      case TypeChamp.bodyChart:
        if (v is! ValeurBodyChart) return false;
        final a = AnnotationBodyChart.fromJson(v.annotation);
        return a != null && !a.estVide;
      case TypeChamp.score:
        return v is ValeurScore &&
            (v.saisie.isNotEmpty || v.commentaire.trim().isNotEmpty);
      case TypeChamp.video:
        return false;
    }
  }

  Future<void> _element(ElementBilan e, {required int niveau}) async {
    final retrait = niveau * 10.0;
    switch (e) {
      case ChampBilan c:
        final w = await _champ(c, avecLibelle: true);
        if (w != null) {
          final v = _charge.valeurs[c.ligneeUuid];
          // Beaucoup de photos : trop haut pour être gardé avec un titre.
          _ajouter(w, retrait + _retraitChamp,
              volumineux: v is ValeurMedias && v.medias.length > 6);
        }
      case TexteBilan t:
        _ajouter(_texteFixe(t), retrait);
      case BlocBilan b:
        _ajouter(_titre(b.titre, niveau), retrait, titre: true);
        for (final enfant in b.elements.where(_exportable)) {
          await _element(enfant, niveau: niveau + 1);
        }
      case TableauBilan t:
        if (t.titre.isNotEmpty) {
          _ajouter(_titre(t.titre, niveau), retrait, titre: true);
        }
        _ajouter(await _tableau(t), retrait, volumineux: t.nbLignes > 10);
      case ColonnesBilan c:
        if (c.titre.isNotEmpty) {
          _ajouter(_titre(c.titre, niveau), retrait, titre: true);
        }
        _ajouter(await _colonnes(c, niveau: niveau), retrait,
            volumineux: c.colonnes.fold<int>(0, (n, col) => n + col.length) > 10);
    }
  }

  void _ajouter(pw.Widget w, double retrait,
      {bool titre = false, bool volumineux = false}) {
    // Un élément (champ avec son libellé, score encadré, tableau court…) ne se
    // coupe pas entre deux pages : un cadre ou un libellé ne reste pas seul
    // en bas de page. Les éléments volumineux restent sécables.
    final entier = _garder && !titre && !volumineux;
    _ajouterBrut(
      pw.Padding(
        padding: pw.EdgeInsets.only(left: retrait, top: 4, bottom: 2),
        child: entier ? pw.Inseparable(child: w) : w,
      ),
      titre: titre,
      volumineux: volumineux,
    );
  }

  /// Texte fixe avec sa mise en forme (gras, italique), où qu'il soit : page,
  /// colonne ou case de tableau.
  pw.Widget _texteFixe(TexteBilan t, {double taille = 10}) => pw.Text(
        t.contenu,
        style: pw.TextStyle(
          fontSize: taille,
          fontWeight: t.gras ? pw.FontWeight.bold : pw.FontWeight.normal,
          fontStyle: t.italique ? pw.FontStyle.italic : pw.FontStyle.normal,
        ),
      );

  pw.Widget _titre(String titre, int niveau) {
    const tailles = [12.0, 11.0, 10.5, 10.0];
    return pw.Text(
      titre.isEmpty ? 'Sans titre' : titre,
      style: pw.TextStyle(
        fontSize: tailles[niveau.clamp(0, tailles.length - 1)],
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
        if (c is ChampBilan && _visible(c, enCase: true) && _renseigne(c)) {
          contenu = await _champ(c, avecLibelle: false) ?? pw.SizedBox();
        } else if (c is TexteBilan && _texteAffiche(c, enCase: true)) {
          contenu = _texteFixe(c, taille: 9);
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

  /// [niveau] : niveau du bloc colonnes (taille du titre d'un bloc titré qu'il
  /// contient).
  Future<pw.Widget> _colonnes(ColonnesBilan c, {int niveau = 0}) async {
    final colonnes = <pw.Widget>[];
    for (final colonne in c.colonnes) {
      final contenu = await _contenuColonne(colonne, niveau + 1);
      // Colonne sans rien à exporter : omise, les autres se partagent la
      // largeur (3 colonnes dont une vide : 2 ; 2 dont une vide : 1).
      if (contenu.isEmpty) continue;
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

  /// Contenu exporté d'une colonne (ou d'un bloc titré qu'elle contient) :
  /// champs, textes fixes et blocs titrés, ces derniers avec leur titre et leur
  /// contenu en retrait. Un tableau ou des colonnes dans un bloc titré sont
  /// rendus tels quels. [niveau] : niveau du titre des blocs de cette liste.
  Future<List<pw.Widget>> _contenuColonne(
      List<ElementBilan> elements, int niveau) async {
    final contenu = <pw.Widget>[];
    for (final e in elements.where(_exportable)) {
      switch (e) {
        case ChampBilan():
          final w = await _champ(e, avecLibelle: true);
          if (w != null) {
            contenu.add(pw.Padding(
                padding:
                    const pw.EdgeInsets.only(left: _retraitChamp, bottom: 4),
                child: w));
          }
        case TexteBilan():
          contenu.add(pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 4),
              child: _texteFixe(e)));
        case BlocBilan():
          contenu.add(pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 2),
              child: _titre(e.titre, niveau)));
          contenu.add(pw.Padding(
              padding: const pw.EdgeInsets.only(left: _retraitChamp),
              child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: await _contenuColonne(e.elements, niveau + 1))));
        case TableauBilan():
          if (e.titre.isNotEmpty) {
            contenu.add(pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 2),
                child: _titre(e.titre, niveau)));
          }
          contenu.add(pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 4),
              child: await _tableau(e)));
        case ColonnesBilan():
          if (e.titre.isNotEmpty) {
            contenu.add(pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 2),
                child: _titre(e.titre, niveau)));
          }
          contenu.add(pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 4),
              child: await _colonnes(e, niveau: niveau)));
      }
    }
    return contenu;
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
    final champPdf = pw.Column(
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
    return d.type == TypeChamp.score ? _cadreScore(champPdf) : champPdf;
  }

  /// Cadre d'un **score** (libellé, résultats, interprétation) : fond gris très
  /// clair, bordure fine et coins arrondis, pour le repérer dans le document.
  pw.Widget _cadreScore(pw.Widget contenu) => pw.Container(
        width: double.infinity,
        padding: const pw.EdgeInsets.fromLTRB(10, 7, 10, 8),
        decoration: pw.BoxDecoration(
          color: const PdfColor.fromInt(0xFFFAFBFB), // quasi blanc
          border: pw.Border.all(color: PdfColors.grey400, width: 0.6),
          borderRadius: pw.BorderRadius.circular(8),
        ),
        child: contenu,
      );

  pw.Widget _texte(String s, {double taille = 10, bool justifie = false}) =>
      pw.Text(s,
          style: pw.TextStyle(fontSize: taille),
          textAlign: justifie ? pw.TextAlign.justify : null);

  pw.Widget _vide() =>
      pw.Text('—', style: const pw.TextStyle(fontSize: 10, color: _gris));

  Future<pw.Widget> _contenu(DefinitionChamp d, ValeurChamp? v) async {
    final champ = d.champ;
    switch (d.type) {
      case TypeChamp.texteCourt:
      case TypeChamp.texteLong:
        final t = v is ValeurTexte ? v.texte.trim() : '';
        if (t.isEmpty) return _vide();
        // Texte long justifié (les lignes finissant par un saut de ligne et la
        // dernière ligne restent alignées à gauche).
        return _texte(t, justifie: d.type == TypeChamp.texteLong);
      case TypeChamp.mesure:
        if (v is! ValeurNombre) return _vide();
        final unite = champ.unite;
        final precision = (v.precision ?? '').trim();
        if (v.valeur == null && precision.isEmpty) return _vide();
        final valeur = v.valeur == null
            ? ''
            : '${formatNombre(v.valeur!)}${unite == null ? '' : ' $unite'}';
        // Précision (ex. « au repos ») à la suite de la valeur, comme celle
        // d'un choix.
        return _texte(valeur.isEmpty
            ? precision
            : precision.isEmpty
                ? valeur
                : '$valeur — $precision');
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

  /// Échelle rendue comme à la saisie : valeur (colorée selon la plage, avec son
  /// libellé), piste aux couleurs des plages avec la poignée sur la valeur, puis
  /// minimum et maximum. Sans valeur : « — » et la piste seule.
  pw.Widget _echelle(ChampModele champ, ValeurChamp? v) {
    final valeur = v is ValeurNombre ? v.valeur : null;
    final precision = v is ValeurNombre ? (v.precision ?? '').trim() : '';
    final plage =
        valeur == null ? null : EchelleOps.plageDe(champ.echellePlages, valeur);
    final couleur = plage == null
        ? PdfColors.black
        : PdfColor.fromInt(couleurLisible(plage.couleur, 0xFFFFFFFF));
    final unite = champ.unite;
    final suffixe = unite == null ? '' : ' $unite';
    final texte = valeur == null
        ? '—'
        : '${formatNombre(valeur)}$suffixe'
            '${plage?.libelle == null ? '' : ' · ${plage!.libelle}'}';
    final repere = pw.TextStyle(fontSize: 8, color: _gris);
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(texte,
            style: pw.TextStyle(
                fontSize: 11,
                fontWeight: pw.FontWeight.bold,
                color: valeur == null ? _gris : couleur)),
        pw.SizedBox(height: 2),
        // Largeur : celle de la place disponible (case, colonne), plafonnée.
        pw.LayoutBuilder(builder: (context, c) {
          final dispo = c != null && c.maxWidth.isFinite ? c.maxWidth : 240.0;
          final largeur = dispo.clamp(60.0, 260.0);
          return pw.SizedBox(
            width: largeur,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.CustomPaint(
                  size: PdfPoint(largeur, 16),
                  painter: (g, taille) =>
                      _dessinerPiste(g, taille, champ, valeur, plage),
                ),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('${formatNombre(champ.echelleMin)}$suffixe',
                        style: repere),
                    pw.Text('${formatNombre(champ.echelleMax)}$suffixe',
                        style: repere),
                  ],
                ),
              ],
            ),
          );
        }),
        if (precision.isNotEmpty) ...[
          pw.SizedBox(height: 2),
          _texte(precision, taille: 9),
        ],
      ],
    );
  }

  /// Dessine la piste de l'échelle : plages colorées (ou gris neutre sans
  /// plage), graduations (20 intervalles au plus) et poignée sur la valeur.
  /// Repère PDF : origine en bas à gauche.
  void _dessinerPiste(PdfGraphics g, PdfPoint taille, ChampModele champ,
      double? valeur, PlageEchelle? plage) {
    const marge = 6.0; // la poignée reste entière aux extrémités
    const epaisseur = 6.0;
    final min = champ.echelleMin;
    final max = champ.echelleMax;
    final plages = champ.echellePlages;
    final x0 = marge;
    final largeur = taille.x - 2 * marge;
    final y = taille.y / 2 + 1;
    double x(double v) =>
        x0 + (max == min ? 0 : ((v - min) / (max - min)).clamp(0.0, 1.0)) *
            largeur;

    // Piste : coins arrondis, plages découpées dans le tracé.
    g
      ..saveContext()
      ..drawRRect(x0, y - epaisseur / 2, largeur, epaisseur, 3, 3)
      ..clipPath();
    if (plages.isEmpty) {
      g
        ..setFillColor(PdfColors.grey400)
        ..drawRect(x0, y - epaisseur / 2, largeur, epaisseur)
        ..fillPath();
    } else {
      for (var i = 0; i < plages.length; i++) {
        final debut = x(plages[i].debut);
        final fin = i + 1 < plages.length ? x(plages[i + 1].debut) : x0 + largeur;
        g
          ..setFillColor(PdfColor.fromInt(plages[i].couleur))
          ..drawRect(debut, y - epaisseur / 2, fin - debut, epaisseur)
          ..fillPath();
      }
    }
    g.restoreContext();

    // Graduations.
    final grille = GrilleEchelle(min: min, max: max, pas: champ.echellePas);
    final n = grille.nbIntervalles;
    if (n > 0 && n <= 20) {
      g
        ..setStrokeColor(PdfColors.grey500)
        ..setLineWidth(0.5);
      for (var k = 0; k <= n; k++) {
        final gx = x0 + k / n * largeur;
        g
          ..moveTo(gx, 1)
          ..lineTo(gx, 3.5)
          ..strokePath();
      }
    }

    // Poignée.
    if (valeur != null) {
      final cx = x(valeur);
      g
        ..setFillColor(plage == null
            ? _primaire
            : PdfColor.fromInt(plage.couleur))
        ..setStrokeColor(PdfColors.grey800)
        ..setLineWidth(1.2)
        ..drawEllipse(cx, y, 5, 5)
        ..fillAndStrokePath();
    }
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
        garder: _garder,
      ));
    }
    return pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start, children: lignes);
  }
}
