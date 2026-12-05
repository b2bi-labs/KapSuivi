import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/date_input_formatter.dart';
import '../../../bilan/data/models/statut_bilan.dart';
import '../../../bilan/data/repositories/bilan_tag_repository.dart';
import '../../../traitements/data/repositories/tag_repository.dart';
import '../../data/models/filtre_documents.dart';
import '../../data/models/type_document.dart';
import '../providers/filtre_documents_provider.dart';
import 'puce_choix_filtre.dart';

/// Critères de filtrage de la liste des documents (spec `documents`, R3 et R4).
/// Chaque changement est **appliqué tout de suite** au filtre courant.
///
/// Affiché dans un panneau latéral (grand écran) ou dans un modal. Deux
/// sections : **Document** (statut, tags du document, date) et **Traitement**
/// (état, tags du traitement). Le critère « type » n'apparaît que lorsqu'il y a
/// plusieurs types de documents.
class PanneauFiltres extends ConsumerWidget {
  const PanneauFiltres({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final f = ref.watch(filtreDocumentsProvider.select((e) => e.filtre));
    final notifier = ref.read(filtreDocumentsProvider.notifier);
    final tagsBilan =
        ref.watch(bilanTagsProvider).valueOrNull ?? const <BilanTag>[];
    final tagsTraitement =
        ref.watch(tagsStreamProvider).valueOrNull ?? const <TraitementTag>[];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _TitreSection(icone: Icons.description_outlined, titre: 'Document'),
        const _Libelle('Type'),
        const _TypeFixe(),
        const SizedBox(height: 16),
        const _Libelle('État'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final s in StatutBilan.values)
              PuceChoixFiltre(
                libelle: s.libelle,
                couleur: Color(s.couleur),
                selectionne: f.statuts.contains(s),
                onChanged: (v) => notifier.modifier((f) => f.copyWith(
                    statuts: v
                        ? {...f.statuts, s}
                        : ({...f.statuts}..remove(s)))),
              ),
          ],
        ),
        const SizedBox(height: 16),
        const _Libelle('Tags du document'),
        _SelecteurTags(
          disponibles: [
            for (final t in tagsBilan) _TagChoix(t.uuid, t.nom, Color(t.couleur)),
          ],
          vide: 'Aucun tag de bilan.',
          selection: f.tagsDocument,
          mode: f.modeTagsDocument,
          sans: f.sansTagDocument,
          onSelection: (s) => notifier.modifier(
              (f) => f.copyWith(tagsDocument: s, sansTagDocument: false)),
          onMode: (m) =>
              notifier.modifier((f) => f.copyWith(modeTagsDocument: m)),
          onSans: (v) => notifier.modifier((f) => f.copyWith(
              sansTagDocument: v, tagsDocument: v ? <String>{} : null)),
        ),
        const SizedBox(height: 16),
        const _Libelle('Date du bilan'),
        _SelecteurPeriode(
          periode: f.periode,
          onChanged: (p) => notifier.modifier((f) => p == null || p.estVide
              ? f.copyWith(effacerPeriode: true)
              : f.copyWith(periode: p)),
        ),
        const SizedBox(height: 24),
        const _TitreSection(icone: Icons.folder_open_outlined, titre: 'Traitement'),
        const _Libelle('État du traitement'),
        SegmentedButton<EtatTraitement>(
          showSelectedIcon: true,
          segments: const [
            ButtonSegment(
                value: EtatTraitement.tous,
                icon: Icon(Icons.all_inclusive),
                label: Text('Tous')),
            ButtonSegment(
                value: EtatTraitement.actif,
                icon: Icon(Icons.play_circle_outline),
                label: Text('Actif')),
            ButtonSegment(
                value: EtatTraitement.cloture,
                icon: Icon(Icons.check_circle_outline),
                label: Text('Clôturé')),
          ],
          selected: {f.etatTraitement},
          onSelectionChanged: (s) => notifier
              .modifier((f) => f.copyWith(etatTraitement: s.first)),
        ),
        const SizedBox(height: 16),
        const _Libelle('Tags du traitement'),
        _SelecteurTags(
          disponibles: [
            for (final t in tagsTraitement)
              _TagChoix(t.uuid, t.nom, Color(t.couleur)),
          ],
          vide: 'Aucun tag de traitement.',
          selection: f.tagsTraitement,
          mode: f.modeTagsTraitement,
          sans: f.sansTagTraitement,
          onSelection: (s) => notifier.modifier(
              (f) => f.copyWith(tagsTraitement: s, sansTagTraitement: false)),
          onMode: (m) =>
              notifier.modifier((f) => f.copyWith(modeTagsTraitement: m)),
          onSans: (v) => notifier.modifier((f) => f.copyWith(
              sansTagTraitement: v, tagsTraitement: v ? <String>{} : null)),
        ),
        const SizedBox(height: 24),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: f.estVide ? null : notifier.reinitialiser,
            icon: const Icon(Icons.filter_alt_off_outlined),
            label: const Text('Réinitialiser les filtres'),
          ),
        ),
      ],
    );
  }
}

