import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../models/schedule_models.dart';

class NotificationSyncService {
  static final NotificationSyncService instance = NotificationSyncService._();
  NotificationSyncService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  static const String _channelId = 'pecs_routine_channel';
  static const String _channelName = 'Napirend emlékeztetők';
  static const String _channelDescription =
      'Előjelző értesítések a napi tevékenységekhez';

  Future<void> init() async {
    if (_initialized) return;

    tz.initializeTimeZones();
    try {
      tz.setLocalLocation(tz.getLocation('Europe/Budapest'));
    } catch (_) {
      tz.setLocalLocation(tz.UTC);
    }

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    await _plugin.initialize(
      settings: const InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      ),
    );

    if (!kIsWeb && Platform.isAndroid) {
      final androidImpl = _plugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      await androidImpl?.createNotificationChannel(
        const AndroidNotificationChannel(
          _channelId,
          _channelName,
          description: _channelDescription,
          importance: Importance.high,
        ),
      );
    }

    _initialized = true;
  }

  /// Futásidejű értesítési engedélyek kérése Androidon és iOS-en
  Future<bool> requestPermissions({bool requestExactAlarms = false}) async {
  await init();

  if (kIsWeb) return true;

  if (Platform.isAndroid) {
    final androidImpl = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    final granted =
        await androidImpl?.requestNotificationsPermission() ?? true;

    if (requestExactAlarms) {
      await androidImpl?.requestExactAlarmsPermission();
    }
    return granted;
  }

  if (Platform.isIOS) {
    final iosImpl = _plugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    final granted = await iosImpl?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        ) ??
        true;
    return granted;
  }

  return true;
}

  /// Ellenőrzi, hogy az értesítések engedélyezve vannak-e (szülői figyelmeztetéshez)
  Future<bool> areNotificationsEnabled() async {
    await init();
    if (kIsWeb) return true;

    if (Platform.isAndroid) {
      final androidImpl = _plugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      if (androidImpl == null) return true;
      final enabled = await androidImpl.areNotificationsEnabled();
      debugPrint('Android areNotificationsEnabled: $enabled');
      return enabled ?? true;
    }

    if (Platform.isIOS) {
      final iosImpl = _plugin
          .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>();
      final settings = await iosImpl?.checkPermissions();
      return settings?.isEnabled ?? true;
    }

    return true;
  }

  /// Egy adott nap összes tevékenységéhez szinkronizálja az X perces értesítéseket
  Future<void> syncDailyNotifications({
    required DateTime scheduleDate,
    required List<DailyScheduleItem> items,
  }) async {
    await init();
    final now = tz.TZDateTime.now(tz.local);

    for (final item in items) {
      if (item.status != DailyItemStatus.pending ||
          item.syncStatus == SyncStatus.pendingDelete) {
        await cancelNotification(item.notificationId);
        continue;
      }

      final startHour = item.effectiveStartMinutes ~/ 60;
      final startMinute = item.effectiveStartMinutes % 60;

      final activityTime = tz.TZDateTime(
        tz.local,
        scheduleDate.year,
        scheduleDate.month,
        scheduleDate.day,
        startHour,
        startMinute,
      );

      final notifyTime = activityTime
          .subtract(Duration(minutes: item.notifyBeforeMinutes));

      if (!notifyTime.isAfter(now)) {
        await cancelNotification(item.notificationId);
        continue;
      }

      final title = item.notifyBeforeMinutes > 0
          ? '${item.notifyBeforeMinutes} perc múlva: ${item.title}'
          : 'Most következik: ${item.title}';

      final body =
          'Kezdés: ${_formatMinutes(item.effectiveStartMinutes)} – Készüljünk a következő tevékenységre!';

      bool canScheduleExact = true;
      if (!kIsWeb && Platform.isAndroid) {
      final androidImpl = _plugin.resolvePlatformSpecificImplementation<
      AndroidFlutterLocalNotificationsPlugin>();
      canScheduleExact = await androidImpl?.canScheduleExactNotifications() ?? false;
      }

      await _plugin.zonedSchedule(
        id: item.notificationId,
        title: title,
        body: body,
        scheduledDate: notifyTime,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            _channelId,
            _channelName,
            channelDescription: _channelDescription,
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
        androidScheduleMode: canScheduleExact ? AndroidScheduleMode.exactAllowWhileIdle : AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  }

  Future<void> cancelNotification(int notificationId) async {
    await init();
    await _plugin.cancel(id: notificationId);
  }

  Future<void> cancelAllNotifications() async {
    await init();
    await _plugin.cancelAll();
  }

  String _formatMinutes(int totalMinutes) {
    final h = (totalMinutes ~/ 60).toString().padLeft(2, '0');
    final m = (totalMinutes % 60).toString().padLeft(2, '0');
    return '$h:$m';
  }
}