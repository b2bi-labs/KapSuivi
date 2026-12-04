// Aide commune aux tests d'export et de restauration : un « appareil » factice
// (dossier Application Support, base SQLCipher chiffrée, médias, fonds).
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:kapsuivi/core/database/app_database.dart';
import 'package:kapsuivi/core/security/encryption_service.dart';
import 'package:kapsuivi/core/security/format_enc.dart';
import 'package:kapsuivi/features/sauvegarde/data/export_service.dart';
import 'package:kapsuivi/features/sauvegarde/data/pass_repository.dart';
import 'helpers_pin.dart';

final instantT = DateTime(2025, 3, 4);

String pragmaCle(Uint8List cle) =>
    "PRAGMA key = \"x'${cle.map((b) => b.toRadixString(16).padLeft(2, '0')).join()}'\";";

Uint8List octetsDe(int n, int graine) =>
    Uint8List.fromList(List<int>.generate(n, (i) => (i * 31 + graine) & 0xFF));

class Appareil {
  Appareil._(this.dossier, this.cle, this.enc, this.db);

  final Directory dossier;
  final Uint8List cle;
  final EncryptionService enc;
  AppDatabase db;

  /// Données de référence écrites par [seed].
  static final avatar = octetsDe(300, 1);
  static final photo1 = octetsDe(5000, 2);
  static final photo2 = octetsDe(70, 3);
  static final fondImage = octetsDe(40, 4);

  static Appareil creer(int graineCle) {
    final dossier = Directory.systemTemp.createTempSync('kapsuivi_app_$graineCle');
    final cle = octetsDe(32, graineCle);
    final db = AppDatabase(NativeDatabase(
      File('${dossier.path}/${'kapsuivi_db'}.sqlite'),
      setup: (raw) => raw.execute(pragmaCle(cle)),
    ));
    return Appareil._(dossier, cle, serviceAvecCle(cle), db);
  }

  File fichierMedia(String rel) => File('${dossier.path}/media/$rel');

  Future<void> ecrireMedia(String rel, Uint8List clair) async {
    final f = fichierMedia(rel);
    await f.parent.create(recursive: true);
    await f.writeAsBytes(FormatEnc.chiffrer(enc, clair, cle));
  }

  Future<Uint8List> lireMedia(String rel) async =>
      FormatEnc.dechiffrer(enc, await fichierMedia(rel).readAsBytes(), [cle]).clair;

  /// 1 patient (avec avatar), 1 traitement, 1 bilan avec 2 photos, 1 fond
  /// importé, 1 modèle ; fichiers correspondants sur disque.
  Future<void> seed({String uuidPatient = 'p1'}) async {
    await db.into(db.patients).insert(PatientsCompanion.insert(
          uuid: uuidPatient,
          nom: 'DUPONT',
          prenom: 'Jean',
          dateNaissance: instantT,
          avatarPath: Value('avatars/$uuidPatient.enc'),
          dateCreation: instantT,
          dateMiseAJour: instantT,
        ));
    await db.into(db.traitements).insert(TraitementsCompanion.insert(
          uuid: 't-$uuidPatient',
          patientUuid: uuidPatient,
          titre: 'Lombalgie',
          dateDebut: instantT,
          dateCreation: instantT,
          dateMiseAJour: instantT,
        ));
    await db.into(db.bilans).insert(BilansCompanion.insert(
          uuid: 'b-$uuidPatient',
          traitementUuid: 't-$uuidPatient',
          titre: 'Bilan initial',
          date: instantT,
          agencementSnapshot: '{}',
          dateCreation: instantT,
          dateMiseAJour: instantT,
        ));
    await db.into(db.bilanValeurs).insert(BilanValeursCompanion.insert(
          uuid: 'v-$uuidPatient',
          bilanUuid: 'b-$uuidPatient',
          ligneeUuid: 'l1',
          typeValeur: 'medias',
          valeurData: const Value('{"medias":[{"id":"m1","ext":"jpg"},{"id":"m2","ext":"jpg"}]}'),
          dateCreation: instantT,
          dateMiseAJour: instantT,
        ));
    await db.into(db.fondsBodyChart).insert(FondsBodyChartCompanion.insert(
          uuid: 'f1',
          nom: 'Dos',
          origine: 'importe',
          imagePath: 'body_charts/f1.png',
          dateCreation: instantT,
          dateMiseAJour: instantT,
        ));
    await db.into(db.templates).insert(TemplatesCompanion.insert(
          uuid: 'tpl1',
          nom: 'Modèle',
          structure: '{"version":1,"sections":[]}',
          dateCreation: instantT,
          dateMiseAJour: instantT,
        ));
    await ecrireMedia('avatars/$uuidPatient.enc', avatar);
    await ecrireMedia('bilans/m1.enc', photo1);
    await ecrireMedia('bilans/m2.enc', photo2);
    final fond = File('${dossier.path}/body_charts/f1.png');
    await fond.parent.create(recursive: true);
    await fond.writeAsBytes(fondImage);
  }

  /// Pass créé et confirmé (nécessaire à l'export).
  Future<PassRepository> passVerifie() async {
    FlutterSecureStorage.setMockInitialValues({});
    final passes = PassRepository(db);
    await passes.marquerVerifie();
    return passes;
  }

  ExportService export(
    PassRepository passes, {
    Directory? temp,
    int? seuilMemoire,
  }) =>
      ExportService(
        racineSupport: dossier,
        dossierTemporaire: temp ?? Directory('${dossier.path}/exports'),
        passes: passes,
        chiffreur: enc,
        cleBase: () async => cle,
        clesMedias: () async => [cle],
        seuilMemoire: seuilMemoire ?? ExportService.seuilMemoireDefaut,
      );

  /// Ouvre la base en production avec la clé de cet appareil.
  AppDatabase rouvrir() => AppDatabase(NativeDatabase(
        File('${dossier.path}/kapsuivi_db.sqlite'),
        setup: (raw) => raw.execute(pragmaCle(cle)),
      ));

  Future<void> fermer() => db.close();

  void supprimer() {
    if (dossier.existsSync()) dossier.deleteSync(recursive: true);
  }
}

/// Sauvegarde en mémoire.
Future<({Uint8List octets, ResultatExport resultat})> exporterEnMemoire(
  ExportService service, {
  String praticien = 'DUPONT Jean',
}) async {
  final b = BytesBuilder();
  final r = await service.exporter(
    nomPraticien: praticien,
    nomAppareil: 'Appareil de test',
    relire: () => ouvrirOctets(b.toBytes())(),
    ecrire: (flux) async {
      await for (final m in flux) {
        b.add(m);
      }
    },
  );
  return (octets: b.takeBytes(), resultat: r);
}

Stream<List<int>> Function() ouvrirOctets(Uint8List f, {int morceau = 4096}) =>
    () async* {
      for (var i = 0; i < f.length; i += morceau) {
        yield Uint8List.sublistView(f, i, i + morceau > f.length ? f.length : i + morceau);
      }
    };
