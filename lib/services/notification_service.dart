import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as timezone;
import 'package:flutter/foundation.dart';
import 'package:mealbox/l10n/generated/app_localizations.dart';
import '../constants.dart';
import 'settings_service.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    if (kIsWeb) return;

    tz.initializeTimeZones();
    timezone.setLocalLocation(timezone.getLocation('Europe/Berlin'));

    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    final DarwinInitializationSettings initializationSettingsDarwin =
        DarwinInitializationSettings(
      requestSoundPermission: false,
      requestBadgePermission: false,
      requestAlertPermission: false,
    );

    final InitializationSettings initializationSettings =
        InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsDarwin,
      macOS: initializationSettingsDarwin,
    );

    await flutterLocalNotificationsPlugin.initialize(
      settings: initializationSettings,
    );
  }

  Future<void> requestPermissions() async {
    if (kIsWeb) return;

    try {
      await flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
    } catch (e) {
      debugPrint('Error requesting notification permission: $e');
    }

    try {
      await flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestExactAlarmsPermission();
    } catch (e) {
      debugPrint('Error requesting exact alarms permission: $e');
    }

    try {
      await flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          );
    } catch (e) {
      debugPrint('Error requesting iOS permissions: $e');
    }
  }

  Future<void> scheduleMealReminders(AppLocalizations l10n) async {
    if (kIsWeb) return;
    await cancelAllNotifications(); // Clear existing ones first

    final times = SettingsService.instance.reminderTimes;
    final entries = [
      (
        id: 0,
        title: l10n.breakfastReminderTitle,
        body: l10n.breakfastReminderBody,
        minutes: times[0]
      ),
      (
        id: 1,
        title: l10n.lunchReminderTitle,
        body: l10n.lunchReminderBody,
        minutes: times[1]
      ),
      (
        id: 2,
        title: l10n.dinnerReminderTitle,
        body: l10n.dinnerReminderBody,
        minutes: times[2]
      ),
    ];

    for (final entry in entries) {
      await _scheduleDailyReminder(
        id: entry.id,
        title: entry.title,
        body: entry.body,
        hour: entry.minutes ~/ 60,
        minute: entry.minutes % 60,
      );
    }
  }

  Future<void> _scheduleDailyReminder({
    required int id,
    required String title,
    required String body,
    required int hour,
    required int minute,
  }) async {
    await flutterLocalNotificationsPlugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: _nextInstanceOfTime(hour, minute),
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          AppConstants.notificationChannelReminders,
          'Mahlzeiten Erinnerungen',
          channelDescription: 'Erinnert dich an regelmäßige Mahlzeiten',
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  timezone.TZDateTime _nextInstanceOfTime(int hour, int minute) {
    final timezone.TZDateTime now = timezone.TZDateTime.now(timezone.local);
    timezone.TZDateTime scheduledDate = timezone.TZDateTime(
        timezone.local, now.year, now.month, now.day, hour, minute);
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }
    return scheduledDate;
  }

  Future<void> testNotification(AppLocalizations l10n) async {
    if (kIsWeb) return;
    await flutterLocalNotificationsPlugin.show(
      id: 99,
      title: l10n.testNotificationTitle,
      body: l10n.testNotificationBody,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          AppConstants.notificationChannelTest,
          'Test Benachrichtigungen',
          channelDescription:
              'Wird zum Testen der Benachrichtigungen verwendet',
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
    );
  }

  Future<void> cancelReminder(int id) async {
    if (kIsWeb) return;
    await flutterLocalNotificationsPlugin.cancel(id: id);
    debugPrint('Abgebrochene Erinnerung mit ID: $id');
  }

  Future<void> cancelAllNotifications() async {
    if (kIsWeb) return;
    await flutterLocalNotificationsPlugin.cancelAll();
  }
}
