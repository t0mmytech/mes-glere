import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;

class NotificationService {
  static final NotificationService _instance = NotificationService._();
  factory NotificationService() => _instance;
  NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const _periodChannelId = 'period_reminder';
  static const _dailyLogChannelId = 'daily_log';
  static const _pillChannelId = 'pill_reminder';
  static const _fertilityChannelId = 'fertility_alert';

  Future<void> initialize() async {
    tz_data.initializeTimeZones();

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _plugin.initialize(settings);
  }

  Future<void> requestPermission() async {
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  /// Schedule a period reminder
  Future<void> schedulePeriodReminder({
    required DateTime nextPeriodDate,
    required int daysBefore,
  }) async {
    await _cancelByChannel(_periodChannelId);

    final reminderDate =
        nextPeriodDate.subtract(Duration(days: daysBefore));

    if (reminderDate.isBefore(DateTime.now())) return;

    await _plugin.zonedSchedule(
      100,
      'Rappel - Règles bientôt',
      'Vos règles sont prévues dans $daysBefore jours',
      tz.TZDateTime.from(reminderDate, tz.local),
      NotificationDetails(
        android: AndroidNotificationDetails(
          _periodChannelId,
          'Rappel des règles',
          channelDescription: 'Notifications de rappel avant les règles',
          importance: Importance.high,
          priority: Priority.high,
          color: const Color(0xFFF8A4B8),
        ),
        iOS: const DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  /// Schedule daily log reminder
  Future<void> scheduleDailyLogReminder({
    required int hour,
    required int minute,
  }) async {
    await _cancelByChannel(_dailyLogChannelId);

    await _plugin.zonedSchedule(
      200,
      'Saisie quotidienne',
      'N\'oubliez pas de saisir vos symptômes du jour',
      _nextInstanceOfTime(hour, minute),
      NotificationDetails(
        android: AndroidNotificationDetails(
          _dailyLogChannelId,
          'Saisie quotidienne',
          channelDescription: 'Rappel de saisie quotidienne',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
          color: const Color(0xFFCDB4DB),
        ),
        iOS: const DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  /// Schedule pill/medication reminder
  Future<void> schedulePillReminder({
    required int id,
    required String name,
    required int hour,
    required int minute,
    required List<int> daysOfWeek,
  }) async {
    await _plugin.cancel(300 + id);

    for (final day in daysOfWeek) {
      await _plugin.zonedSchedule(
        300 + id * 10 + day,
        'Rappel - $name',
        'N\'oubliez pas de prendre $name',
        _nextInstanceOfDayAndTime(day, hour, minute),
        NotificationDetails(
          android: AndroidNotificationDetails(
            _pillChannelId,
            'Rappel médicament',
            channelDescription: 'Rappels de prise de médicaments',
            importance: Importance.high,
            priority: Priority.high,
            color: const Color(0xFFFFD6A5),
          ),
          iOS: const DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
      );
    }
  }

  /// Schedule fertility window alert
  Future<void> scheduleFertilityAlert({
    required DateTime fertileWindowStart,
  }) async {
    await _cancelByChannel(_fertilityChannelId);

    if (fertileWindowStart.isBefore(DateTime.now())) return;

    await _plugin.zonedSchedule(
      400,
      'Fenêtre de fertilité',
      'Votre période fertile commence aujourd\'hui',
      tz.TZDateTime.from(fertileWindowStart, tz.local),
      NotificationDetails(
        android: AndroidNotificationDetails(
          _fertilityChannelId,
          'Alerte fertilité',
          channelDescription: 'Notifications de fenêtre de fertilité',
          importance: Importance.high,
          priority: Priority.high,
          color: const Color(0xFF7BC67E),
        ),
        iOS: const DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  /// Cancel all notifications
  Future<void> cancelAll() async {
    await _plugin.cancelAll();
  }

  Future<void> _cancelByChannel(String channelId) async {
    // Cancel known IDs for the channel
    final baseIds = {
      _periodChannelId: [100],
      _dailyLogChannelId: [200],
      _fertilityChannelId: [400],
    };
    final ids = baseIds[channelId];
    if (ids != null) {
      for (final id in ids) {
        await _plugin.cancel(id);
      }
    }
  }

  tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }
    return scheduledDate;
  }

  tz.TZDateTime _nextInstanceOfDayAndTime(int day, int hour, int minute) {
    var scheduledDate = _nextInstanceOfTime(hour, minute);
    while (scheduledDate.weekday != day) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }
    return scheduledDate;
  }
}

// Color class needed for Android notification color
class Color {
  final int value;
  const Color(this.value);
}
