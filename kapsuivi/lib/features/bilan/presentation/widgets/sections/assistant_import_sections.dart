import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../../../core/database/app_database.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/utils/text_utils.dart';
import '../../../../../core/widgets/app_search_field.dart';
import '../../../data/models/template_definition.dart';
import '../../../data/repositories/template_repository.dart';
import '../modele/element_card.dart';

/// Assistant d'**import de sections** d'un autre modèle de la librairie
/// (R2.14, R2.31, R2.52–R2.59, design §9.6.7).
///
/// Dialogue modal en deux étapes : (a) choix du **modèle source**, avec
/// recherche par titre ([exclureTemplateUuid] écarte le modèle courant) ;
/// (b) choix des **sections** (cases à cocher + « Aperçu » en lecture seule).
///
/// Retourne les sections retenues, **déjà copiées à uuids neufs** et dans
/// l'**ordre du modèle d'origine** (R2.55, R2.56), ou null si l'assistant est
/// fermé ou validé sans section : l'appelant n'applique alors rien.
///
/// L'assistant ne connaît pas son contexte : l'éditeur de modèle ajoute les
/// sections telles quelles ; la réalisation d'un bilan (#7) les instanciera en
/// lignées (R2.59).
Future<List<SectionModele>?> importerSectionsDeModele(
  BuildContext context, {
  String? exclureTemplateUuid,
}) {
  return showDialog<List<SectionModele>>(
    context: context,
    builder: (_) => Dialog(
      child: _AssistantImportSections(exclureTemplateUuid: exclureTemplateUuid),
    ),
  );
}

/// Sections d'un modèle de la librairie ; une structure illisible donne une
/// liste vide (le modèle est alors signalé et non sélectionnable).
List<SectionModele> _sectionsDe(Template t) {
  try {
    return TemplateDefinition.decode(t.structure).sections;
  } on Object {
    return const [];
  }
}

class _AssistantImportSections extends ConsumerStatefulWidget {
  const _AssistantImportSections({this.exclureTemplateUuid});

  final String? exclureTemplateUuid;

  @override
  ConsumerState<_AssistantImportSections> createState() =>
      _AssistantImportSectionsState();
}

