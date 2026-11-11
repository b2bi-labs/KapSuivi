// Contrôleur de l'écran d'un bilan (design §10.6) : valeurs observables par
// champ, enregistrement automatique différé, flush, échec et reprise, attributs
// (agencement vs lignée), date plafonnée. Base native en mémoire.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/core/database/app_database.dart';
import 'package:kapsuivi/features/bilan/data/models/agencement_bilan.dart';
import 'package:kapsuivi/features/bilan/data/models/statut_bilan.dart';
import 'package:kapsuivi/features/bilan/data/models/template_definition.dart';
import 'package:kapsuivi/features/bilan/data/models/valeur_champ.dart';
import 'package:kapsuivi/features/bilan/data/repositories/bilan_repository.dart';
import 'package:kapsuivi/features/bilan/data/repositories/template_repository.dart';
import 'package:kapsuivi/features/bilan/presentation/widgets/saisie/controleur_bilan.dart';

/// Dépôt dont l'écriture peut être mise en échec ou comptée.
class DepotEspion extends BilanRepository {
  DepotEspion(super.db);

  bool echec = false;
  final lots = <LotBilan>[];

  @override
  Future<void> appliquer(String bilanUuid, LotBilan lot) async {
    if (echec) throw StateError('écriture impossible');
    lots.add(lot);
    return super.appliquer(bilanUuid, lot);
  }
}

