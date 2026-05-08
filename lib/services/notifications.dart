import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:workmanager/workmanager.dart';

import 'ai_quotes.dart';
import 'god_repository.dart';

@pragma('vm:entry-point')
void divineDailyBackgroundDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    WidgetsFlutterBinding.ensureInitialized();
    await dotenv.load(fileName: '.env');
    try {
      await Firebase.initializeApp();
    } catch (_) {
      // Firebase may already be initialized or not configured in early dev.
    }
    final prefs = await SharedPreferences.getInstance();
    final godId = prefs.getString('selected_god_id');
    if (godId != null) {
      final god = await GodRepository().loadGod(godId);
      await AiQuotesService().dailyBlessing(god, forceRefresh: true);
    }
    return true;
  });
}

class DivineNotification {
  const DivineNotification(this.id, this.hour, this.minute, this.title, this.body);

  final int id;
  final int hour;
  final int minute;
  final String title;
  final String body;
}

class NotificationService {
  static final FlutterLocalNotificationsPlugin _local =
      FlutterLocalNotificationsPlugin();

  static const List<DivineNotification> schedule = [
    DivineNotification(600, 6, 0, 'Morning Mantra', 'Begin with today\'s mantra.'),
    DivineNotification(900, 9, 0, 'Daily Story', 'A short story for faith and focus.'),
    DivineNotification(1200, 12, 0, 'Prayer Reminder', 'Pause for one peaceful minute.'),
    DivineNotification(1800, 18, 0, 'Evening Prayer', 'Return to devotion and gratitude.'),
    DivineNotification(2100, 21, 0, 'Night Peace', 'Close the day with calm blessings.'),
  ];

  Future<void> initialize() async {
    _initializeTimezone();

    const android = AndroidInitializationSettings('@drawable/ic_stat_divine');
    const ios = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    try {
      await _local.initialize(
        const InitializationSettings(android: android, iOS: ios),
      );
    } catch (_) {
      // Some OEM Android builds reject notification setup until permission is requested.
    }

    try {
      await Firebase.initializeApp();
      await FirebaseMessaging.instance.requestPermission();
    } catch (_) {
      // Firebase config files are added by the developer for each app.
    }

    try {
      await Workmanager().initialize(divineDailyBackgroundDispatcher);
    } catch (_) {
      // The app still works with local notifications and manual refresh.
    }
  }

  Future<void> enableDailyReminders({required String godName}) async {
    _initializeTimezone();
    await _requestLocalPermissions();
    await cancelDailyReminders();

    for (final item in schedule) {
      await _local.zonedSchedule(
        item.id,
        '$godName ${item.title}',
        item.body,
        _nextInstance(item.hour, item.minute),
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'divine_daily_ist',
            'Divine Daily IST Reminders',
            channelDescription: 'Five daily mantra, story, prayer, and peace reminders.',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    }

    try {
      await Workmanager().registerPeriodicTask(
        'daily-blessing-refresh',
        'dailyBlessingRefresh',
        frequency: const Duration(hours: 12),
        initialDelay: const Duration(minutes: 15),
        constraints: Constraints(networkType: NetworkType.connected),
      );
    } catch (_) {
      // Daily notifications remain scheduled even if background refresh is unavailable.
    }
  }

  Future<void> cancelDailyReminders() async {
    for (final item in schedule) {
      await _local.cancel(item.id);
    }
    try {
      await Workmanager().cancelByUniqueName('daily-blessing-refresh');
    } catch (_) {}
  }

  Future<void> showInstantBlessing({
    required String godName,
    required String line,
  }) async {
    await _local.show(
      1,
      '$godName Blessing',
      line,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'divine_daily_now',
          'Divine Daily Blessings',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
    );
  }

  Future<void> _requestLocalPermissions() async {
    await _local
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
    await _local
        .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(alert: true, badge: true, sound: true);
  }

  tz.TZDateTime _nextInstance(int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }

  void _initializeTimezone() {
    try {
      tz.initializeTimeZones();
      tz.setLocalLocation(tz.getLocation('Asia/Kolkata'));
    } catch (_) {}
  }
}
