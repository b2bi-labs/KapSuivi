// Données fictives des captures du guide : patients inventés, traitements,
// bilans et suivi, plus la Base Bilan de démonstration (.ksmodele).
//
// Personne n'existe derrière ces données. Les coordonnées utilisent des
// numéros et des domaines réservés aux exemples.
import 'dart:io';

import 'package:drift/native.dart';

import 'package:drift/drift.dart' show Value, Variable;
import 'package:kapsuivi/core/database/app_database.dart';
import 'package:kapsuivi/core/security/encryption_service.dart';
import 'package:kapsuivi/core/utils/media_service.dart';
import 'package:kapsuivi/features/bilan/data/models/agencement_bilan.dart';
import 'package:kapsuivi/features/bilan/data/models/definition_champ.dart';
import 'package:kapsuivi/features/bilan/data/models/fichier_echange_bilan.dart';
import 'package:kapsuivi/features/bilan/data/models/template_definition.dart';
import 'package:kapsuivi/features/bilan/data/models/valeur_champ.dart';
import 'package:kapsuivi/features/bilan/data/repositories/bilan_repository.dart';
import 'package:kapsuivi/features/bilan/data/repositories/bilan_tag_repository.dart';
import 'package:kapsuivi/features/bilan/data/repositories/echange_bilan_repository.dart';
import 'package:kapsuivi/features/bilan/data/repositories/template_repository.dart';
import 'package:kapsuivi/features/bilan/data/repositories/valeur_bilan_repository.dart';
import 'package:kapsuivi/features/patients/data/repositories/patient_repository.dart';
import 'package:kapsuivi/features/settings/data/repositories/praticien_repository.dart';
import 'package:kapsuivi/features/traitements/data/repositories/memo_repository.dart';
import 'package:kapsuivi/features/traitements/data/repositories/suivi_repository.dart';
import 'package:kapsuivi/features/traitements/data/repositories/tag_repository.dart';
import 'package:kapsuivi/features/traitements/data/repositories/traitement_repository.dart';

/// Base Bilan de démonstration (modèles, score, fonds), copiée dans l'outil.
const String fichierBaseBilan = 'tool/captures_guide/base-bilan-demo.ksmodele';

/// Résultat du remplissage : les identifiants utiles aux scénarios de capture.
class Jeu {
  Jeu({
    required this.patientIds,
    required this.traitementIds,
    required this.bilanUuids,
    required this.modeleUuids,
    required this.scoreUuid,
  });

  /// Identifiant de patient par nom de famille en majuscules.
  final Map<String, int> patientIds;

  /// Identifiant de traitement par clé de scénario.
  final Map<String, int> traitementIds;

  /// UUID de bilan par clé de scénario.
  final Map<String, String> bilanUuids;

  /// UUID de modèle par nom.
  final Map<String, String> modeleUuids;
  final String scoreUuid;
}

/// NIR fictif valide (clé 97) : sexe, année, mois, département, commune, ordre.
String _nir(String treizeChiffres) {
  final n = BigInt.parse(treizeChiffres);
  final cle = 97 - (n % BigInt.from(97)).toInt();
  return '$treizeChiffres${cle.toString().padLeft(2, '0')}';
}

