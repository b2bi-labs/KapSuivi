import 'dart:io';

import 'package:barcode/barcode.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart' hide Barcode;
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/widgets/app_form_modal.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../data/fiche_pass_pdf.dart';
import '../data/pass_repository.dart';
import '../data/pass_sauvegarde.dart';

/// Le scan de QR code n'existe que sur Android et iOS (Requirement 12.2).
bool get scanDisponible => Platform.isAndroid || Platform.isIOS;

/// QR code dessiné par le paquet `barcode` (le même que celui du PDF), sans
/// dépendance supplémentaire. Encode exactement la chaîne affichée (R12.3).
class QrPass extends StatelessWidget {
  const QrPass({super.key, required this.donnees, this.taille = 180});

  final String donnees;
  final double taille;

  @override
  Widget build(BuildContext context) => SizedBox.square(
        dimension: taille,
        child: CustomPaint(painter: _QrPainter(donnees)),
      );
}

class _QrPainter extends CustomPainter {
  _QrPainter(this.donnees);

  final String donnees;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white);
    final noir = Paint()..color = Colors.black;
    for (final e in Barcode.qrCode().make(
      donnees,
      width: size.width,
      height: size.height,
    )) {
      if (e is BarcodeBar && e.black) {
        canvas.drawRect(Rect.fromLTWH(e.left, e.top, e.width, e.height), noir);
      }
    }
  }

  @override
  bool shouldRepaint(_QrPainter ancien) => ancien.donnees != donnees;
}

/// Écran « Clé de sauvegarde » : pass en texte et en QR code, confirmation que
/// le pass est noté ou imprimé (déblocage de l'export), impression de la fiche
/// et régénération. Retourne `true` si le pass est confirmé à la fermeture.
class CleSauvegardeForm extends ConsumerStatefulWidget {
  const CleSauvegardeForm({super.key});

  @override
  ConsumerState<CleSauvegardeForm> createState() => _CleSauvegardeFormState();
}

class _CleSauvegardeFormState extends ConsumerState<CleSauvegardeForm> {
  PassSauvegarde? _pass;
  String? _uuid;
  bool _verifie = false;
  bool _coche = false;
  bool _occupe = false;

  @override
  void initState() {
    super.initState();
    _charger();
  }

  PassRepository get _passes => ref.read(passRepositoryProvider);

  Future<void> _charger() async {
    final ligne = await _passes.obtenirOuGenerer();
    final verifie = await _passes.estVerifie();
    if (!mounted) return;
    setState(() {
      _pass = PassSauvegarde.depuisSecret(ligne.secret);
      _uuid = ligne.uuid;
      _verifie = verifie;
      _coche = false;
    });
  }

  Future<void> _confirmer() async {
    setState(() => _occupe = true);
    await _passes.marquerVerifie();
    if (!mounted) return;
    setState(() {
      _verifie = true;
      _occupe = false;
    });
  }

  Future<void> _imprimer() async {
    final pass = _pass;
    if (pass == null) return;
    setState(() => _occupe = true);
    final messenger = ScaffoldMessenger.maybeOf(context);
    try {
      final police = pw.Font.ttf(await rootBundle.load('assets/fonts/Roboto-Regular.ttf'));
      final gras = pw.Font.ttf(await rootBundle.load('assets/fonts/Roboto-Bold.ttf'));
      final pdf = await FichePassPdf.generer(
        pass: pass,
        uuidPass: _uuid ?? '',
        emission: DateTime.now(),
        versionApp: AppConstants.appVersion,
        police: police,
        gras: gras,
      );
      await Printing.layoutPdf(
        name: 'Cle-de-sauvegarde-KapSuivi.pdf',
        onLayout: (_) async => pdf,
      );
    } catch (e) {
      if (messenger != null) {
        showAppSnackBar(messenger, 'Impression impossible : $e',
            type: TypeMessage.erreur);
      }
    } finally {
      if (mounted) setState(() => _occupe = false);
    }
  }

