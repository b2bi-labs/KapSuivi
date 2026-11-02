import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/database/app_database.dart';
import '../models/template_definition.dart';

/// Repository de la librairie de **modèles de bilan** (R1, R2, design §9.1).
///
/// La structure (sections → éléments, arbre) est stockée en JSON dans
/// `templates.structure` (voir [TemplateDefinition]). Le **favori** est une
/// colonne dédiée, basculée directement depuis la carte de la liste, hors
/// brouillon de l'éditeur (R1.11–R1.14).
///
/// Les bilans réalisés sont des snapshots indépendants : modifier ou supprimer
/// un modèle ne les affecte pas (R1.5).
class TemplateRepository {
  TemplateRepository(this._db);

  final AppDatabase _db;
  static const _uuid = Uuid();

  /// Modèles triés : **favoris d'abord**, puis par nom (R1.13). La recherche
  /// par titre filtre cette liste côté UI et conserve donc l'ordre.
  Stream<List<Template>> watchAll() {
    return (_db.select(_db.templates)
          ..orderBy([
            (t) => OrderingTerm.desc(t.favori),
            (t) => OrderingTerm.asc(t.nom),
          ]))
        .watch();
  }

  Stream<Template?> watchByUuid(String uuid) {
    return (_db.select(_db.templates)..where((t) => t.uuid.equals(uuid)))
        .watchSingleOrNull();
  }

  /// Crée un modèle neuf (une section par défaut, R2.14). Retourne son uuid.
  Future<String> creer(String nom) async {
    final uuid = _uuid.v4();
    final now = DateTime.now();
    await _db.into(_db.templates).insert(
          TemplatesCompanion.insert(
            uuid: uuid,
            nom: nom.trim(),
            structure: TemplateDefinition.nouveau().encode(),
            dateCreation: now,
            dateMiseAJour: now,
          ),
        );
    return uuid;
  }

  Future<void> renommer(String uuid, String nom) =>
      _update(uuid, TemplatesCompanion(nom: Value(nom.trim())));

  /// Sauvegarde complète (bouton « Sauvegarder » de l'éditeur) : nom et
  /// structure en une seule écriture. Ne touche pas au favori.
  Future<void> enregistrer(
    String uuid, {
    required String nom,
    required TemplateDefinition definition,
  }) =>
      _update(
        uuid,
        TemplatesCompanion(
          nom: Value(nom.trim()),
          structure: Value(definition.encode()),
        ),
      );

  /// Définit le favori (bascule depuis la carte, écriture immédiate, R1.12).
  Future<void> definirFavori(String uuid, bool favori) =>
      _update(uuid, TemplatesCompanion(favori: Value(favori)));

  /// Duplique un modèle (R1.4) : nouvel uuid, structure copiée, **favori remis
  /// à false** et copie **personnelle** (non pré-livrée), R1.11. Retourne le
  /// nouvel uuid.
  ///
  /// Les uuids internes des sections/éléments sont locaux au document : les
  /// conserver dans la copie est sans effet (les lignées naissent à
  /// l'instanciation d'un bilan, design §2.1).
  Future<String> dupliquer(Template source) async {
    final uuid = _uuid.v4();
    final now = DateTime.now();
    await _db.into(_db.templates).insert(
          TemplatesCompanion.insert(
            uuid: uuid,
            nom: '${source.nom} (copie)',
            structure: source.structure,
            preLivre: const Value(false),
            favori: const Value(false),
            dateCreation: now,
            dateMiseAJour: now,
          ),
        );
    return uuid;
  }

  /// Supprime définitivement un modèle. Toujours autorisé : les bilans
  /// réalisés ont leur propre snapshot (R1.5).
  Future<void> supprimer(String uuid) async {
    await (_db.delete(_db.templates)..where((t) => t.uuid.equals(uuid))).go();
  }

  Future<void> _update(String uuid, TemplatesCompanion data) async {
    await (_db.update(_db.templates)..where((t) => t.uuid.equals(uuid))).write(
      data.copyWith(dateMiseAJour: Value(DateTime.now())),
    );
  }
}

final templateRepositoryProvider = Provider<TemplateRepository>((ref) {
  return TemplateRepository(ref.watch(appDatabaseProvider));
});

final templatesProvider = StreamProvider<List<Template>>((ref) {
  return ref.watch(templateRepositoryProvider).watchAll();
});

final templateByUuidProvider =
    StreamProvider.family<Template?, String>((ref, uuid) {
  return ref.watch(templateRepositoryProvider).watchByUuid(uuid);
});
