import 'dart:io';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Notification de progression d'une sauvegarde ou d'une restauration. Spec
/// `sauvegarde-restauration`, Requirement 11 et design §8. Le contenu est
/// **générique** (type d'opération, étape, pourcentage) : jamais de donnée
/// patient ni de nom de fichier personnel (Requirement 11.2).
abstract class NotificateurProgression {
  /// Prépare le plugin et demande la permission de notification (refusée : on
  /// continue, la progression reste visible dans l'application).
  Future<void> debut(String titre, String etape);

  /// Met à jour la progression ([fraction] de 0 à 1, `null` si indéterminée).
  Future<void> progression(String titre, String etape, double? fraction);

  /// Remplace la notification de progression par le résultat.
  Future<void> fin(String titre, String message, {bool erreur = false});
}

/// Sans effet : plateformes sans notification de progression (iOS, tests).
class NotificateurAucun implements NotificateurProgression {
  const NotificateurAucun();

  @override
  Future<void> debut(String titre, String etape) async {}

  @override
  Future<void> progression(String titre, String etape, double? fraction) async {}

  @override
  Future<void> fin(String titre, String message, {bool erreur = false}) async {}
}

/// Android (notification de progression et service de premier plan `dataSync`)
/// et Windows (toast avec barre de progression). Autres plateformes : sans effet.
///
/// **Non vérifié sur appareil** (prototypes P5 et P6 de la spec) : le toast
/// Windows d'une application non empaquetée et le service de premier plan sous
/// Android 14 sont à valider sur matériel.
class NotificateurLocal implements NotificateurProgression {
  NotificateurLocal({FlutterLocalNotificationsPlugin? plugin})
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;

  static const _idProgression = 4242;
  static const _canal = 'sauvegarde';
  static const _barreWindows = 'progression-sauvegarde';

  bool _pret = false;
  bool _actif = false;

  bool get _supporte => Platform.isAndroid || Platform.isWindows;

  Future<void> _initialiser() async {
    if (_pret || !_supporte) return;
    _pret = true;
    try {
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          windows: WindowsInitializationSettings(
            appName: 'KapSuivi',
            appUserModelId: 'fr.kapsuivi.app',
            // Identifiant de l'activation des notifications (stable).
            guid: '6f1d2a4e-3b7c-4c8e-9a52-1f0d7e5b9c31',
          ),
        ),
      );
      if (Platform.isAndroid) {
        await _plugin
            .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>()
            ?.requestNotificationsPermission();
      }
    } catch (_) {
      _pret = false;
    }
  }

  static const _detailsAndroid = AndroidNotificationDetails(
    _canal,
    'Sauvegarde et restauration',
    channelDescription: 'Progression des sauvegardes et des restaurations',
    importance: Importance.low,
    priority: Priority.low,
    ongoing: true,
    onlyAlertOnce: true,
    showProgress: true,
    indeterminate: true,
  );

  @override
  Future<void> debut(String titre, String etape) async {
    if (!_supporte) return;
    await _initialiser();
    _actif = true;
    try {
      if (Platform.isAndroid) {
        // Maintient le processus actif en arrière-plan (service `dataSync`).
        await _plugin
            .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>()
            ?.startForegroundService(
              id: _idProgression,
              title: titre,
              body: etape,
              notificationDetails: _detailsAndroid,
              foregroundServiceTypes: {
                AndroidServiceForegroundType.foregroundServiceTypeDataSync,
              },
            );
      } else {
        await _afficherWindows(titre, etape, null);
      }
    } catch (_) {}
  }

  @override
  Future<void> progression(String titre, String etape, double? fraction) async {
    if (!_supporte || !_actif) return;
    try {
      if (Platform.isAndroid) {
        final pourcent = fraction == null ? 0 : (fraction * 100).round();
        await _plugin.show(
          id: _idProgression,
          title: titre,
          body: fraction == null ? etape : '$etape · $pourcent %',
          notificationDetails: NotificationDetails(
            android: AndroidNotificationDetails(
              _canal,
              'Sauvegarde et restauration',
              importance: Importance.low,
              priority: Priority.low,
              ongoing: true,
              onlyAlertOnce: true,
              showProgress: true,
              maxProgress: 100,
              progress: pourcent,
              indeterminate: fraction == null,
            ),
          ),
        );
      } else {
        final windows = _plugin.resolvePlatformSpecificImplementation<
            FlutterLocalNotificationsWindows>();
        await windows?.updateProgressBar(
          notificationId: _idProgression,
          progressBar: WindowsProgressBar(
            id: _barreWindows,
            status: etape,
            value: fraction,
          ),
        );
      }
    } catch (_) {}
  }

  @override
  Future<void> fin(String titre, String message, {bool erreur = false}) async {
    if (!_supporte) return;
    _actif = false;
    try {
      if (Platform.isAndroid) {
        await _plugin
            .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>()
            ?.stopForegroundService();
        await _plugin.show(
          id: _idProgression + 1,
          title: titre,
          body: message,
          notificationDetails: const NotificationDetails(
            android: AndroidNotificationDetails(
              _canal,
              'Sauvegarde et restauration',
              importance: Importance.defaultImportance,
            ),
          ),
        );
      } else {
        await _plugin.cancel(id: _idProgression);
        await _plugin.show(
          id: _idProgression + 1,
          title: titre,
          body: message,
        );
      }
    } catch (_) {}
  }

  Future<void> _afficherWindows(String titre, String etape, double? fraction) {
    return _plugin.show(
      id: _idProgression,
      title: titre,
      body: etape,
      notificationDetails: NotificationDetails(
        windows: WindowsNotificationDetails(
          progressBars: [
            WindowsProgressBar(id: _barreWindows, status: etape, value: fraction),
          ],
        ),
      ),
    );
  }
}
