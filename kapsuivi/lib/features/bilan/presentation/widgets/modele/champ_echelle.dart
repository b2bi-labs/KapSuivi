import 'package:flutter/material.dart';
import '../../../../../core/widgets/app_form_modal.dart';
import '../../../data/models/echelle_definition.dart';

/// Curseur d'**échelle** à pas discrets (R3.18–R3.24), partagé par l'aperçu de
/// l'éditeur de modèle (non interactif) et la saisie à la réalisation (#7).
///
/// La valeur est un multiple de la grille `min + k × pas` ou `null` (« non
/// renseigné » ≠ 0, R3.19). Les plages colorent la piste, la poignée et la
/// valeur ; la couleur du texte respecte un contraste ≥ 3:1 (R3.22).
class ChampEchelle extends StatelessWidget {
  const ChampEchelle({
    super.key,
    required this.min,
    required this.max,
    required this.pas,
    required this.plages,
    this.unite,
    this.valeur,
    this.onChanged,
  });

  final double min;
  final double max;
  final double pas;
  final List<PlageEchelle> plages;
  final String? unite;

  /// Valeur courante (`null` = non renseigné).
  final double? valeur;

  /// Null = aperçu non interactif (éditeur).
  final ValueChanged<double?>? onChanged;

  bool get _interactif => onChanged != null;

  static const double largeurMin = 160;

  GrilleEchelle get _grille => GrilleEchelle(min: min, max: max, pas: pas);

  void _definir(double v) => onChanged?.call(_grille.arrondir(v));

  @override
  Widget build(BuildContext context) {
    final grille = _grille;
    final fond = Theme.of(context).colorScheme.surface;
    final plage = valeur == null ? null : EchelleOps.plageDe(plages, valeur!);
    final couleurPlage = plage == null ? null : Color(plage.couleur);
    final couleurTexte = plage == null
        ? Theme.of(context).colorScheme.onSurface
        : Color(couleurLisible(plage.couleur, fondArgb(fond)));

    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: largeurMin),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          _valeur(context, couleurTexte, plage),
          const SizedBox(height: 4),
          _piste(context, grille, couleurPlage),
          if (grille.nbIntervalles <= 20) _graduations(context, grille),
          _reperes(context),
        ],
      ),
    );
  }

  Widget _valeur(BuildContext context, Color couleurTexte, PlageEchelle? plage) {
    final texte = valeur == null
        ? '—'
        : '${_format(valeur!)}${unite != null ? ' $unite' : ''}';
    final style = Theme.of(context)
        .textTheme
        .headlineSmall
        ?.copyWith(fontWeight: FontWeight.w700, color: couleurTexte);
    return Row(
      children: [
        // Valeur (avec son unité) puis libellé de la plage : si la place
        // manque (unité longue), le libellé passe à la ligne au lieu de
        // déborder, et un texte trop long se replie lui-même.
        Expanded(
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            children: [
              GestureDetector(
                onTap: _interactif ? () => _saisirClavier(context) : null,
                child: Text(texte, style: style),
              ),
              if (plage?.libelle != null)
                Text(plage!.libelle!,
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(color: couleurTexte)),
            ],
          ),
        ),
        if (_interactif && valeur != null)
          IconButton(
            tooltip: 'Effacer',
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.close, size: 18),
            onPressed: () => onChanged?.call(null),
          ),
        if (_interactif) ...[
          IconButton(
            tooltip: 'Diminuer',
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.remove),
            onPressed: () => _definir((valeur ?? min) - pas),
          ),
          IconButton(
            tooltip: 'Augmenter',
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.add),
            onPressed: () => _definir(valeur == null ? min : valeur! + pas),
          ),
        ],
      ],
    );
  }

  Widget _piste(BuildContext context, GrilleEchelle grille, Color? couleurPlage) {
    final onSurface = Theme.of(context).colorScheme.onSurface;
    // Pas de LayoutBuilder : il est incompatible avec le calcul de dimensions
    // intrinsèques d'une case de tableau ou d'une colonne (Table / Intrinsic
    // *). La largeur du geste est relue sur le RenderBox local au tap / drag.
    void majDepuis(Offset local, BuildContext ctx) {
      final box = ctx.findRenderObject();
      if (box is! RenderBox || box.size.width <= 0) return;
      final t = (local.dx / box.size.width).clamp(0.0, 1.0);
      _definir(min + t * (max - min));
    }

    final piste = SizedBox(
      height: 36,
      width: double.infinity,
      child: CustomPaint(
        painter: _PistePainter(
          min: min,
          max: max,
          plages: plages,
          valeur: valeur,
          couleurPoignee: couleurPlage ?? Theme.of(context).colorScheme.primary,
          contour: onSurface,
          // Gris moyen visible en l'absence de plage (R3.13).
          pisteNeutre: Colors.grey.shade400,
        ),
      ),
    );
    if (!_interactif) return IgnorePointer(child: piste);
    return Builder(
      builder: (ctx) => GestureDetector(
        onTapDown: (d) => majDepuis(d.localPosition, ctx),
        onHorizontalDragUpdate: (d) => majDepuis(d.localPosition, ctx),
        child: piste,
      ),
    );
  }

  Widget _graduations(BuildContext context, GrilleEchelle grille) {
    final couleur = Theme.of(context).colorScheme.outlineVariant;
    return SizedBox(
      height: 6,
      child: CustomPaint(
        painter: _GraduationsPainter(nb: grille.nbIntervalles, couleur: couleur),
      ),
    );
  }

  Widget _reperes(BuildContext context) {
    final style = Theme.of(context)
        .textTheme
        .bodySmall
        ?.copyWith(color: Colors.grey.shade600);
    final suffixe = unite != null ? ' $unite' : '';
    // Unité longue : chaque borne se raccourcit (points de suspension) plutôt
    // que de déborder.
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text('${_format(min)}$suffixe',
              style: style, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text('${_format(max)}$suffixe',
              style: style,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end),
        ),
      ],
    );
  }

  Future<void> _saisirClavier(BuildContext context) async {
    final v = await showAppFormModal<double?>(
      context: context,
      title: 'Valeur',
      maxWidth: 360,
      body: (_) => _SaisieValeurForm(
        initiale: valeur == null ? '' : _format(valeur!),
        aide: 'Entre ${_format(min)} et ${_format(max)}',
        unite: unite,
      ),
    );
    if (v != null) _definir(v);
  }

  String _format(double v) {
    final arrondi = (v * 1000).round() / 1000;
    return arrondi == arrondi.roundToDouble()
        ? arrondi.toInt().toString()
        : arrondi.toString();
  }
}

