import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/core/database/app_database.dart';
import 'package:kapsuivi/core/security/encryption_service.dart';
import 'package:kapsuivi/core/utils/media_service.dart';
import 'package:kapsuivi/features/bilan/data/models/fichier_echange_bilan.dart';
import 'package:kapsuivi/features/bilan/data/models/score_definition.dart';
import 'package:kapsuivi/features/bilan/data/models/template_definition.dart';
import 'package:kapsuivi/features/bilan/data/repositories/echange_bilan_repository.dart';
import 'package:kapsuivi/features/bilan/presentation/widgets/echange/assistant_import_bilan.dart';

/// Récapitulatif d'import : une **dépendance verrouillée en conflit** affiche
/// son menu de résolution (régression : décocher / recocher le modèle ne doit
/// pas masquer ce menu).
void main() {
  testWidgets(
      'dépendance verrouillée en conflit : menu de résolution visible, '
      'stable au décochage / recochage du modèle', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = EchangeBilanRepository(
      db,
      MediaService(EncryptionService()),
      lecteurImage: (f) async => Uint8List.fromList([0]),
    );

    // Score local « Ancien » → le score du fichier (même uuid, nom différent)
    // est en **conflit**. Un modèle NOUVEAU le référence : score verrouillé.
    final now = DateTime.now();
    await db.into(db.scores).insert(ScoresCompanion.insert(
          uuid: 'sc1',
          nom: 'Ancien',
          definition: ScoreDefinition.empty.encode(),
          dateCreation: now,
          dateMiseAJour: now,
        ));

    final structure = jsonEncode({
      'version': 1,
      'sections': [
        {
          'uuid': 's1',
          'titre': 'S',
          'elements': [
            {
              'kind': 'champ',
              'uuid': 'c1',
              'type': 'score',
              'libelle': 'Score',
              'params': {'scoreUuid': 'sc1'},
            }
          ],
        }
      ],
    });

    final fichier = FichierEchangeBilan(
      modeles: [
        ModeleEchange(
            uuid: 'm1',
            nom: 'Épaule',
            structure: TemplateDefinition.decode(structure)),
      ],
      scores: [
        ScoreEchange(
            uuid: 'sc1', nom: 'Constant', definition: ScoreDefinition.empty),
      ],
    );

    final analyse = await repo.analyser(fichier);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          home: Scaffold(body: RecapImportBilan(analyse: analyse)),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Le modèle et le score sont listés ; le score est « En conflit ».
    expect(find.text('Épaule'), findsOneWidget);
    expect(find.text('Constant'), findsOneWidget);
    expect(find.text('En conflit'), findsOneWidget);

    // Dépendance verrouillée ET cochée → menu de résolution visible.
    expect(find.text('requis par un modèle'), findsOneWidget);
    expect(find.text('Écraser'), findsOneWidget);
    expect(find.text('Copier'), findsOneWidget);

    // Décoche le modèle (sa case = la seule décochable au départ).
    await tester.tap(find.byType(Checkbox).first);
    await tester.pumpAndSettle();
    // Recoche le modèle.
    await tester.tap(find.byType(Checkbox).first);
    await tester.pumpAndSettle();

    // Le menu de résolution du conflit est toujours là (régression corrigée).
    expect(find.text('requis par un modèle'), findsOneWidget);
    expect(find.text('Écraser'), findsOneWidget);
    expect(find.text('Copier'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  });

  testWidgets(
      'dépendance identique : non verrouillée et non cochée (R1.21)',
      (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = EchangeBilanRepository(
      db,
      MediaService(EncryptionService()),
      lecteurImage: (f) async => Uint8List.fromList([0]),
    );

    // Score local identique à celui du fichier (même uuid + même contenu).
    final now = DateTime.now();
    await db.into(db.scores).insert(ScoresCompanion.insert(
          uuid: 'sc1',
          nom: 'Constant',
          definition: ScoreDefinition.empty.encode(),
          dateCreation: now,
          dateMiseAJour: now,
        ));

    final structure = jsonEncode({
      'version': 1,
      'sections': [
        {
          'uuid': 's1',
          'titre': 'S',
          'elements': [
            {
              'kind': 'champ',
              'uuid': 'c1',
              'type': 'score',
              'libelle': 'Score',
              'params': {'scoreUuid': 'sc1'},
            }
          ],
        }
      ],
    });

    final fichier = FichierEchangeBilan(
      modeles: [
        ModeleEchange(
            uuid: 'm1',
            nom: 'Épaule',
            structure: TemplateDefinition.decode(structure)),
      ],
      scores: [
        ScoreEchange(
            uuid: 'sc1', nom: 'Constant', definition: ScoreDefinition.empty),
      ],
    );

    final analyse = await repo.analyser(fichier);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          home: Scaffold(body: RecapImportBilan(analyse: analyse)),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Le score est « Identique » : ni verrouillé ni coché.
    expect(find.text('Identique'), findsOneWidget);
    expect(find.text('requis par un modèle'), findsNothing);

    final scoreTile = tester.widget<CheckboxListTile>(
      find.widgetWithText(CheckboxListTile, 'Constant'),
    );
    expect(scoreTile.value, isFalse);
    // Identique : case désactivée (réutilisé silencieusement).
    expect(scoreTile.onChanged, isNull);

    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  });

  testWidgets(
      'groupe réductible + « Tout désélectionner » respecte identiques et '
      'verrouillés', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = EchangeBilanRepository(
      db,
      MediaService(EncryptionService()),
      lecteurImage: (f) async => Uint8List.fromList([0]),
    );

    // Un score identique (sc1) et un score nouveau (sc2), non référencés par
    // un modèle : seul sc2 est librement (dé)cochable.
    final now = DateTime.now();
    await db.into(db.scores).insert(ScoresCompanion.insert(
          uuid: 'sc1',
          nom: 'Constant',
          definition: ScoreDefinition.empty.encode(),
          dateCreation: now,
          dateMiseAJour: now,
        ));

    final fichier = FichierEchangeBilan(
      scores: [
        ScoreEchange(
            uuid: 'sc1', nom: 'Constant', definition: ScoreDefinition.empty),
        ScoreEchange(
            uuid: 'sc2', nom: 'EVA', definition: ScoreDefinition.empty),
      ],
    );

    final analyse = await repo.analyser(fichier);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          home: Scaffold(body: RecapImportBilan(analyse: analyse)),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Au départ : sc2 (nouveau) coché, sc1 (identique) non coché.
    CheckboxListTile tile(String nom) => tester.widget<CheckboxListTile>(
        find.widgetWithText(CheckboxListTile, nom));
    expect(tile('EVA').value, isTrue);
    expect(tile('Constant').value, isFalse);

    // « Tout désélectionner » : sc2 se décoche, sc1 reste décoché (identique).
    await tester.tap(find.text('Tout désélectionner'));
    await tester.pumpAndSettle();
    expect(tile('EVA').value, isFalse);
    expect(tile('Constant').value, isFalse);

    // « Tout sélectionner » : sc2 se coche, sc1 reste non coché (jamais forcé).
    await tester.tap(find.text('Tout sélectionner'));
    await tester.pumpAndSettle();
    expect(tile('EVA').value, isTrue);
    expect(tile('Constant').value, isFalse);

    // Repli du groupe Scores : les lignes disparaissent.
    await tester.tap(find.text('Scores'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(CheckboxListTile, 'EVA'), findsNothing);
    expect(find.widgetWithText(CheckboxListTile, 'Constant'), findsNothing);

    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  });
}
