import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    // Initialize timezone database
    tz.initializeTimeZones();

    const AndroidInitializationSettings androidInit =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings iosInit = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings settings = InitializationSettings(
      android: androidInit,
      iOS: iosInit,
    );

    await _plugin.initialize(
      settings,
      // Optional: handle taps on notifications here
      // onDidReceiveNotificationResponse: (response) { ... },
    );

    // Request runtime permissions on Android 13+ and iOS
    final androidImpl = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    // Handle different plugin versions by calling via dynamic and trying both method names.
    final dynamic androidDynamic = androidImpl;
    if (androidDynamic != null) {
      try {
        // Newer versions may use requestNotificationsPermission
        await androidDynamic.requestNotificationsPermission();
      } catch (_) {
        try {
          // Older versions may expose requestPermission
          await androidDynamic.requestPermission();
        } catch (_) {
          // Some plugin versions may not expose any request method on Android.
        }
      }
    }

    // On iOS, permissions are requested via DarwinInitializationSettings during initialization.
    // This avoids referencing DarwinFlutterLocalNotificationsPlugin which may not exist in some versions.
  }

  static Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
  }) async {
    final androidDetails = AndroidNotificationDetails(
      'reminder_channel',
      'Reminders',
      channelDescription: 'Reminder notifications',
      importance: Importance.max,
      priority: Priority.high,
    );

    const iosDetails = DarwinNotificationDetails();

    final details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    // Convert to timezone-aware datetime in local timezone
    tz.TZDateTime scheduledTz = tz.TZDateTime.from(scheduledDate, tz.local);

    // If the scheduled time is in the past, schedule a few seconds later instead
    final now = tz.TZDateTime.now(tz.local);
    if (scheduledTz.isBefore(now)) {
      scheduledTz = now.add(const Duration(seconds: 5));
    }

    await _plugin.zonedSchedule(
      id,
      title,
      body,
      scheduledTz,
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }
}