/// Formulaire de saisie clavier d'une valeur numérique (dans
/// `showAppFormModal`). Ferme avec le nombre saisi (virgule ou point), ou null
/// si le texte n'est pas un nombre.
class _SaisieValeurForm extends StatefulWidget {
  const _SaisieValeurForm({
    required this.initiale,
    required this.aide,
    this.unite,
  });

  final String initiale;
  final String aide;
  final String? unite;

  @override
  State<_SaisieValeurForm> createState() => _SaisieValeurFormState();
}

class _SaisieValeurFormState extends State<_SaisieValeurForm> {
  late final TextEditingController _ctrl =
      TextEditingController(text: widget.initiale);

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _valider() =>
      Navigator.pop(context, double.tryParse(_ctrl.text.replaceAll(',', '.')));

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _ctrl,
          autofocus: true,
          keyboardType:
              const TextInputType.numberWithOptions(decimal: true, signed: true),
          decoration: InputDecoration(
              helperText: widget.aide, suffixText: widget.unite),
          onSubmitted: (_) => _valider(),
        ),
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: _valider,
          icon: const Icon(Icons.check),
          label: const Text('Valider'),
        ),
      ],
    );
  }
}

/// Convertit une [Color] de fond en ARGB int pour [couleurLisible].
int fondArgb(Color c) => c.toARGB32();

class _PistePainter extends CustomPainter {
  _PistePainter({
    required this.min,
    required this.max,
    required this.plages,
    required this.valeur,
    required this.couleurPoignee,
    required this.contour,
    required this.pisteNeutre,
  });

  final double min;
  final double max;
  final List<PlageEchelle> plages;
  final double? valeur;
  final Color couleurPoignee;
  final Color contour;
  final Color pisteNeutre;

  double _t(double v) => ((v - min) / (max - min)).clamp(0.0, 1.0);

  @override
  void paint(Canvas canvas, Size size) {
    const h = 8.0;
    final y = size.height / 2;
    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, y - h / 2, size.width, h),
      const Radius.circular(4),
    );
    canvas.save();
    canvas.clipRRect(rrect);
    if (plages.isEmpty) {
      canvas.drawRect(
          Rect.fromLTWH(0, y - h / 2, size.width, h), Paint()..color = pisteNeutre);
    } else {
      for (var i = 0; i < plages.length; i++) {
        final debut = _t(plages[i].debut) * size.width;
        final fin =
            (i + 1 < plages.length ? _t(plages[i + 1].debut) : 1.0) * size.width;
        canvas.drawRect(Rect.fromLTRB(debut, y - h / 2, fin, y + h / 2),
            Paint()..color = Color(plages[i].couleur));
      }
    }
    canvas.restore();

    if (valeur != null) {
      final cx = _t(valeur!) * size.width;
      canvas.drawCircle(Offset(cx, y), 10, Paint()..color = couleurPoignee);
      canvas.drawCircle(
          Offset(cx, y),
          10,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..color = contour);
    }
  }

  @override
  bool shouldRepaint(_PistePainter old) =>
      old.valeur != valeur ||
      old.plages != plages ||
      old.min != min ||
      old.max != max;
}

class _GraduationsPainter extends CustomPainter {
  _GraduationsPainter({required this.nb, required this.couleur});
  final int nb;
  final Color couleur;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = couleur
      ..strokeWidth = 1;
    for (var k = 0; k <= nb; k++) {
      final x = (nb == 0 ? 0 : k / nb) * size.width;
      canvas.drawLine(Offset(x, 0), Offset(x, 4), paint);
    }
  }

  @override
  bool shouldRepaint(_GraduationsPainter old) => old.nb != nb;
}
