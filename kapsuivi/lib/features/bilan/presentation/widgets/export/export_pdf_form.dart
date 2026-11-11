import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/widgets/app_form_modal.dart';
import '../../../../settings/data/repositories/praticien_repository.dart';
import '../../../data/export/bilan_pdf_service.dart';
import '../../../data/export/enregistreur_pdf.dart';
import '../../../data/export/export_bilan_pdf.dart';
import '../densite_options.dart';

/// Ouvre le formulaire d'export PDF d'un bilan (R10, design §11) : texte libre
/// facultatif, avertissement si l'en-tête praticien est incomplet (R10.7),
/// puis génération et enregistrement à l'emplacement choisi par le praticien
/// (sélecteur de fichier). Retourne le chemin enregistré, ou null si annulé.
Future<String?> demanderExportPdf(BuildContext context, String bilanUuid) {
  return showAppFormModal<String>(
    context: context,
    title: 'Exporter en PDF',
    body: (_) => _ExportPdfForm(bilanUuid: bilanUuid),
  );
}

class _ExportPdfForm extends ConsumerStatefulWidget {
  const _ExportPdfForm({required this.bilanUuid});

  final String bilanUuid;

  @override
  ConsumerState<_ExportPdfForm> createState() => _ExportPdfFormState();
}

class _ExportPdfFormState extends ConsumerState<_ExportPdfForm> {
  final TextEditingController _texte = TextEditingController();
  bool _annexesScores = false;
  bool _occupe = false;
  String? _erreur;

  @override
  void dispose() {
    _texte.dispose();
    super.dispose();
  }

  Future<void> _generer() async {
    setState(() {
      _occupe = true;
      _erreur = null;
    });
    try {
      final pdf = await ref
          .read(bilanPdfServiceProvider)
          .generer(widget.bilanUuid,
              texteLibre: _texte.text, annexesScores: _annexesScores);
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
        TextField(
          controller: _texte,
          enabled: !_occupe,
          minLines: 3,
          maxLines: 6,
          keyboardType: TextInputType.multiline,
          textInputAction: TextInputAction.newline,
          decoration: const InputDecoration(
            labelText: 'Texte libre (facultatif)',
            helperText:
                'Inséré après l\'en-tête du praticien, avant la signature.',
            alignLabelWithHint: true,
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