void main() {
  late AppDatabase db;
  late DepotEspion repo;
  late String bilanUuid;
  late ChargementBilan charge;
  late ControleurBilan c;

  const frappe = Duration(milliseconds: 40);
  const discret = Duration(milliseconds: 15);
  const attente = Duration(milliseconds: 150);

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    repo = DepotEspion(db);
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
    final modeles = TemplateRepository(db);
    final tpl = await modeles.creer('Modèle');
    await modeles.enregistrer(
      tpl,
      nom: 'Modèle',
      definition: TemplateDefinition(sections: [
        SectionModele(uuid: 's1', titre: 'A', elements: [
          const ChampModele(
              uuid: 'c1', type: TypeChamp.mesure, libelle: 'EVA'),
          const ChampModele(
              uuid: 'c2', type: TypeChamp.texteLong, libelle: 'Notes'),
          TableauModele(uuid: 'tab', titre: 'Tab', cases: [
            [
              const ChampModele(uuid: 'c3', type: TypeChamp.mesure),
              const ChampModele(uuid: 'c4', type: TypeChamp.mesure),
            ],
          ]),
        ]),
        const SectionModele(uuid: 's2', titre: 'B'),
      ]),
    );
    bilanUuid = await repo.creerDepuisModele(
        traitementUuid: 't1', templateUuid: tpl);
    charge = (await repo.charger(bilanUuid))!;
    c = ControleurBilan(
      repository: repo,
      charge: charge,
      delaiFrappe: frappe,
      delaiDiscret: discret,
      horloge: () => DateTime(2026, 11, 11, 15),
    );
  });

  tearDown(() async {
    c.dispose();
    await Future<void>.delayed(const Duration(milliseconds: 50));
    await db.close();
  });

  String lignee(String libelle) =>
      charge.definitions.values.firstWhere((d) => d.libelle == libelle).ligneeUuid;

  Future<ChargementBilan> relire() async => (await repo.charger(bilanUuid))!;

  test('état initial : section active, titre, valeurs et état à jour', () {
    expect(c.sectionActive, charge.agencement.sections.first.uuid);
    expect(c.titre, charge.bilan.titre);
    expect(c.statut, StatutBilan.aCompleter);
    expect(c.etat, EtatEnregistrement.aJour);
    expect(c.valeur(lignee('EVA')).value, isNull);
  });

  test('ecrire : le notificateur change tout de suite, la base plus tard',
      () async {
    final eva = lignee('EVA');
    c.ecrire(eva, const ValeurNombre(7), urgence: UrgenceEcriture.frappe);
    expect(c.valeur(eva).value, const ValeurNombre(7));
    expect(c.etat, EtatEnregistrement.enCours);
    expect((await relire()).valeurs, isEmpty, reason: 'pas encore écrit');

    await Future<void>.delayed(attente);
    expect((await relire()).valeurs[eva], const ValeurNombre(7));
    expect(c.etat, EtatEnregistrement.aJour);
  });

  test('une rafale de frappes ne produit qu\'une écriture (dernier gagnant)',
      () async {
    final notes = lignee('Notes');
    for (final t in ['a', 'ab', 'abc']) {
      c.ecrire(notes, ValeurTexte(t), urgence: UrgenceEcriture.frappe);
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    await Future<void>.delayed(attente);
    expect(repo.lots, hasLength(1));
    expect((await relire()).valeurs[notes], const ValeurTexte('abc'));
  });

  test('plusieurs champs dans un même lot (une transaction)', () async {
    c.ecrire(lignee('EVA'), const ValeurNombre(3));
    c.ecrire(lignee('Notes'), const ValeurTexte('x'));
    await c.flush();
    expect(repo.lots, hasLength(1));
    expect(repo.lots.single.valeurs, hasLength(2));
  });

  test('flush écrit tout de suite et résout une fois terminé', () async {
    c.ecrire(lignee('EVA'), const ValeurNombre(5),
        urgence: UrgenceEcriture.frappe);
    await c.flush();
    expect((await relire()).valeurs[lignee('EVA')], const ValeurNombre(5));
    expect(c.etat, EtatEnregistrement.aJour);
    // Rien en attente : un second flush n'écrit pas.
    await c.flush();
    expect(repo.lots, hasLength(1));
  });

  test('effacer : une valeur vide supprime la ligne', () async {
    final eva = lignee('EVA');
    c.ecrire(eva, const ValeurNombre(5));
    await c.flush();
    c.ecrire(eva, const ValeurNombre(null));
    expect(c.valeur(eva).value, isNull);
    await c.flush();
    expect((await relire()).valeurs, isEmpty);
  });

  test('titre : écrit, un titre vide est refusé', () async {
    c.definirTitre('Bilan initial', urgence: UrgenceEcriture.discret);
    c.definirTitre('   ');
    expect(c.titre, 'Bilan initial');
    await c.flush();
    expect((await relire()).bilan.titre, 'Bilan initial');
  });

  test('date : antidatage possible, jamais après le jour courant', () async {
    c.definirDate(DateTime(2026, 10, 1, 18));
    expect(c.date, DateTime(2026, 10, 1));
    c.definirDate(DateTime(2027, 1, 1));
    expect(c.date, DateTime(2026, 11, 11), reason: 'plafonnée au jour courant');
    await c.flush();
    expect((await relire()).bilan.date, DateTime(2026, 11, 11));
  });

  test('statut : écrit sans transition automatique', () async {
    c.definirStatut(StatutBilan.aEnvoyer);
    await c.flush();
    expect(StatutBilan.fromCode((await relire()).bilan.statut),
        StatutBilan.aEnvoyer);
  });

  test('échec : modifications gardées, état échec, reprise par réessayer',
      () async {
    final eva = lignee('EVA');
    repo.echec = true;
    c.ecrire(eva, const ValeurNombre(8));
    await c.flush();
    expect(c.etat, EtatEnregistrement.echec);
    expect(c.derniereErreur, isNotNull);
    expect(c.valeur(eva).value, const ValeurNombre(8),
        reason: 'la saisie n\'est pas perdue à l\'écran');

    repo.echec = false;
    await c.reessayer();
    expect(c.etat, EtatEnregistrement.aJour);
    expect((await relire()).valeurs[eva], const ValeurNombre(8));
  });

  test('échec puis nouvelle saisie du même champ : la plus récente gagne',
      () async {
    final eva = lignee('EVA');
    repo.echec = true;
    c.ecrire(eva, const ValeurNombre(1));
    await c.flush();
    c.ecrire(eva, const ValeurNombre(2), urgence: UrgenceEcriture.frappe);
    repo.echec = false;
    await c.flush();
    expect((await relire()).valeurs[eva], const ValeurNombre(2));
  });

  group('attributs', () {
    test('desactive / invisiblePdf : agencement du bilan', () async {
      final champ = c.agencement.sections.first.elements.first as ChampBilan;
      c.basculerAttribut(champ, Attribut.desactive, true);
      expect(c.attribut(champ, Attribut.desactive), isFalse,
          reason: 'lit l\'élément passé, pas l\'état courant');
      final courant = c.agencement.element(champ.uuid)!;
      expect(c.attribut(courant, Attribut.desactive), isTrue);
      await c.flush();
      final r = await relire();
      expect((r.agencement.element(champ.uuid) as ChampBilan).desactive, isTrue);
    });

    test('suivi : écrit dans la lignée, pas dans l\'agencement', () async {
      final champ = c.agencement.sections.first.elements.first as ChampBilan;
      expect(c.attribut(champ, Attribut.suivi), isFalse);
      c.basculerAttribut(champ, Attribut.suivi, true);
      expect(c.attribut(champ, Attribut.suivi), isTrue);
      await c.flush();
      expect((await relire()).definitions[champ.ligneeUuid]!.suivi, isTrue);
    });

    test('mémo d\'un champ : lignée', () async {
      final champ = c.agencement.sections.first.elements[1] as ChampBilan;
      c.basculerAttribut(champ, Attribut.memo, true);
      await c.flush();
      expect((await relire()).definitions[champ.ligneeUuid]!.memo, isTrue);
    });

    test('mémo d\'un tableau : propagé aux lignées de ses cases', () async {
      final tableau =
          c.agencement.sections.first.elements[2] as TableauBilan;
      expect(c.attribut(tableau, Attribut.memo), isFalse);
      c.basculerAttribut(tableau, Attribut.memo, true);
      expect(c.attribut(tableau, Attribut.memo), isTrue);
      await c.flush();
      final r = await relire();
      for (final cas in tableau.cases.first) {
        expect(r.definitions[(cas as ChampBilan).ligneeUuid]!.memo, isTrue);
      }
      // Les autres lignées ne bougent pas.
      expect(r.definitions[lignee('EVA')]!.memo, isFalse);
    });

    test('mémo d\'un tableau sans champ : bouton inactif, rien d\'écrit',
        () async {
      const vide = TableauBilan(uuid: 'v', cases: [
        [null]
      ]);
      expect(c.attribut(vide, Attribut.memo), isFalse);
    });
  });

  test('sections : navigation et ordre écrit dans l\'agencement', () async {
    final ids = c.agencement.sections.map((s) => s.uuid).toList();
    c.allerA(ids[1]);
    expect(c.sectionActive, ids[1]);
    c.allerA('inconnue');
    expect(c.sectionActive, ids[1]);

    c.deplacerSection(ids[0], 1);
    expect(c.agencement.sections.map((s) => s.uuid), [ids[1], ids[0]]);
    await c.flush();
    expect((await relire()).agencement.sections.map((s) => s.uuid),
        [ids[1], ids[0]]);
  });

  test('changer de section écrit ce qui attend', () async {
    c.ecrire(lignee('EVA'), const ValeurNombre(4),
        urgence: UrgenceEcriture.frappe);
    c.allerA(c.agencement.sections.last.uuid);
    await Future<void>.delayed(const Duration(milliseconds: 5));
    await c.flush();
    expect(repo.lots, hasLength(1));
    expect((await relire()).valeurs[lignee('EVA')], const ValeurNombre(4));
  });

  test('dispose écrit sans attendre ce qui est en attente', () async {
    final eva = lignee('EVA');
    c.ecrire(eva, const ValeurNombre(9), urgence: UrgenceEcriture.frappe);
    c.dispose();
    await Future<void>.delayed(attente);
    expect((await relire()).valeurs[eva], const ValeurNombre(9));
    // tearDown rappelle dispose() : sans effet de bord (ChangeNotifier ignore
    // les doubles dispose en test via la garde interne).
    c = ControleurBilan(repository: repo, charge: charge);
  });

  test('le notifyListeners global ne part pas à chaque frappe', () async {
    var notifs = 0;
    c.addListener(() => notifs++);
    final notes = lignee('Notes');
    c.ecrire(notes, const ValeurTexte('a'), urgence: UrgenceEcriture.frappe);
    final apresPremiere = notifs; // passage à « enCours »
    c.ecrire(notes, const ValeurTexte('ab'), urgence: UrgenceEcriture.frappe);
    c.ecrire(notes, const ValeurTexte('abc'), urgence: UrgenceEcriture.frappe);
    expect(notifs, apresPremiere, reason: 'frappes suivantes : aucune notif');
  });
}