Future<Jeu> remplir(AppDatabase db) async {
  final media = MediaService(EncryptionService());
  final maintenant = DateTime.now();
  DateTime ilYa(int jours, [int heure = 10, int minute = 0]) {
    final j = maintenant.subtract(Duration(days: jours));
    return DateTime(j.year, j.month, j.day, heure, minute);
  }

  // ── Praticien ───────────────────────────────────────────────────────────
  await PraticienRepository(db).save(
    nomPrenom: 'LEROY Camille',
    profession: 'Masseur-kinésithérapeute',
    adresse: '12 rue des Lilas\n69003 Lyon',
    telephone: '04 00 00 00 00',
    messagerieSecurisee: 'camille.leroy@exemple.mssante.fr',
    courriel: 'camille.leroy@example.org',
    numeroAdeli: '690000000',
    numeroRpps: '10000000000',
  );

  // ── Base Bilan de démonstration (.ksmodele fourni) ──────────────────────
  final echange = EchangeBilanRepository(db, media);
  final fichier =
      FichierEchangeBilan.decode(File(fichierBaseBilan).readAsStringSync());
  final analyse = await echange.analyser(fichier);
  await echange.appliquerImport(
    analyse,
    selection: {
      for (final e in [...analyse.scores, ...analyse.fonds, ...analyse.modeles])
        e.uuid,
    },
    choix: const {},
  );

  // Petit modèle complémentaire, pour un bilan lombaire (mesures et suivi).
  final modeles = TemplateRepository(db);
  final lombaire = await modeles.creer('Bilan lombaire');
  await modeles.enregistrer(
    lombaire,
    nom: 'Bilan lombaire',
    definition: const TemplateDefinition(sections: [
      SectionModele(uuid: 'lomb-s1', titre: 'Interrogatoire', elements: [
        ChampModele(
            uuid: 'lomb-c1',
            type: TypeChamp.texteLong,
            libelle: 'Motif de consultation'),
        ChampModele(
          uuid: 'lomb-c2',
          type: TypeChamp.mesure,
          libelle: 'Douleur (EVA)',
          params: {'unite': '/10'},
          attributs: AttributsModele(memo: true, suivi: true),
        ),
      ]),
      SectionModele(uuid: 'lomb-s2', titre: 'Examen', elements: [
        BlocModele(uuid: 'lomb-b1', titre: 'Mobilité', elements: [
          ChampModele(
            uuid: 'lomb-c3',
            type: TypeChamp.mesure,
            libelle: 'Distance doigts-sol',
            params: {'unite': 'cm'},
            attributs: AttributsModele(memo: true, suivi: true),
          ),
          ChampModele(
              uuid: 'lomb-c4',
              type: TypeChamp.texteCourt,
              libelle: 'Remarque'),
        ]),
      ]),
    ]),
  );

  final tousModeles = await db.select(db.templates).get();
  final modeleUuids = {for (final t in tousModeles) t.nom: t.uuid};
  // Score de démonstration affiché dans l'éditeur.
  final scoreUuid = (await db.select(db.scores).get())
      .firstWhere((s) => s.nom == 'Score TRMR antérieur')
      .uuid;

  // ── Tags ────────────────────────────────────────────────────────────────
  final tags = TagRepository(db);
  final tagAcces =
      await tags.create(nom: 'Accès direct', couleur: 0xFF009688);
  final tousTags = {for (final t in await tags.getAll()) t.id: t.uuid};

  final tagsBilan = BilanTagRepository(db);
  final tbUrgent = await tagsBilan.creer(nom: 'Urgent', couleur: 0xFFE53935);
  // ── Patients ────────────────────────────────────────────────────────────
  final patients = PatientRepository(db, media);
  final ids = <String, int>{};
  Future<void> patient(String nom, String prenom, DateTime naissance,
      {String? sexe, String? email, String? nir}) async {
    ids[nom.toUpperCase()] = await patients.create(
      nom: nom,
      prenom: prenom,
      dateNaissance: naissance,
      sexe: sexe,
      email: email,
      numeroSecu: nir,
    );
  }

  await patient('Martin', 'Claire', DateTime(1985, 3, 12),
      sexe: 'F',
      email: 'claire.martin@example.org',
      nir: _nir('2850375056123'));
  await patient('Dubois', 'Antoine', DateTime(1972, 7, 24), sexe: 'M');
  await patient('Bernard', 'Léa', DateTime(1998, 11, 2), sexe: 'F');
  await patient('Petit', 'Nicolas', DateTime(1960, 1, 30), sexe: 'M');
  await patient('Robert', 'Sophie', DateTime(1979, 9, 15), sexe: 'F');
  await patient('Moreau', 'Hugo', DateTime(2005, 5, 8), sexe: 'M');

  // Fiche détaillée de la patiente de référence.
  await (db.update(db.patients)..where((p) => p.id.equals(ids['MARTIN']!)))
      .write(const PatientsCompanion(
    medecinTraitant: Value('Dr Bernadette Fournier'),
    antecedents: Value('Appendicectomie en 2004. Pas d\'allergie connue.'),
    antecedentsFamiliaux: Value('Père : hypertension artérielle.'),
    traitementsEnCours: Value('Paracétamol 1 g, si besoin.'),
    activiteProfession: Value('Infirmière, travail debout et port de charges.'),
    loisirs: Value('Yoga, randonnée.'),
    habitudesConsommation: Value('Non-fumeuse.'),
  ));

  Future<String> uuidPatient(int id) async =>
      (await (db.select(db.patients)..where((p) => p.id.equals(id))).getSingle())
          .uuid;

  // ── Traitements ─────────────────────────────────────────────────────────
  final traitements = TraitementRepository(db);
  final tIds = <String, int>{};
  Future<String> traitement(String cle, String patientNom, String titre,
      List<int> tagIds) async {
    final puuid = await uuidPatient(ids[patientNom]!);
    tIds[cle] = await traitements.create(
      patientUuid: puuid,
      titre: titre,
      tagUuids: [for (final i in tagIds) tousTags[i]!],
    );
    return (await (db.select(db.traitements)..where((t) => t.id.equals(tIds[cle]!)))
            .getSingle())
        .uuid;
  }

  final tLombalgie =
      await traitement('lombalgie', 'MARTIN', 'Lombalgie chronique', [tagAcces]);
  final tCheville =
      await traitement('cheville', 'MARTIN', 'Entorse de cheville', []);
  final tVertiges =
      await traitement('vertiges', 'DUBOIS', 'Vertiges positionnels', []);
  await traitement(
      'course', 'BERNARD', 'Reprise de la course à pied', [tagAcces]);
  await traitement(
      'epaule', 'PETIT', 'Rééducation de l\'épaule', []);
  await traitement('cervicalgies', 'ROBERT', 'Cervicalgies', []);
  final tMandibule = await traitement(
      'mandibule', 'MOREAU', 'Chirurgie mandibulaire', []);
  await traitements.cloturer(tIds['cheville']!);

  // ── Mémo du traitement « Lombalgie » ────────────────────────────────────
  await traitements.updateNotesLibres(tLombalgie,
      'Éviter les flexions répétées. Reprise du yoga possible à la 4e séance.');
  final memo = MemoRepository(db);
  await memo.basculerChampPatientMemo(tLombalgie, 'antecedents', true);
  await memo.basculerChampPatientMemo(tLombalgie, 'medecinTraitant', true);

  // ── Bilans ──────────────────────────────────────────────────────────────
  final bilans = BilanRepository(db, media: media);
  final valeurs = ValeurBilanRepository(db);
  final bilanUuids = <String, String>{};

  Future<void> reglerBilan(String uuid,
      {required String statut, required DateTime date, List<String> tags = const []}) async {
    await (db.update(db.bilans)..where((b) => b.uuid.equals(uuid))).write(
        BilansCompanion(statut: Value(statut), date: Value(date)));
    // Dates de création et de saisie alignées sur la date du bilan : le fil de suivi
    // les place alors au bon jour.
    await (db.update(db.bilans)..where((b) => b.uuid.equals(uuid))).write(
        BilansCompanion(dateCreation: Value(date), dateMiseAJour: Value(date)));
    await db.customUpdate(
      'UPDATE bilan_valeurs SET date_creation = ?, date_mise_a_jour = ? WHERE bilan_uuid = ?',
      variables: [Variable<DateTime>(date), Variable<DateTime>(date), Variable<String>(uuid)],
      updates: {db.bilanValeurs},
    );
    for (final t in tags) {
      await tagsBilan.definirLien(uuid, t, applique: true);
    }
  }

  /// Écrit des valeurs d'un bilan d'après le libellé du champ.
  Future<void> remplirBilan(String uuid, Map<String, ValeurChamp> parLibelle) async {
    final charge = await bilans.charger(uuid);
    if (charge == null) return;
    for (final noeud in charge.agencement.parcourir()) {
      final element = noeud.element;
      if (element is! ChampBilan) continue;
      final DefinitionChamp? def = charge.definitions[element.ligneeUuid];
      if (def == null) continue;
      final valeur = parLibelle[def.libelle];
      if (valeur != null) {
        await valeurs.ecrire(uuid, element.ligneeUuid, valeur);
      }
    }
  }

  // Lombalgie : bilan initial puis bilan de suivi.
  final bLombInitial = await bilans.creerDepuisModele(
      traitementUuid: tLombalgie, templateUuid: lombaire);
  await remplirBilan(bLombInitial, {
    'Motif de consultation': const ValeurTexte(
        'Douleur lombaire basse depuis trois mois, majorée en fin de journée.'),
    'Douleur (EVA)': const ValeurNombre(6),
    'Distance doigts-sol': const ValeurNombre(28),
    'Remarque': const ValeurTexte('Raideur matinale.'),
  });
  await reglerBilan(bLombInitial,
      statut: 'a_jour', date: ilYa(21));
  final bLombSuivi = await bilans.copierBilan(
      sourceBilanUuid: bLombInitial);
  await remplirBilan(bLombSuivi, {
    'Douleur (EVA)': const ValeurNombre(4),
    'Distance doigts-sol': const ValeurNombre(19),
  });
  await reglerBilan(bLombSuivi,
      statut: 'a_finaliser', date: ilYa(3));
  bilanUuids['lombalgie_initial'] = bLombInitial;
  bilanUuids['lombalgie_suivi'] = bLombSuivi;

  // Vertiges : bilan VPPB.
  final vppb = modeleUuids['Bilan VPPB']!;
  final bVppb = await bilans.creerDepuisModele(
      traitementUuid: tVertiges, templateUuid: vppb);
  await remplirBilan(bVppb, {
    'Motif de consultation': const ValeurTexte(
        'Vertiges brefs au lever et en se retournant dans le lit, depuis quatre jours.'),
    'Antécédents de VPPB': const ValeurChoix(option: 0),
    'Nystagmus spontané': const ValeurChoix(option: 0),
    'Diagnostic': const ValeurChoix(option: 0),
    'Conduite à tenir': const ValeurTexte(
        'Manœuvre libératoire à la prochaine séance, contrôle à une semaine.'),
  });
  await reglerBilan(bVppb,
      statut: 'a_completer', date: ilYa(2), tags: [tbUrgent]);
  bilanUuids['vppb'] = bVppb;

  // Chirurgie mandibulaire : bilan maxillo-facial.
  final maxillo = modeleUuids['Bilan chirurgie maxillo faciale']!;
  final bMax = await bilans.creerDepuisModele(
      traitementUuid: tMandibule, templateUuid: maxillo);
  await remplirBilan(bMax, {
    'Historique': const ValeurTexte(
        'Ostéotomie mandibulaire il y a trois semaines. Gêne à l\'ouverture buccale.'),
    'Diagnostic': const ValeurTexte('Limitation d\'ouverture post-opératoire.'),
  });
  await reglerBilan(bMax,
      statut: 'a_envoyer', date: ilYa(5), tags: [tbUrgent]);
  bilanUuids['maxillo'] = bMax;

  // Entorse de cheville (clôturé) : bilan d'un autre modèle pour la variété.
  final bCheville = await bilans.creerDepuisModele(
      traitementUuid: tCheville, templateUuid: lombaire);
  await reglerBilan(bCheville,
      statut: 'a_jour', date: ilYa(60));
  bilanUuids['cheville'] = bCheville;

  // ── Fil de suivi du traitement « Lombalgie » ────────────────────────────
  final suivi = SuiviRepository(db, media);
  Future<void> note(String texte, DateTime date) async {
    final uuid = await suivi.envoyerNote(tLombalgie, texte: texte);
    await (db.update(db.suiviNotes)..where((n) => n.uuid.equals(uuid)))
        .write(SuiviNotesCompanion(dateNote: Value(date)));
  }

  await note('Première séance : mobilisations lombaires et exercices de respiration.',
      ilYa(21, 9, 30));
  await note('Douleur moins vive le matin. Étirements des ischio-jambiers expliqués.',
      ilYa(10, 14, 15));
  await note('Bonne tolérance du renforcement des abdominaux. À poursuivre.',
      ilYa(3, 11, 0));
  await note('Reprise du yoga autorisée. Contrôle dans deux semaines.',
      maintenant.subtract(const Duration(minutes: 40)));

  return Jeu(
    patientIds: ids,
    traitementIds: tIds,
    bilanUuids: bilanUuids,
    modeleUuids: modeleUuids,
    scoreUuid: scoreUuid,
  );
}

