// Images des boutons du guide (docs/assets/boutons/).
//
// Chaque bouton cité dans le guide est dessiné par le vrai widget de
// l'application (même thème, même police, mêmes icônes), puis enregistré en PNG
// transparent. La liste vient de boutons.json (python extraire_boutons.py).
//
// Lancer depuis kapsuivi/ : flutter test tool/captures_guide/boutons_test.dart
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/core/theme/app_colors.dart';
import 'package:kapsuivi/core/widgets/section_tab_bar.dart';

import 'harnais.dart';

const String _dossierBoutons = '../docs/assets/boutons';

/// Pixels réels par pixel logique (le guide affiche les images à 90 %).
const double _ratio = 3;

void main() {
  late List<Map<String, dynamic>> boutons;

  setUpAll(() async {
    await preparerPlateforme();
    Directory(_dossierBoutons).createSync(recursive: true);
    boutons = (jsonDecode(
            File('tool/captures_guide/boutons.json').readAsStringSync())
        as List)
        .cast<Map<String, dynamic>>();
  });

  testWidgets('images des boutons', (tester) async {
    debugDisableShadows = false;
    addTearDown(() => debugDisableShadows = true);
    final cle = GlobalKey();
    var ecrits = 0;
    for (final b in boutons) {
      final widget = _bouton(b);
      await tester.pumpWidget(MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: themeCapture(),
        home: Material(
          type: MaterialType.transparency,
          child: Align(
            alignment: Alignment.topLeft,
            child: RepaintBoundary(
              key: cle,
              child: Padding(
                // Marge pour l'ombre des boutons flottants et des menus ; sinon aussi
                // serrée que possible, pour un alignement net dans le texte.
                padding: EdgeInsets.all(
                    ['fab', 'menu'].contains(b['variante']) ? 8 : 2),
                child: widget,
              ),
            ),
          ),
        ),
      ));
      await tester.pump();
      final octets = await tester.runAsync(() async {
        final limite =
            tester.renderObject<RenderRepaintBoundary>(find.byKey(cle));
        final image = await limite.toImage(pixelRatio: _ratio);
        final donnees = await image.toByteData(format: ui.ImageByteFormat.png);
        return donnees!.buffer.asUint8List();
      });
      File('$_dossierBoutons/${b['id']}.png').writeAsBytesSync(octets!);
      ecrits++;
    }
    // ignore: avoid_print
    print('$ecrits images de boutons écrites dans $_dossierBoutons');
  });
}

Widget _bouton(Map<String, dynamic> b) {
  final code = b['codepoint'] as int?;
  final icone = code == null
      ? null
      : Icon(IconData(code, fontFamily: 'MaterialIcons'));
  final libelle = b['libelle'] as String;
  final label = Text(libelle);
  final fin = (b['iconeEnFin'] as bool?) ?? false;
  final alignement = fin ? IconAlignment.end : IconAlignment.start;
  void rien() {}

  switch (b['variante'] as String) {
    case 'plein':
      return icone == null
          ? FilledButton(onPressed: rien, child: label)
          : FilledButton.icon(
              onPressed: rien,
              icon: icone,
              label: label,
              iconAlignment: alignement);
    case 'action':
      // Même style que BoutonSauvegarde (rappel_sauvegarde.dart).
      final style = FilledButton.styleFrom(
        backgroundColor: AppColors.accent,
        foregroundColor: Colors.white,
      );
      return icone == null
          ? FilledButton(onPressed: rien, style: style, child: label)
          : FilledButton.icon(
              onPressed: rien, style: style, icon: icone, label: label);
    case 'contour':
      return icone == null
          ? OutlinedButton(onPressed: rien, child: label)
          : OutlinedButton.icon(
              onPressed: rien,
              icon: icone,
              label: label,
              iconAlignment: alignement);
    case 'texte':
      return icone == null
          ? TextButton(onPressed: rien, child: label)
          : TextButton.icon(
              onPressed: rien,
              icon: icone,
              label: label,
              iconAlignment: alignement);
    case 'tonal':
      return icone == null
          ? FilledButton.tonal(onPressed: rien, child: label)
          : FilledButton.tonalIcon(onPressed: rien, icon: icone, label: label);
    case 'fab':
      return libelle.isEmpty
          ? FloatingActionButton(onPressed: rien, child: icone)
          : FloatingActionButton.extended(
              onPressed: rien, icon: icone, label: label);
    case 'icone':
      return IconButton(onPressed: rien, icon: icone ?? const Icon(Icons.circle));
    case 'segment':
    case 'segment-actif':
      final actif = b['variante'] == 'segment-actif';
      return SegmentedButton<int>(
        emptySelectionAllowed: true,
        segments: [
          ButtonSegment<int>(
            value: 0,
            // L'icône d'un segment sélectionné est remplacée par la coche.
            icon: actif ? null : icone,
            label: label,
          ),
        ],
        selected: actif ? {0} : <int>{},
        onSelectionChanged: (_) {},
      );
    case 'menu':
      // Entrée d'un PopupMenuButton (icône, 12 px, libellé), sur le fond du menu.
      return Builder(
        builder: (context) => Material(
          elevation: 3,
          borderRadius: BorderRadius.circular(4),
          color: const Color(0xFFF8FAFA),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icone != null) ...[
                  IconTheme(
                    data: IconThemeData(
                        color: Theme.of(context).colorScheme.onSurfaceVariant),
                    child: icone,
                  ),
                  const SizedBox(width: 12),
                ],
                Text(libelle, style: Theme.of(context).textTheme.bodyLarge),
              ],
            ),
          ),
        ),
      );
    case 'onglet':
      // Barre d'onglets réelle (SectionTabBar), réduite à la largeur de l'onglet.
      final mesure = TextPainter(
        text: TextSpan(
          text: libelle,
          style: const TextStyle(
              fontFamily: 'Roboto', fontSize: 14, fontWeight: FontWeight.bold),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final largeur = (mesure.width + 90).clamp(120.0, 400.0);
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(
          width: largeur,
          height: 40,
          // La barre fait 52 px de haut : on la recadre sur la pastille.
          child: OverflowBox(
            minHeight: 52,
            maxHeight: 52,
            child: SectionTabBar(
              tabs: [
                SectionTab(
                  icon: code == null
                      ? Icons.circle_outlined
                      : IconData(code, fontFamily: 'MaterialIcons'),
                  label: libelle,
                ),
              ],
              selectedIndex: 0,
              onSelected: (_) {},
            ),
          ),
        ),
      );
  }
  throw StateError('Variante inconnue : ${b['variante']}');
}