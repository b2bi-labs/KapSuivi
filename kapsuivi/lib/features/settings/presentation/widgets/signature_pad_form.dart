import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:signature/signature.dart';
import '../../../../core/theme/app_colors.dart';

/// Formulaire de capture de signature au doigt ou à la souris, à afficher dans
/// `showAppFormModal`. Renvoie les bytes PNG de la signature via
/// `Navigator.pop`, ou null si annulé.
class SignaturePadForm extends StatefulWidget {
  const SignaturePadForm({super.key});

  @override
  State<SignaturePadForm> createState() => _SignaturePadFormState();
}

class _SignaturePadFormState extends State<SignaturePadForm> {
  late final SignatureController _controller;

  @override
  void initState() {
    super.initState();
    _controller = SignatureController(
      penStrokeWidth: 3,
      penColor: Colors.black,
      exportBackgroundColor: Colors.white,
    );
    _controller.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _validate() async {
    if (_controller.isEmpty) return;
    final bytes = await _controller.toPngBytes();
    if (!mounted) return;
    Navigator.pop<Uint8List?>(context, bytes);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade300),
          ),
          clipBehavior: Clip.antiAlias,
          child: Signature(
            controller: _controller,
            height: 220,
            backgroundColor: Colors.white,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            TextButton.icon(
              icon: const Icon(Icons.undo),
              label: const Text('Effacer'),
              onPressed:
                  _controller.isEmpty ? null : () => _controller.clear(),
            ),
            const Spacer(),
            FilledButton.icon(
              icon: const Icon(Icons.check),
              label: const Text('Valider'),
              style:
                  FilledButton.styleFrom(backgroundColor: AppColors.primary),
              onPressed: _controller.isEmpty ? null : _validate,
            ),
          ],
        ),
      ],
    );
  }
}
