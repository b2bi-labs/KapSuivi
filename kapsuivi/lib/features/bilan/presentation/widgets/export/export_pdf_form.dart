import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/orthographe/champ_orthographe.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/widgets/app_form_modal.dart';
import '../../../../settings/data/repositories/praticien_repository.dart';
import '../../../../traitements/data/models/choix_export_pdf.dart';
import '../../../../traitements/data/repositories/traitement_repository.dart';
import '../../../data/export/bilan_pdf_service.dart';
import '../../../data/export/enregistreur_pdf.dart';
import '../../../data/export/export_bilan_pdf.dart';
import '../densite_options.dart';

/// Ouvre le formulaire d'export PDF d'un bilan (R10, design §11) : texte libre
/// facultatif et options, **repris du dernier export du traitement** (enregistrés
/// dans la base, chiffrée), avertissement si l'en-tête praticien est incomplet
/// (R10.7), puis génération et enregistrement à l'emplacement choisi par le
/// praticien (sélecteur de fichier). Retourne le chemin enregistré, ou null si
/// annulé.
Future<String?> demanderExportPdf(
  BuildContext context, {
  required String bilanUuid,
  required String traitementUuid,
}) async {
  final repo =
      ProviderScope.containerOf(context).read(traitementRepositoryProvider);
  final precedent = await repo.lireChoixExportPdf(traitementUuid) ??
      const ChoixExportPdf();
  if (!context.mounted) return null;
  return showAppFormModal<String>(
    context: context,
    title: 'Exporter en PDF',
    body: (_) => _ExportPdfForm(
      bilanUuid: bilanUuid,
      traitementUuid: traitementUuid,
      initial: precedent,
    ),
  );
}

class _ExportPdfForm extends ConsumerStatefulWidget {
  const _ExportPdfForm({
    required this.bilanUuid,
    required this.traitementUuid,
    required this.initial,
  });

  final String bilanUuid;
  final String traitementUuid;
  final ChoixExportPdf initial;

  @override
  ConsumerState<_ExportPdfForm> createState() => _ExportPdfFormState();
}

class _ExportPdfFormState extends ConsumerState<_ExportPdfForm> {
  late final ControleurOrthographe _texte;
  late bool _annexesScores;
  late bool _ignorerChampsVides;
  bool _occupe = false;
  String? _erreur;
  late final TraitementRepository _repo;
  late ChoixExportPdf _enregistre;

  @override
  void initState() {
    super.initState();
    _repo = ref.read(traitementRepositoryProvider);
    _enregistre = widget.initial;
    _texte = ControleurOrthographe(text: widget.initial.texte);
    _annexesScores = widget.initial.annexesScores;
    _ignorerChampsVides = widget.initial.ignorerChampsVides;
  }

  @override
  void dispose() {
    // Fermeture sans génération : on retient quand même la saisie.
    _memoriser();
    _texte.dispose();
    super.dispose();
  }

  /// Enregistre les choix courants dans le traitement (si modifiés), pour le
  /// prochain export.
  Future<void> _memoriser() async {
    final choix = ChoixExportPdf(
      texte: _texte.text,
      annexesScores: _annexesScores,
      ignorerChampsVides: _ignorerChampsVides,
    );
    if (choix == _enregistre) return;
    _enregistre = choix;
    try {
      await _repo.enregistrerChoixExportPdf(widget.traitementUuid, choix);
    } catch (_) {
      // Mémorisation de confort : un échec ne doit pas bloquer l'export.
    }
  }

  Future<void> _generer() async {
    await _memoriser();
    setState(() {
      _occupe = true;
      _erreur = null;
    });
    try {
      final pdf = await ref.read(bilanPdfServiceProvider).generer(
            widget.bilanUuid,
            texteLibre: _texte.text,
            annexesScores: _annexesScores,
            ignorerChampsVides: _ignorerChampsVides,
          );
      final chemin = await ref.read(enregistreurPdfProvider).enregistrer(pdf);
      if (!mounted) return;
      if (chemin == null) {
        // Sélecteur annulé : on reste sur le formulaire, sans erreur.
        setState(() => _occupe = false);
        return;
      }
      Navigator.pop(context, chemin);
    } catch (_) {
      if (mounted) {
        setState(() {
          _occupe = false;
          _erreur = 'Impossible de générer ou d\'enregistrer le PDF.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final praticien = ref.watch(praticienProvider);
    final manques = praticien.hasValue
        ? problemesEntetePraticien(praticien.valueOrNull)
        : const <String>[];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (manques.isNotEmpty) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.accent),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.warning_amber_rounded,
                    color: AppColors.accent, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'L\'en-tête sera incomplet : ${manques.join(' et ')} du '
                    'praticien ne sont pas renseignés (Paramètres → '
                    'Informations praticien).',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
        ChampOrthographe(
          child: TextField(
            controller: _texte,
            enabled: !_occupe,
            minLines: 3,
            maxLines: 6,
            keyboardType: TextInputType.multiline,
            textInputAction: TextInputAction.newline,
            contextMenuBuilder: menuContextuelOrthographe,
            decoration: const InputDecoration(
              labelText: 'Texte libre (facultatif)',
              helperText: 'Inséré après l\'en-tête du praticien, avant la '
                  'signature. Conservé pour les prochains exports de ce '
                  'traitement.',
              alignLabelWithHint: true,
            ),
          ),
        ),
        const SizedBox(height: 8),
        LigneCase(
          libelle: 'Exporter le détail des scores en annexe',
          coche: _annexesScores,
          onChanged: _occupe
              ? null
              : (v) => setState(() => _annexesScores = v),
        ),
        LigneCase(
          libelle: 'Exporter les champs non remplis',
          coche: !_ignorerChampsVides,
          onChanged: _occupe
              ? null
              : (v) => setState(() => _ignorerChampsVides = !v),
        ),
        const SizedBox(height: 8),
        Text(
          'Le PDF contient des données du patient en clair. Vous choisissez '
          'son emplacement d\'enregistrement : envoyez-le par votre '
          'messagerie sécurisée, puis supprimez-le s\'il n\'est plus utile.',
          style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
        ),
        if (_erreur != null) ...[
          const SizedBox(height: 8),
          Text(_erreur!, style: const TextStyle(color: AppColors.error)),
        ],
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: _occupe ? null : _generer,
          icon: _occupe
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.picture_as_pdf_outlined),
          label: Text(_occupe ? 'Génération…' : 'Générer et enregistrer'),
        ),
      ],
    );
  }
}
