// Captures d'écran du guide d'utilisation.
// Lancer depuis kapsuivi/ : flutter test tool/captures_guide/captures_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/core/database/app_database.dart';
import 'package:kapsuivi/core/widgets/app_form_modal.dart';
import 'package:kapsuivi/features/auth/presentation/screens/lock_screen.dart';
import 'package:kapsuivi/features/auth/presentation/screens/pin_setup_screen.dart';
import 'package:kapsuivi/features/bilan/presentation/widgets/echange/assistant_import_bilan.dart';
import 'package:kapsuivi/features/sauvegarde/data/format/metadonnees_ksbak.dart';
import 'package:kapsuivi/features/sauvegarde/data/recensement.dart';
import 'package:kapsuivi/features/sauvegarde/presentation/flux_sauvegarde.dart';
import 'package:kapsuivi/features/sauvegarde/presentation/formulaires_pass.dart';

import 'donnees_fictives.dart';
import 'harnais.dart';

void main() {
  late AppDatabase db;
  late Jeu jeu;

  setUpAll(() async {
    await preparerPlateforme();
    db = nouvelleBase();
    jeu = await remplir(db);
  });
  tearDownAll(() => db.close());

  /// Chemin du traitement [cle] (patient + traitement).
  String traitement(String patient, String cle) =>
      '/patients/${jeu.patientIds[patient]}/traitements/${jeu.traitementIds[cle]}';

  Future<void> fin(WidgetTester tester, AppCapture app) async {
    await tester.pumpWidget(const SizedBox());
    await app.attendre();
  }

  testWidgets('patients : liste', (tester) async {
    final app = await monter(tester, db);
    await app.capturer('patients-liste');
    await fin(tester, app);
  });

  testWidgets('patients : fiche, onglet Infos', (tester) async {
    final app = await monter(tester, db, chemin: '/patients/${jeu.patientIds['MARTIN']}');
    await app.toucherTexte('Infos');
    await app.capturer('patient-infos');
    await fin(tester, app);
  });

  testWidgets('traitement : onglets', (tester) async {
    final app = await monter(tester, db, chemin: traitement('MARTIN', 'lombalgie'));
    await app.capturer('traitement-memo');
    await app.toucherTexte('Bilans');
    await app.capturer('traitement-bilans');
    await app.toucherTexte('Suivi');
    await app.capturer('traitement-suivi');
    await fin(tester, app);
  });

  testWidgets('documents', (tester) async {
    final app = await monter(tester, db, chemin: '/documents');
    await app.capturer('documents');
    await fin(tester, app);
  });

  testWidgets('base bilan : trois onglets', (tester) async {
    final app = await monter(tester, db, chemin: '/base-bilan');
    await app.capturer('base-bilan-modeles');
    await app.toucherTexte('Scores');
    await app.toucherTexte('Body Charts');
    await app.capturer('base-bilan-body-charts');
    await fin(tester, app);
  });

  testWidgets('paramètres', (tester) async {
    final app = await monter(tester, db, chemin: '/settings');
    await app.capturer('parametres');
    await fin(tester, app);
  });

  String patient(String nom) => '/patients/${jeu.patientIds[nom]}';
  String bilan(String patientNom, String cle, String bilanCle) =>
      '${traitement(patientNom, cle)}/bilans/${jeu.bilanUuids[bilanCle]}';

  testWidgets('traitement : création, avatar', (tester) async {
    final app = await monter(tester, db, chemin: patient('MARTIN'));
    await app.toucherTexte('Nouveau traitement');
    await app.capturer('traitement-creation');
    await tester.tap(find.byIcon(Icons.close).first);
    await app.attendre();
    await app.toucher(find.byType(CircleAvatar));
    await app.capturer('patient-avatar');
    await fin(tester, app);
  });

  testWidgets('bilan : nouveau bilan', (tester) async {
    final app = await monter(tester, db, chemin: traitement('MARTIN', 'lombalgie'));
    await app.toucherTexte('Bilans');
    await app.toucherTexte('Nouveau bilan');
    await app.capturer('bilan-nouveau');
    await fin(tester, app);
  });

  testWidgets('bilan : réalisation et export PDF', (tester) async {
    final app = await monter(tester, db, chemin: bilan('DUBOIS', 'vertiges', 'vppb'));
    await app.capturer('bilan-realisation');
    await app.toucher(find.byIcon(Icons.more_vert));
    await app.toucherTexte('Exporter en PDF');
    await app.capturer('bilan-export-pdf');
    await fin(tester, app);
  });

  testWidgets('base bilan : éditeurs', (tester) async {
    final app = await monter(tester, db,
        chemin: '/base-bilan/modeles/${jeu.modeleUuids['Bilan VPPB']}');
    await app.capturer('editeur-modele');
    await app.aller('/base-bilan/scores/${jeu.scoreUuid}');
    await app.capturer('editeur-score');
    await fin(tester, app);
  });

  testWidgets('paramètres : tags, praticien, sauvegarde', (tester) async {
    final app = await monter(tester, db, chemin: '/settings/tags');
    await app.capturer('parametres-tags');
    await app.aller('/settings/praticien');
    await app.capturer('praticien');
    await fin(tester, app);
  });

  testWidgets('paramètres : sauvegarde', (tester) async {
    final app = await monter(tester, db, chemin: '/settings');
    await app.montrer(find.text('Clé de sauvegarde'));
    await app.capturer('parametres-sauvegarde');
    await fin(tester, app);
  });
  testWidgets('partage .ksmodele', (tester) async {
    final app = await monter(tester, db, chemin: '/base-bilan');
    await app.toucher(find.byTooltip('Partage'));
    await app.toucherTexte('Exporter des éléments');
    await app.toucher(find.descendant(
        of: find.byType(Dialog), matching: find.text('Bilan VPPB')));
    await app.capturer('partage-export');
    await fin(tester, app);
  });

  testWidgets('partage .ksmodele : import avec conflits', (tester) async {
    final analyse = (await tester.runAsync(analyseAvecConflits))!;
    final app = await monter(tester, db, chemin: '/base-bilan');
    await app.ouvrir((c) => showAppFormModal<void>(
          context: c,
          title: 'Importer des éléments',
          maxWidth: 600,
          scrollable: false,
          body: (_) => RecapImportBilan(analyse: analyse),
        ));
    await app.capturer('partage-import');
    await fin(tester, app);
  });

  testWidgets('praticien : signature', (tester) async {
    final app = await monter(tester, db, chemin: '/settings/praticien');
    await app.montrer(find.text('Aucune signature'));
    await app.capturer('praticien-signature');
    await fin(tester, app);
  });

  testWidgets('sauvegarde : clé et récapitulatif', (tester) async {
    final app = await monter(tester, db, chemin: '/settings');
    await app.ouvrir((c) => showAppFormModal<bool>(
          context: c,
          title: 'Clé de sauvegarde',
          maxWidth: 480,
          body: (_) => const CleSauvegardeForm(),
        ));
    await app.capturer('sauvegarde-cle');
    await tester.tap(find.byIcon(Icons.close).first);
    await app.attendre();
    await app.ouvrir((c) => showAppFormModal<bool>(
          context: c,
          title: 'Sauvegarde à restaurer',
          maxWidth: 480,
          body: (_) => RecapSauvegardeForm(
            meta: MetadonneesKsbak(
              schemaVersion: AppDatabase.versionSchema,
              appVersion: '0.1.0',
              dateCreation: DateTime.now().subtract(const Duration(days: 2)),
              nomPraticien: 'LEROY Camille',
              nomAppareil: 'Tablette du cabinet',
              tailleDonnees: 48 * 1024 * 1024,
              compteurs: const CompteursSauvegarde(
                patients: 6,
                traitements: 7,
                bilans: 5,
                modeles: 3,
                scores: 1,
                fonds: 2,
                medias: 12,
              ),
            ),
          ),
        ));
    await app.capturer('sauvegarde-restaurer-recap');
    await fin(tester, app);
  });

  testWidgets('démarrage : code PIN et verrouillage', (tester) async {
    var app = await monterEcran(tester, db, const PinSetupScreen());
    await app.capturer('pin-creation');
    await fin(tester, app);
    app = await monterEcran(tester, db, const LockScreen());
    await app.capturer('ecran-verrouillage');
    await fin(tester, app);
  });}
