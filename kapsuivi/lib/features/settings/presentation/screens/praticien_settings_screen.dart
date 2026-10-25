import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/media_service.dart';
import '../../data/repositories/praticien_repository.dart';
import '../widgets/signature_pad_dialog.dart';

/// Écran "Informations praticien" (table singleton).
class PraticienSettingsScreen extends ConsumerStatefulWidget {
  const PraticienSettingsScreen({super.key});

  @override
  ConsumerState<PraticienSettingsScreen> createState() =>
      _PraticienSettingsScreenState();
}

class _PraticienSettingsScreenState
    extends ConsumerState<PraticienSettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomPrenomCtrl = TextEditingController();
  final _professionCtrl = TextEditingController();
  final _adresseCtrl = TextEditingController();
  final _telephoneCtrl = TextEditingController();
  final _messagerieCtrl = TextEditingController();
  final _courrielCtrl = TextEditingController();
  final _adeliCtrl = TextEditingController();
  final _rppsCtrl = TextEditingController();

  bool _initialized = false;
  bool _saving = false;

  /// Chemin chiffré de la signature actuellement enregistrée (persisté).
  String? _signaturePath;

  /// Bytes d'une nouvelle signature en attente d'enregistrement (dessin/import).
  Uint8List? _pendingSignatureBytes;

  /// Indique que l'utilisateur a demandé la suppression de la signature.
  bool _signatureCleared = false;

  @override
  void dispose() {
    _nomPrenomCtrl.dispose();
    _professionCtrl.dispose();
    _adresseCtrl.dispose();
    _telephoneCtrl.dispose();
    _messagerieCtrl.dispose();
    _courrielCtrl.dispose();
    _adeliCtrl.dispose();
    _rppsCtrl.dispose();
    super.dispose();
  }

  void _hydrate(Praticien p) {
    _nomPrenomCtrl.text = p.nomPrenom;
    _professionCtrl.text = p.profession;
    _adresseCtrl.text = p.adresse ?? '';
    _telephoneCtrl.text = p.telephone ?? '';
    _messagerieCtrl.text = p.messagerieSecurisee ?? '';
    _courrielCtrl.text = p.courriel ?? '';
    _adeliCtrl.text = p.numeroAdeli ?? '';
    _rppsCtrl.text = p.numeroRpps ?? '';
    _signaturePath = p.signaturePath;
  }

  @override
  Widget build(BuildContext context) {
    // Pré-remplissage une seule fois quand les données arrivent.
    ref.listen<AsyncValue<Praticien?>>(praticienProvider, (prev, next) {
      next.whenData((p) {
        if (!_initialized && p != null && mounted) {
          setState(() {
            _initialized = true;
            _hydrate(p);
          });
        }
      });
    });
    if (!_initialized) {
      final current = ref.read(praticienProvider).valueOrNull;
      if (current != null) {
        _initialized = true;
        _hydrate(current);
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Informations praticien')),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
            _field(_nomPrenomCtrl, 'NOM Prénom *', Icons.badge_outlined,
                required: true,
                capitalization: TextCapitalization.words),
            _field(_professionCtrl, 'Profession *',
                Icons.medical_services_outlined,
                required: true,
                capitalization: TextCapitalization.sentences),
            _field(_adresseCtrl, 'Adresse', Icons.home_outlined,
                maxLines: 3, capitalization: TextCapitalization.sentences),
            _field(_telephoneCtrl, 'Numéro de téléphone',
                Icons.phone_outlined,
                keyboard: TextInputType.phone),
            _field(_messagerieCtrl, 'Messagerie sécurisée',
                Icons.mark_email_read_outlined,
                keyboard: TextInputType.emailAddress,
                validator: _optionalEmail),
            _field(_courrielCtrl, 'Courriel', Icons.email_outlined,
                keyboard: TextInputType.emailAddress,
                validator: _optionalEmail),
            _field(_adeliCtrl, 'N° ADELI', Icons.badge_outlined,
                keyboard: TextInputType.number),
            _field(_rppsCtrl, 'N° RPPS', Icons.badge_outlined,
                keyboard: TextInputType.number),
            const SizedBox(height: 16),
            _buildSignatureSection(context),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _saving ? null : _save,
                icon: _saving
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator.adaptive(
                          strokeWidth: 2,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Colors.white),
                        ))
                    : const Icon(Icons.check),
                label: const Text('Enregistrer'),
              ),
            ),
          ],
          ),
        ),
      ),
    );
  }

  Widget _buildSignatureSection(BuildContext context) {
    final media = ref.read(mediaServiceProvider);
    final hasSignature = _pendingSignatureBytes != null ||
        (!_signatureCleared && _signaturePath != null);

    Widget preview;
    if (_pendingSignatureBytes != null) {
      preview = Image.memory(_pendingSignatureBytes!, fit: BoxFit.contain);
    } else if (!_signatureCleared && _signaturePath != null) {
      preview = FutureBuilder<Uint8List?>(
        future: media.loadSignature(_signaturePath),
        builder: (c, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(
                child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator.adaptive(strokeWidth: 2)));
          }
          if (snap.data == null) {
            return const Center(child: Text('Signature indisponible'));
          }
          return Image.memory(snap.data!, fit: BoxFit.contain);
        },
      );
    } else {
      preview = Center(
        child: Text('Aucune signature',
            style: TextStyle(color: Colors.grey.shade500)),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Signature', style: TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Container(
          height: 140,
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade300),
          ),
          clipBehavior: Clip.antiAlias,
          padding: const EdgeInsets.all(8),
          child: preview,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(
              icon: const Icon(Icons.draw_outlined, size: 18),
              label: const Text('Dessiner'),
              onPressed: _drawSignature,
            ),
            OutlinedButton.icon(
              icon: const Icon(Icons.image_outlined, size: 18),
              label: const Text('Importer'),
              onPressed: _importSignature,
            ),
            if (hasSignature)
              TextButton.icon(
                icon: const Icon(Icons.delete_outline,
                    size: 18, color: Colors.red),
                label: const Text('Effacer',
                    style: TextStyle(color: Colors.red)),
                onPressed: () => setState(() {
                  _pendingSignatureBytes = null;
                  _signatureCleared = true;
                }),
              ),
          ],
        ),
      ],
    );
  }

  Future<void> _drawSignature() async {
    final bytes = await showDialog<Uint8List?>(
      context: context,
      builder: (_) => const SignaturePadDialog(),
    );
    if (bytes != null && mounted) {
      setState(() {
        _pendingSignatureBytes = bytes;
        _signatureCleared = false;
      });
    }
  }

  Future<void> _importSignature() async {
    final media = ref.read(mediaServiceProvider);
    final path = await media.pickAndSaveSignature();
    if (path != null && mounted) {
      // L'import enregistre déjà le fichier chiffré : on adopte son chemin et
      // on recharge l'aperçu.
      setState(() {
        _pendingSignatureBytes = null;
        _signaturePath = path;
        _signatureCleared = false;
      });
    }
  }

  Widget _field(
    TextEditingController ctrl,
    String label,
    IconData icon, {
    bool required = false,
    int maxLines = 1,
    TextInputType keyboard = TextInputType.text,
    TextCapitalization capitalization = TextCapitalization.none,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: ctrl,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          alignLabelWithHint: maxLines > 1,
        ),
        keyboardType:
            maxLines > 1 ? TextInputType.multiline : keyboard,
        textInputAction:
            maxLines > 1 ? TextInputAction.newline : null,
        textCapitalization: capitalization,
        maxLines: maxLines,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        validator: validator ??
            (required
                ? (v) =>
                    v == null || v.trim().isEmpty ? 'Champ obligatoire' : null
                : null),
      ),
    );
  }

  static String? _optionalEmail(String? v) {
    if (v == null || v.trim().isEmpty) return null;
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim())) {
      return 'Adresse e-mail invalide';
    }
    return null;
  }

  Future<void> _save() async {
    final messenger = ScaffoldMessenger.of(context);
    if (!_formKey.currentState!.validate()) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Veuillez compléter les champs obligatoires'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      final media = ref.read(mediaServiceProvider);

      // Résout le chemin de signature à persister.
      String? signaturePath;
      if (_pendingSignatureBytes != null) {
        // Nouvelle signature dessinée → enregistrement chiffré.
        signaturePath = await media.saveSignatureBytes(_pendingSignatureBytes!);
      } else if (_signatureCleared) {
        signaturePath = null;
      } else {
        signaturePath = _signaturePath;
      }

      await ref.read(praticienRepositoryProvider).save(
            nomPrenom: _nomPrenomCtrl.text,
            profession: _professionCtrl.text,
            adresse: _adresseCtrl.text,
            telephone: _telephoneCtrl.text,
            messagerieSecurisee: _messagerieCtrl.text,
            courriel: _courrielCtrl.text,
            numeroAdeli: _adeliCtrl.text,
            numeroRpps: _rppsCtrl.text,
            signaturePath: signaturePath,
          );
      if (!mounted) return;
      // Met à jour l'état local après succès.
      setState(() {
        _signaturePath = signaturePath;
        _pendingSignatureBytes = null;
        _signatureCleared = false;
      });
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Informations praticien enregistrées'),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        messenger.showSnackBar(
          const SnackBar(
              content: Text('Une erreur est survenue.'),
              backgroundColor: Colors.red),
        );
      }
      return;
    }
    if (mounted) setState(() => _saving = false);
  }
}
