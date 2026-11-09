import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Met l'application en **plein écran immersif** sur Android (barre d'état et
/// barre de navigation masquées, `SystemUiMode.immersiveSticky`).
///
/// Un glissement depuis le bord de l'écran affiche brièvement les barres, qui
/// se masquent d'elles-mêmes ensuite. Le mode est **réappliqué au retour au
/// premier plan** : Android peut restaurer les barres après un sélecteur de
/// photo, la caméra ou un changement d'application.
///
/// Sans effet sur les autres plateformes (Windows, iOS, web).
class ModeImmersifAndroid extends StatefulWidget {
  const ModeImmersifAndroid({super.key, required this.child});

  final Widget child;

  @override
  State<ModeImmersifAndroid> createState() => _ModeImmersifAndroidState();
}

class _ModeImmersifAndroidState extends State<ModeImmersifAndroid>
    with WidgetsBindingObserver {
  static bool get _actif => !kIsWeb && Platform.isAndroid;

  @override
  void initState() {
    super.initState();
    if (!_actif) return;
    WidgetsBinding.instance.addObserver(this);
    _appliquer();
  }

  @override
  void dispose() {
    if (_actif) WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _appliquer();
  }

  void _appliquer() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