/// Analyse d'import avec les trois statuts : le même fichier est comparé à une
/// base où un modèle a été modifié (conflit), un fond manque (nouveau) et le
/// score est inchangé (identique).
Future<AnalyseImport> analyseAvecConflits() async {
  // La base reste ouverte : l'analyse y fait encore référence (base en mémoire,
  // libérée à la fin du processus).
  final base = AppDatabase(NativeDatabase.memory());
  {
    final media = MediaService(EncryptionService());
    final echange = EchangeBilanRepository(base, media);
    final fichier =
        FichierEchangeBilan.decode(File(fichierBaseBilan).readAsStringSync());
    final tout = await echange.analyser(fichier);
    await echange.appliquerImport(
      tout,
      selection: {
        for (final e in [...tout.scores, ...tout.fonds, ...tout.modeles]) e.uuid,
      },
      choix: const {},
    );
    // Conflit : le modèle local a été renommé depuis l'export.
    await (base.update(base.templates)
          ..where((t) => t.nom.equals('Bilan VPPB')))
        .write(const TemplatesCompanion(nom: Value('Bilan VPPB (cabinet)')));
    // Nouveau : le fond « fond quadrillé » n'existe pas encore localement.
    await (base.delete(base.fondsBodyChart)
          ..where((f) => f.nom.equals('fond quadrillé')))
        .go();
    return echange.analyser(fichier);
  }
}