class _TitreSection extends StatelessWidget {
  const _TitreSection({required this.icone, required this.titre});

  final IconData icone;
  final String titre;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icone, size: 20, color: AppColors.primary),
          const SizedBox(width: 8),
          Text(
            titre,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: AppColors.primary, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _Libelle extends StatelessWidget {
  const _Libelle(this.texte);

  final String texte;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text(texte, style: Theme.of(context).textTheme.titleSmall),
    );
  }
}

class _TagChoix {
  const _TagChoix(this.uuid, this.nom, this.couleur);
  final String uuid;
  final String nom;
  final Color couleur;
}

/// Sélection de tags avec le mode (au moins un / tous) et « Sans tag ». Un tag
/// cité par le filtre mais supprimé de la librairie reste visible, grisé, pour
/// pouvoir être retiré (R3.11).
class _SelecteurTags extends StatelessWidget {
  const _SelecteurTags({
    required this.disponibles,
    required this.vide,
    required this.selection,
    required this.mode,
    required this.sans,
    required this.onSelection,
    required this.onMode,
    required this.onSans,
  });

  final List<_TagChoix> disponibles;
  final String vide;
  final Set<String> selection;
  final ModeTags mode;
  final bool sans;
  final ValueChanged<Set<String>> onSelection;
  final ValueChanged<ModeTags> onMode;
  final ValueChanged<bool> onSans;

  @override
  Widget build(BuildContext context) {
    final connus = {for (final t in disponibles) t.uuid};
    final supprimes = [for (final u in selection) if (!connus.contains(u)) u];

    if (disponibles.isEmpty && supprimes.isEmpty) {
      return Text(vide, style: TextStyle(color: Colors.grey.shade600));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            PuceChoixFiltre(
              libelle: 'Sans tag',
              couleur: Colors.blueGrey,
              selectionne: sans,
              onChanged: onSans,
            ),
            for (final t in disponibles)
              PuceChoixFiltre(
                libelle: t.nom,
                couleur: t.couleur,
                selectionne: selection.contains(t.uuid),
                onChanged: (v) => onSelection(
                    v ? {...selection, t.uuid} : ({...selection}..remove(t.uuid))),
              ),
            for (final u in supprimes)
              PuceChoixFiltre(
                libelle: 'Tag supprimé',
                couleur: Colors.grey,
                selectionne: true,
                onChanged: (_) => onSelection({...selection}..remove(u)),
              ),
          ],
        ),
        if (selection.length > 1 && !sans) ...[
          const SizedBox(height: 8),
          // Une icône par segment : largeur stable à la sélection.
          SegmentedButton<ModeTags>(
            segments: const [
              ButtonSegment(
                  value: ModeTags.auMoinsUn,
                  icon: Icon(Icons.looks_one_outlined),
                  label: Text('Au moins un')),
              ButtonSegment(
                  value: ModeTags.tous,
                  icon: Icon(Icons.done_all),
                  label: Text('Tous')),
            ],
            selected: {mode},
            onSelectionChanged: (s) => onMode(s.first),
          ),
        ],
      ],
    );
  }
}

