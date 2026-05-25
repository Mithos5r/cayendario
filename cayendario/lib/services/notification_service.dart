import 'dart:async';
import 'dart:io';

import 'package:data/data.dart';
import 'package:domain/domain.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get_it/get_it.dart';
import 'package:middleware/middleware.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  final service = NotificationService.instance;
  await service._showLocalNotification(message);
}

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;

    tz.initializeTimeZones();

    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    final androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    final iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    await _localNotifications.initialize(
      InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      ),
      onDidReceiveNotificationResponse: _onNotificationTap,
    );

    await _createNotificationChannels();

    final messaging = FirebaseMessaging.instance;

    await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (defaultTargetPlatform == TargetPlatform.iOS) {
      await messaging.getAPNSToken();
    }

    try {
      final token = await messaging.getToken();
      if (token != null) {
        await _saveToken(token);
      }
    } catch (_) {
      // APNS token not available on iOS simulator - expected
    }

    try {
      await messaging.setAutoInitEnabled(true);
    } catch (_) {}

    messaging.onTokenRefresh.listen((token) => _saveToken(token));

    FirebaseMessaging.onMessage.listen(_onForegroundMessage);

    FirebaseMessaging.onMessageOpenedApp.listen(_onNotificationTapMessage);
  }

  Future<void> _createNotificationChannels() async {
    if (!Platform.isAndroid) return;

    final androidPlugin = _localNotifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    await androidPlugin?.createNotificationChannel(
      AndroidNotificationChannel(
        'events',
        'Eventos',
        description: 'Notificaciones de eventos',
        importance: Importance.high,
      ),
    );

    await androidPlugin?.createNotificationChannel(
      AndroidNotificationChannel(
        'groups',
        'Grupos',
        description: 'Notificaciones de grupos',
        importance: Importance.high,
      ),
    );

    await androidPlugin?.createNotificationChannel(
      AndroidNotificationChannel(
        'reminders',
        'Recordatorios',
        description: 'Recordatorios de eventos',
        importance: Importance.defaultImportance,
      ),
    );
  }

  Future<void> _saveToken(String token) async {
    try {
      final getIt = GetIt.instance;
      final authRepo = getIt<AuthRepository>();
      final result = await authRepo.getCurrentUser();
      result.fold(
        (_) {},
        (user) async {
          final saveToken = getIt<SaveFcmTokenMiddleware>();
          await saveToken.execute(
            SaveFcmTokenParams(
              userId: user.id,
              token: token,
              platform: Platform.isAndroid ? 'android' : 'ios',
            ),
          );
        },
      );
    } catch (_) {}
  }

  Future<void> _onForegroundMessage(RemoteMessage message) async {
    await _showLocalNotification(message);
  }

  Future<void> _showLocalNotification(RemoteMessage message) async {
    final title = message.notification?.title ?? 'Cayendario';
    final body = message.notification?.body ?? '';
    final data = message.data;

    final androidDetails = AndroidNotificationDetails(
      data['channel'] as String? ?? 'events',
      'Eventos',
      channelDescription: 'Notificaciones de eventos',
      importance: Importance.high,
      priority: Priority.high,
    );
    final iosDetails = DarwinNotificationDetails();
    final details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    int id;
    try {
      id = data['id'] != null
          ? int.parse(data['id'].toString())
          : DateTime.now().millisecondsSinceEpoch ~/ 1000;
    } catch (_) {
      id = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    }

    await _localNotifications.show(id, title, body, details);
  }

  void _onNotificationTap(NotificationResponse response) {
    final payload = response.payload;
    if (payload != null) {
      _navigateToEvent(payload);
    }
  }

  void _onNotificationTapMessage(RemoteMessage message) {
    final eventId = message.data['eventId'];
    if (eventId != null) {
      _navigateToEvent(eventId as String);
    }
  }

  void _navigateToEvent(String eventId) {
    debugPrint('Navigate to event: $eventId');
  }

  Future<void> scheduleEventReminder({
    required int notificationId,
    required String title,
    required String body,
    required DateTime scheduledDate,
  }) async {
    final androidDetails = AndroidNotificationDetails(
      'reminders',
      'Recordatorios',
      channelDescription: 'Recordatorios de eventos',
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
    );
    final iosDetails = DarwinNotificationDetails();
    final details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    final now = tz.TZDateTime.now(tz.local);
    final scheduled = tz.TZDateTime.from(scheduledDate, tz.local);
    final target = scheduled.isBefore(now) ? now : scheduled;

    await _localNotifications.zonedSchedule(
      notificationId,
      title,
      body,
      target,
      details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  Future<void> cancelEventReminder(int notificationId) async {
    await _localNotifications.cancel(notificationId);
  }

  Future<void> cancelAllReminders() async {
    await _localNotifications.cancelAll();
  }
}
