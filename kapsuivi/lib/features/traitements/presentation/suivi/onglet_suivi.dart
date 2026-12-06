import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../domain/fil_suivi.dart';
import '../widgets/bilans_tab.dart' show routeBilan;
import 'fil_suivi_vue.dart';
import 'panneau_courbes.dart';

/// Onglet **Suivi** d'un traitement (spec `suivi`, R1) : le **fil** de messages
/// et le **panneau des courbes**, ce dernier **à gauche**.
///
/// - **Paysage assez large** (≥ [largeurCoteACote] px) : panneau à gauche, fil à
///   droite. Le fil est prioritaire : au moins [largeurFilMin] px, ou 60 % de la
///   largeur si c'est plus ; le panneau prend le reste.
/// - **Sinon** (portrait, ou paysage étroit) : le fil occupe l'écran ; le
///   panneau est un tiroir qui **coulisse depuis la gauche** par-dessus, à
///   l'ouverture comme à la fermeture. Il se ferme par la croix, un clic à côté
///   ou un geste vers la gauche.
///
/// Le fil reste monté sous le panneau : fermer le panneau ne fait pas perdre sa
/// position de lecture (R6.2). Cliquer un événement de mesure ouvre le panneau
/// positionné sur le champ ; cliquer un événement de bilan ouvre le bilan.
class OngletSuivi extends StatefulWidget {
  const OngletSuivi({
    super.key,
    required this.traitementUuid,
    required this.patientId,
    required this.traitementId,
  });

  final String traitementUuid;

  /// `id` locaux du patient et du traitement, uniquement pour la route du bilan.
  final int? patientId;
  final int traitementId;

  /// Largeur minimale du fil (px) quand le panneau est à côté.
  static const double largeurFilMin = 480;

  /// Largeur à partir de laquelle (en paysage) le panneau se place à côté du
  /// fil : le fil garde [largeurFilMin] et le panneau au moins 240 px.
  static const double largeurCoteACote = 720;

  @override
  State<OngletSuivi> createState() => _OngletSuiviState();
}

class _OngletSuiviState extends State<OngletSuivi> {
  /// Champ sur lequel le panneau est positionné, mémorisé jusqu'au prochain clic.
  String? _libelleChamp;

  /// Tiroir ouvert (mise en page sans panneau permanent).
  bool _ouvert = false;

  static const Duration _duree = Duration(milliseconds: 250);

  void _ouvrirBilan(String bilanUuid) {
    final patientId = widget.patientId;
    if (patientId == null) return;
    context.push(routeBilan(patientId, widget.traitementId, bilanUuid));
  }

  void _ouvrirCourbes(EvenementMesure e) => setState(() {
        _libelleChamp = e.libelle;
        _ouvert = true;
      });

  void _fermer() => setState(() => _ouvert = false);

  @override
  Widget build(BuildContext context) {
    final fil = FilSuiviVue(
      traitementUuid: widget.traitementUuid,
      onOuvrirBilan: _ouvrirBilan,
      onOuvrirCourbes: _ouvrirCourbes,
    );
    final paysage =
        MediaQuery.orientationOf(context) == Orientation.landscape;

    return LayoutBuilder(builder: (context, c) {
      if (paysage && c.maxWidth >= OngletSuivi.largeurCoteACote) {
        // Fil prioritaire : 60 % de la largeur, jamais moins de 480 px.
        final largeurFil =
            math.max(OngletSuivi.largeurFilMin, c.maxWidth * 0.6);
        return Row(
          children: [
            Expanded(
              child: PanneauCourbes(
                  libelleChamp: _libelleChamp, onFermer: null),
            ),
            const VerticalDivider(width: 1),
            SizedBox(width: largeurFil, child: fil),
          ],
        );
      }
      return _avecTiroir(fil, math.min(420.0, c.maxWidth * 0.9));
    });
  }

  /// Fil plein écran et panneau en tiroir **à gauche**.
  Widget _avecTiroir(Widget fil, double largeur) {
    return Stack(
      clipBehavior: Clip.hardEdge,
      children: [
        Positioned.fill(
          child: Column(
            children: [
              // Ouverture du tiroir sans passer par un événement.
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => setState(() => _ouvert = true),
                  icon: const Icon(Icons.insights_outlined, size: 20),
                  label: const Text('Courbes'),
                ),
              ),
              Expanded(child: fil),
            ],
          ),
        ),
        // Voile : un clic à côté du tiroir le ferme.
        Positioned.fill(
          child: IgnorePointer(
            ignoring: !_ouvert,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _fermer,
              child: AnimatedOpacity(
                duration: _duree,
                opacity: _ouvert ? 1 : 0,
                child: const ColoredBox(color: Color(0x66000000)),
              ),
            ),
          ),
        ),
        Positioned(
          top: 0,
          bottom: 0,
          left: 0,
          width: largeur,
          child: IgnorePointer(
            ignoring: !_ouvert,
            child: AnimatedSlide(
              duration: _duree,
              curve: Curves.easeOut,
              offset: _ouvert ? Offset.zero : const Offset(-1, 0),
              child: GestureDetector(
                // Glissement vers la gauche : ferme le tiroir.
                onHorizontalDragEnd: (d) {
                  if ((d.primaryVelocity ?? 0) < -300) _fermer();
                },
                child: PanneauCourbes(
                    libelleChamp: _libelleChamp, onFermer: _fermer),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