class _AssistantImportSectionsState
    extends ConsumerState<_AssistantImportSections> {
  /// Recherche de la page 1, conservée au retour (R2.53).
  String _requete = '';

  /// Modèle source choisi (null = page 1) et ses sections.
  Template? _source;
  List<SectionModele> _sections = const [];

  /// Sections cochées (uuids du modèle source).
  final Set<String> _coches = {};

  /// Section en cours d'aperçu (null = liste).
  SectionModele? _apercu;

  /// Blocs repliés dans l'aperçu (état d'affichage local).
  final Set<String> _replies = {};

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 720, maxHeight: 680),
      child: _apercu != null
          ? _vueApercu(_apercu!)
          : _source != null
              ? _vueSections(_source!)
              : _vueModeles(),
    );
  }

  // ── Page 1 : modèle source ───────────────────────────────────────────────

  Widget _vueModeles() {
    final modelesAsync = ref.watch(templatesProvider);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _entete('Importer des sections'),
        AppSearchField(
          hint: 'Rechercher un modèle',
          // Conservée au retour depuis la page des sections (R2.53).
          initialValue: _requete,
          onChanged: (v) => setState(() => _requete = v),
        ),
        Flexible(
          child: modelesAsync.when(
            loading: () =>
                const Center(child: CircularProgressIndicator.adaptive()),
            error: (_, _) => const Center(child: Text('Erreur de chargement.')),
            data: (modeles) {
              final autres = [
                for (final t in modeles)
                  if (t.uuid != widget.exclureTemplateUuid) t,
              ];
              final filtres = [
                for (final t in autres)
                  if (TextUtils.correspond(t.nom, _requete)) t,
              ];
              if (autres.isEmpty) {
                return const _Vide('Aucun autre modèle dans la librairie.');
              }
              if (filtres.isEmpty) {
                return _Vide('Aucun résultat pour « $_requete ».');
              }
              return ListView.builder(
                shrinkWrap: true,
                itemCount: filtres.length,
                itemBuilder: (_, i) {
                  final t = filtres[i];
                  final sections = _sectionsDe(t);
                  return ListTile(
                    leading: Icon(
                        t.favori ? Icons.star : Icons.description_outlined,
                        color: t.favori ? AppColors.accent : null),
                    title: Text(t.nom),
                    subtitle: Text(sections.isEmpty
                        ? 'Aucune section'
                        : '${sections.length} '
                            'section${sections.length > 1 ? 's' : ''}'),
                    trailing: const Icon(Icons.chevron_right),
                    enabled: sections.isNotEmpty,
                    onTap: () => setState(() {
                      _source = t;
                      _sections = sections;
                      _coches.clear();
                    }),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  // ── Page 2 : sections du modèle ──────────────────────────────────────────

  Widget _vueSections(Template source) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _entete(source.nom),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text('Cochez les sections à ajouter à la fin du modèle.',
                style: TextStyle(color: Colors.grey.shade600)),
          ),
        ),
        Flexible(
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: _sections.length,
            itemBuilder: (_, i) {
              final s = _sections[i];
              final n = s.elements.length;
              return CheckboxListTile(
                value: _coches.contains(s.uuid),
                onChanged: (v) => setState(
                    () => v == true ? _coches.add(s.uuid) : _coches.remove(s.uuid)),
                title: Text(s.titre.isEmpty ? 'Sans titre' : s.titre),
                subtitle: Text(
                    n == 0 ? 'Vide' : '$n élément${n > 1 ? 's' : ''}'),
                secondary: IconButton(
                  tooltip: 'Aperçu',
                  icon: const Icon(Icons.visibility_outlined),
                  onPressed: () => setState(() {
                    _replies.clear();
                    _apercu = s;
                  }),
                ),
                controlAffinity: ListTileControlAffinity.leading,
              );
            },
          ),
        ),
        const Divider(height: 1),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              TextButton.icon(
                onPressed: () => setState(() {
                  _source = null;
                  _sections = const [];
                  _coches.clear();
                }),
                icon: const Icon(Icons.arrow_back),
                label: const Text('Retour'),
              ),
              const Spacer(),
              FilledButton.icon(
                onPressed: _coches.isEmpty ? null : _valider,
                icon: const Icon(Icons.file_download_outlined),
                label: Text(_coches.length > 1
                    ? 'Importer ${_coches.length} sections'
                    : 'Importer'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Sections cochées, **copiées à uuids neufs**, dans l'ordre du modèle
  /// d'origine (R2.55, R2.56).
  void _valider() {
    const uuid = Uuid();
    Navigator.pop(context, [
      for (final s in _sections)
        if (_coches.contains(s.uuid)) s.copierAvecNouveauxIds(uuid.v4),
    ]);
  }

  // ── Aperçu d'une section (lecture seule, R2.54) ──────────────────────────

  Widget _vueApercu(SectionModele section) {
    final actions = ActionsElement.apercu(
      estReplie: _replies.contains,
      onBasculerRepli: (uuid) => setState(
          () => _replies.contains(uuid) ? _replies.remove(uuid) : _replies.add(uuid)),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _entete(section.titre.isEmpty ? 'Sans titre' : section.titre),
        Flexible(
          child: section.elements.isEmpty
              ? const _Vide('Cette section est vide.')
              : SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var i = 0; i < section.elements.length; i++)
                        ElementCard(
                          key: ValueKey(section.elements[i].uuid),
                          element: section.elements[i],
                          conteneurUuid: section.uuid,
                          index: i,
                          actions: actions,
                        ),
                    ],
                  ),
                ),
        ),
        const Divider(height: 1),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Retour : revient à la liste sans cocher.
              TextButton.icon(
                onPressed: () => setState(() => _apercu = null),
                icon: const Icon(Icons.arrow_back),
                label: const Text('Retour'),
              ),
              const Spacer(),
              // Coche la case de la section puis revient à la liste.
              FilledButton.icon(
                onPressed: () => setState(() {
                  _coches.add(section.uuid);
                  _apercu = null;
                }),
                icon: const Icon(Icons.check),
                label: const Text('Ajouter cette section'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _entete(String titre) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 8, 8),
        child: Row(
          children: [
            Expanded(
              child: Text(titre,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: AppColors.primary, fontWeight: FontWeight.w600)),
            ),
            IconButton(
              tooltip: 'Fermer',
              icon: const Icon(Icons.close),
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      );
}

class _Vide extends StatelessWidget {
  const _Vide(this.texte);
  final String texte;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(32),
        child: Center(
          child: Text(texte,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600)),
        ),
      );
}
