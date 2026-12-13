import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:moodlinkd/models/calendar_event.dart';
import 'package:moodlinkd/models/notification_preferences.dart';

class NotificationService {
  final _plugin = FlutterLocalNotificationsPlugin();

  static const _journalChannel = AndroidNotificationDetails(
    'journal_reminders', 'Journal Reminders',
    channelDescription: 'Recurring reminders to write a journal entry',
    importance: Importance.high, priority: Priority.high,
  );
  static const _eventChannel = AndroidNotificationDetails(
    'event_reminders', 'Event Reminders',
    channelDescription: 'Reminders before upcoming calendar events',
    importance: Importance.high, priority: Priority.high,
  );

  Future<void> initialize() async {
    tz_data.initializeTimeZones();
    final localZone = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(localZone));

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    await _plugin.initialize(
      const InitializationSettings(android: androidInit, iOS: iosInit),
    );

    final androidImpl = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await androidImpl?.requestNotificationsPermission();
    await androidImpl?.requestExactAlarmsPermission();
  }

  // Journal reminder IDs live in the 1000-1999 range to avoid colliding with event IDs.
  Future<void> scheduleJournalReminders(NotificationPreferences prefs) async {
    for (var id = 1000; id < 2000; id++) {
      await _plugin.cancel(id);
    }

    var id = 1000;
    for (final weekday in prefs.weekdays) {
      for (final time in prefs.times) {
        await _plugin.zonedSchedule(
          id++,
          'Time to journal',
          'Take a moment to write about your day.',
          _nextInstanceOfWeekdayTime(weekday, time.hour, time.minute),
          const NotificationDetails(android: _journalChannel),
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
        );
      }
    }
  }

  tz.TZDateTime _nextInstanceOfWeekdayTime(int weekday, int hour, int minute) {
    var scheduled = tz.TZDateTime.now(tz.local);
    scheduled = tz.TZDateTime(tz.local, scheduled.year, scheduled.month, scheduled.day, hour, minute);
    while (scheduled.weekday != weekday || scheduled.isBefore(tz.TZDateTime.now(tz.local))) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }

  int _eventNotificationId(String eventId) => 2000 + (eventId.hashCode & 0x7ffffff);

  Future<void> syncEventReminders(List<CalendarEvent> events) async {
    // Clear the event-reminder ID range, then reschedule only what's enabled & still in the future.
    for (final event in events) {
      await _plugin.cancel(_eventNotificationId(event.id));
    }
    for (final event in events) {
      if (!event.reminderEnabled) continue;
      final triggerTime = event.startDate.subtract(Duration(minutes: event.reminderMinutesBefore));
      if (triggerTime.isBefore(DateTime.now())) continue;

      await _plugin.zonedSchedule(
        _eventNotificationId(event.id),
        event.title,
        'Starting in ${_leadTimeLabel(event.reminderMinutesBefore)}',
        tz.TZDateTime.from(triggerTime, tz.local),
        const NotificationDetails(android: _eventChannel),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      );
    }
  }

  String _leadTimeLabel(int minutes) => switch (minutes) {
    10 => '10 minutes',
    30 => '30 minutes',
    60 => '1 hour',
    1440 => '1 day',
    _ => '$minutes minutes',
  };
}

final notificationService = NotificationService();