/// Type de document : fixé à « Bilan » tant qu'il n'existe pas d'autre type.
/// Affiché pour situer la liste, non modifiable ; il ne filtre rien.
class _TypeFixe extends StatelessWidget {
  const _TypeFixe();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Chip(
        avatar: Icon(Icons.assignment_outlined,
            size: 18, color: Colors.grey.shade700),
        label: Text(TypeDocument.bilan.libelle),
        backgroundColor: Colors.grey.shade100,
        side: BorderSide(color: Colors.grey.shade300),
      ),
    );
  }
}

/// Raccourcis « Plus de 7 jours » / « Plus de 30 jours » (bouton segmenté,
/// toucher le segment choisi le désélectionne) et deux dates. Un raccourci
/// **remplit les champs** avec les dates qu'il représente ; modifier une date
/// transforme la période en bornes ordinaires.
class _SelecteurPeriode extends StatelessWidget {
  const _SelecteurPeriode({required this.periode, required this.onChanged});

  final PeriodeDate? periode;
  final ValueChanged<PeriodeDate?> onChanged;

  @override
  Widget build(BuildContext context) {
    final relatif = periode?.relatif;
    final bornes = (periode ?? const PeriodeDate()).bornes(DateTime.now());
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Une icône par segment : largeur stable à la sélection.
        SegmentedButton<PeriodeRelative>(
          emptySelectionAllowed: true,
          segments: const [
            ButtonSegment(
                value: PeriodeRelative.plusDe7Jours,
                icon: Icon(Icons.history),
                label: Text('Plus de 7 jours')),
            ButtonSegment(
                value: PeriodeRelative.plusDe30Jours,
                icon: Icon(Icons.date_range),
                label: Text('Plus de 30 jours')),
          ],
          selected: {?relatif},
          onSelectionChanged: (s) => onChanged(
              s.isEmpty ? null : PeriodeDate(relatif: s.first)),
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _ChampDate(
                etiquette: 'Du',
                valeur: bornes.debut,
                onChanged: (d) =>
                    onChanged(PeriodeDate(debut: d, fin: bornes.fin)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _ChampDate(
                etiquette: 'Au',
                valeur: bornes.fin,
                onChanged: (d) =>
                    onChanged(PeriodeDate(debut: bornes.debut, fin: d)),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
/// Champ date JJ/MM/AAAA. Appelle [onChanged] avec la date dès qu'elle est
/// complète et valide, et avec `null` quand le champ est vidé. Se resynchronise
/// quand [valeur] change de l'extérieur (requête favorite, réinitialisation).
class _ChampDate extends StatefulWidget {
  const _ChampDate({
    required this.etiquette,
    required this.valeur,
    required this.onChanged,
  });

  final String etiquette;
  final DateTime? valeur;
  final ValueChanged<DateTime?> onChanged;

  @override
  State<_ChampDate> createState() => _ChampDateState();
}

class _ChampDateState extends State<_ChampDate> {
  late final _controller = TextEditingController(text: _texte(widget.valeur));

  static String _texte(DateTime? d) =>
      d == null ? '' : DateInputFormatter.format(d);

  @override
  void didUpdateWidget(_ChampDate old) {
    super.didUpdateWidget(old);
    // Resynchronise seulement si la valeur extérieure diffère de la saisie
    // (une saisie incomplète ne doit pas être effacée).
    if (widget.valeur != old.valeur &&
        DateInputFormatter.parse(_controller.text) != widget.valeur) {
      _controller.text = _texte(widget.valeur);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _surSaisie(String texte) {
    if (texte.isEmpty) {
      widget.onChanged(null);
    } else if (texte.length == 10) {
      final d = DateInputFormatter.parse(texte);
      if (d != null) widget.onChanged(d);
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: _controller,
      keyboardType: TextInputType.number,
      inputFormatters: [DateInputFormatter()],
      autovalidateMode: AutovalidateMode.onUserInteraction,
      validator: DateInputFormatter.validator,
      onChanged: _surSaisie,
      decoration: InputDecoration(
        isDense: true,
        prefixText: '${widget.etiquette} ',
        hintText: 'JJ/MM/AAAA',
        suffixIcon: _controller.text.isEmpty
            ? null
            : IconButton(
                tooltip: 'Effacer',
                icon: const Icon(Icons.close, size: 18),
                onPressed: () {
                  _controller.clear();
                  _surSaisie('');
                },
              ),
      ),
    );
  }
}