  Future<void> _regenerer() async {
    final ok = await showAdaptiveDialog<bool>(
      context: context,
      builder: (c) => AlertDialog.adaptive(
        title: const Text('Générer un nouveau pass ?'),
        content: const Text(
          'Les prochaines sauvegardes utiliseront le nouveau pass. Les '
          'sauvegardes déjà faites ne s\'ouvriront qu\'avec la fiche de '
          'l\'ancien pass : conservez-la.',
        ),
        actions: [
          TextButton(
            autofocus: true,
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Générer'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    setState(() => _occupe = true);
    await _passes.regenerer();
    await _charger();
    if (mounted) setState(() => _occupe = false);
  }

  @override
  Widget build(BuildContext context) {
    final pass = _pass;
    if (pass == null) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator.adaptive()),
      );
    }
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Ce pass protège vos sauvegardes. Sans lui, elles sont irrécupérables '
          'après un effacement complet de l\'appareil ou son remplacement.',
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            border: Border.all(color: theme.colorScheme.outline),
            borderRadius: BorderRadius.circular(8),
          ),
          child: SelectableText(
            pass.affichage,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Center(child: QrPass(donnees: pass.pourQr)),
        const SizedBox(height: 16),
        if (_verifie)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.verified_outlined, color: theme.colorScheme.primary),
              const SizedBox(width: 8),
              const Text('Pass confirmé sur cet appareil'),
            ],
          )
        else ...[
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            value: _coche,
            onChanged: _occupe ? null : (v) => setState(() => _coche = v ?? false),
            title: const Text('J\'ai noté ou imprimé ce pass'),
          ),
          FilledButton(
            onPressed: _coche && !_occupe ? _confirmer : null,
            child: const Text('Confirmer'),
          ),
        ],
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: _occupe ? null : _imprimer,
          icon: const Icon(Icons.print_outlined),
          label: const Text('Imprimer la fiche'),
        ),
        TextButton.icon(
          onPressed: _occupe ? null : _regenerer,
          icon: const Icon(Icons.refresh),
          label: const Text('Générer un nouveau pass'),
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: () => Navigator.of(context).pop(_verifie),
          child: const Text('Fermer'),
        ),
      ],
    );
  }
}

/// Saisie du pass au clavier (insensible à la casse, tirets et espaces ignorés),
/// avec scan du QR code sur Android et iOS. Retourne le pass décodé.
class SaisiePassForm extends StatefulWidget {
  const SaisiePassForm({super.key, this.message});

  final String? message;

  @override
  State<SaisiePassForm> createState() => _SaisiePassFormState();
}

class _SaisiePassFormState extends State<SaisiePassForm> {
  final _cle = GlobalKey<FormState>();
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  String? _valider(String? v) {
    try {
      PassSauvegarde.decoder(v ?? '');
      return null;
    } on PassInvalideException catch (e) {
      return e.message;
    }
  }

  void _soumettre() {
    if (_cle.currentState?.validate() != true) return;
    Navigator.of(context).pop(PassSauvegarde.decoder(_ctrl.text));
  }

  Future<void> _scanner() async {
    final pass = await showAppFormModal<PassSauvegarde>(
      context: context,
      title: 'Scanner la fiche',
      scrollable: false,
      body: (_) => const ScanPassForm(),
    );
    if (pass != null && mounted) Navigator.of(context).pop(pass);
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _cle,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(widget.message ??
              'Saisissez le pass de cette sauvegarde (28 caractères, imprimé sur la fiche).'),
          const SizedBox(height: 12),
          TextFormField(
            controller: _ctrl,
            autofocus: true,
            textCapitalization: TextCapitalization.characters,
            autocorrect: false,
            enableSuggestions: false,
            decoration: const InputDecoration(hintText: 'XXXX-XXXX-XXXX-XXXX-XXXX-XXXX-XXXX'),
            autovalidateMode: AutovalidateMode.onUserInteraction,
            validator: _valider,
            onFieldSubmitted: (_) => _soumettre(),
          ),
          const SizedBox(height: 12),
          FilledButton(onPressed: _soumettre, child: const Text('Valider')),
          if (scanDisponible)
            TextButton.icon(
              onPressed: _scanner,
              icon: const Icon(Icons.qr_code_scanner),
              label: const Text('Scanner le QR code'),
            ),
        ],
      ),
    );
  }
}

/// Caméra qui lit le QR code de la fiche. Retourne le pass décodé.
class ScanPassForm extends StatefulWidget {
  const ScanPassForm({super.key});

  @override
  State<ScanPassForm> createState() => _ScanPassFormState();
}

class _ScanPassFormState extends State<ScanPassForm> {
  bool _fini = false;
  String? _erreur;

  void _detecte(BarcodeCapture capture) {
    if (_fini) return;
    for (final code in capture.barcodes) {
      final brut = code.rawValue;
      if (brut == null) continue;
      try {
        final pass = PassSauvegarde.decoder(brut);
        _fini = true;
        Navigator.of(context).pop(pass);
        return;
      } on PassInvalideException {
        setState(() => _erreur = 'Ce QR code n\'est pas un pass KapSuivi.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: MobileScanner(onDetect: _detecte),
          ),
        ),
        if (_erreur != null)
          Padding(
            padding: const EdgeInsets.all(8),
            child: Text(_erreur!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ),
      ],
    );
  }
}
