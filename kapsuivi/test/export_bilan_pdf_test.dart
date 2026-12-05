// Export PDF d'un bilan (tâche #9, R10) : contenu, exclusions et images.
import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/core/database/app_database.dart';
import 'package:kapsuivi/features/bilan/data/export/export_bilan_pdf.dart';
import 'package:kapsuivi/features/bilan/data/models/agencement_bilan.dart';
import 'package:kapsuivi/features/bilan/data/models/annotation_body_chart.dart';
import 'package:kapsuivi/features/bilan/data/models/template_definition.dart';
import 'package:kapsuivi/features/bilan/data/models/valeur_champ.dart';
import 'package:kapsuivi/features/bilan/data/repositories/bilan_repository.dart';
import 'package:kapsuivi/features/bilan/data/repositories/template_repository.dart';

/// PNG 1×1 valide.
final Uint8List _png = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==');

void main() {
  late AppDatabase db;
  late BilanRepository repo;
  late String bilan;
  late Map<String, String> lignees; // libellé → ligneeUuid

  final praticien = Praticien(
    id: 1,
    uuid: 'pr',
    nomPrenom: 'MARTIN Paul',
    profession: 'Masseur-kinesitherapeute',
    dateCreation: DateTime(2026),
    dateMiseAJour: DateTime(2026),
  );

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    repo = BilanRepository(db);
    await db.customStatement(
        "INSERT INTO patients (uuid, nom, prenom, date_naissance, date_creation, date_mise_a_jour) "
        "VALUES ('p1', 'DUPONT', 'Jean', 0, 0, 0)");
    await db.into(db.traitements).insert(TraitementsCompanion.insert(
          uuid: 't1',
          patientUuid: 'p1',
          titre: 'Lombalgie',
          dateDebut: DateTime(2026, 1, 1),
          dateCreation: DateTime(2026, 1, 1),
          dateMiseAJour: DateTime(2026, 1, 1),
        ));
    await db.into(db.fondsBodyChart).insert(FondsBodyChartCompanion.insert(
          uuid: 'f1',
          nom: 'Dos',
          origine: 'importe',
          imagePath: 'absent.png',
          dateCreation: DateTime(2026),
          dateMiseAJour: DateTime(2026),
        ));
    ChampModele c(String uuid, TypeChamp t, String lib,
            [Map<String, Object?> params = const {}]) =>
        ChampModele(uuid: uuid, type: t, libelle: lib, params: params);
    final modeles = TemplateRepository(db);
    final tpl = await modeles.creer('Export');
    await modeles.enregistrer(
      tpl,
      nom: 'Export',
      definition: TemplateDefinition(sections: [
        SectionModele(uuid: 's1', titre: 'Examen', elements: [
          c('c1', TypeChamp.texteCourt, 'LibAlpha'),
          c('c2', TypeChamp.texteCourt, 'LibBeta'),
          c('c3', TypeChamp.texteCourt, 'LibGamma'),
          c('c4', TypeChamp.video, 'LibDelta'),
          c('c5', TypeChamp.mesure, 'LibMesure', {'unite': 'cm'}),
          BlocModele(uuid: 'b1', titre: 'TitreBloc', elements: [
            c('c6', TypeChamp.texteCourt, 'LibDansBloc'),
          ]),
          BlocModele(uuid: 'b2', titre: 'BlocCache', elements: [
            c('c7', TypeChamp.texteCourt, 'LibCache7'),
          ]),
          c('c8', TypeChamp.photo, 'LibPhoto'),
          c('c9', TypeChamp.bodyChart, 'LibSchema', {'fondUuid': 'f1'}),
        ]),
        const SectionModele(uuid: 's2', titre: 'SectionVide'),
      ]),
    );
    bilan =
        await repo.creerDepuisModele(traitementUuid: 't1', templateUuid: tpl);
    final charge = (await repo.charger(bilan))!;
    lignees = {
      for (final d in charge.definitions.values) d.libelle: d.ligneeUuid,
    };

    // Exclusions : Beta désactivé, Gamma et le bloc BlocCache invisibles PDF.
    var ag = charge.agencement;
    ChampBilan champ(String lib) => ag
        .parcourir()
        .map((n) => n.element)
        .whereType<ChampBilan>()
        .firstWhere((e) => e.ligneeUuid == lignees[lib]);
    ag = ag.avecAttribut(champ('LibBeta').uuid, Attribut.desactive, true);
    ag = ag.avecAttribut(champ('LibGamma').uuid, Attribut.invisiblePdf, true);
    final blocCache = ag.sections.first.elements
        .whereType<BlocBilan>()
        .firstWhere((b) => b.titre == 'BlocCache');
    ag = ag.avecAttribut(blocCache.uuid, Attribut.invisiblePdf, true);

    await repo.appliquer(
      bilan,
      LotBilan(agencement: ag, valeurs: {
        lignees['LibAlpha']!: const ValeurTexte('ValAlpha'),
        lignees['LibBeta']!: const ValeurTexte('ValBeta'),
        lignees['LibGamma']!: const ValeurTexte('ValGamma'),
        lignees['LibMesure']!: const ValeurNombre(12.5),
        lignees['LibDansBloc']!: const ValeurTexte('ValBloc'),
        lignees['LibCache7']!: const ValeurTexte('ValCache'),
        lignees['LibPhoto']!:
            const ValeurMedias([MediaRef('m1', 'png'), MediaRef('m2', 'png')]),
        lignees['LibSchema']!: ValeurBodyChart(
          annotation: const AnnotationBodyChart([
            TamponAnnotation(
                couleur: 0xFFF44336,
                taille: 1,
                forme: FormeTampon.croix,
                x: 0.5,
                y: 0.5),
          ]).toJson(),
        ),
      }),
    );
  });

  tearDown(() => db.close());

  Future<String> generer({String texteLibre = '', Praticien? p}) async {
    final charge = (await repo.charger(bilan))!;
    final traitement = await db.select(db.traitements).getSingle();
    final patient = await db.select(db.patients).getSingle();
    final octets = await genererBilanPdf(
      ContexteExportPdf(
        patient: patient,
        traitement: traitement,
        charge: charge,
        praticien: p ?? praticien,
        signature: _png,
        texteLibre: texteLibre,
        lireMedia: (id) async => id == 'm1' ? _png : null, // m2 introuvable
        aplatirBodyChart: (fond, annotation) async => _png,
      ),
      compresser: false,
    );
    expect(String.fromCharCodes(octets.take(5)), '%PDF-');
    return latin1.decode(octets);
  }

  test('contenu visible présent, éléments exclus absents', () async {
    final pdf = await generer(texteLibre: 'MessageLibre');
    for (final visible in [
      'MARTIN', 'Paul', // en-tête praticien
      'MessageLibre',
      'DUPONT', 'Jean', // patient
      'Export', 'Initial', // titre du bilan
      'Examen',
      'LibAlpha', 'ValAlpha',
      'LibMesure', '12.5', 'cm',
      'TitreBloc', 'LibDansBloc', 'ValBloc',
    ]) {
      expect(pdf, contains(visible), reason: visible);
    }
    for (final exclu in [
      'LibBeta', 'ValBeta', // désactivé
      'LibGamma', 'ValGamma', // invisible PDF
      'LibDelta', // vidéo
      'BlocCache', 'LibCache7', 'ValCache', // bloc invisible et son contenu
      'SectionVide', // section sans contenu exportable
      'Lombalgie', 'Traitement', // le nom du traitement n'est pas repris
    ]) {
      expect(pdf, isNot(contains(exclu)), reason: exclu);
    }
  });

  test('images : signature, photo disponible et schéma aplati', () async {
    final pdf = await generer(texteLibre: 'MessageLibre');
    // Signature + photo m1 + schéma ; m2 (introuvable) devient un texte.
    // (Les mots sont écrits un par un dans le flux : on cherche des mots.)
    expect(RegExp(r'/I\d+ Do').allMatches(pdf).length, 3);
    expect(pdf, contains('indisponible'));
  });

  test('sans texte libre : pas de signature', () async {
    final pdf = await generer();
    // Photo m1 + schéma seulement.
    expect(RegExp(r'/I\d+ Do').allMatches(pdf).length, 2);
  });

  test('en-tête incomplet signalé (R10.7)', () {
    expect(problemesEntetePraticien(praticien), isEmpty);
    expect(problemesEntetePraticien(null), ['le nom et prénom', 'la profession']);
    final partiel = Praticien(
      id: 1,
      uuid: 'pr',
      nomPrenom: '  ',
      profession: 'Kine',
      dateCreation: DateTime(2026),
      dateMiseAJour: DateTime(2026),
    );
    expect(problemesEntetePraticien(partiel), ['le nom et prénom']);
  });

  test('sans praticien ni signature : le PDF est tout de même produit',
      () async {
    final charge = (await repo.charger(bilan))!;
    final octets = await genererBilanPdf(
      ContexteExportPdf(
        patient: await db.select(db.patients).getSingle(),
        traitement: await db.select(db.traitements).getSingle(),
        charge: charge,
        lireMedia: (_) async => null,
        aplatirBodyChart: (_, _) async => null,
      ),
    );
    expect(octets.length, greaterThan(500));
  });
}
