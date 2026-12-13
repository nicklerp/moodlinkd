import 'package:cloud_firestore/cloud_firestore.dart';

class ReminderTime {
  final int hour;
  final int minute;
  const ReminderTime({required this.hour, required this.minute});

  Map<String, dynamic> toMap() => {'hour': hour, 'minute': minute};
  factory ReminderTime.fromMap(Map<String, dynamic> map) =>
      ReminderTime(hour: map['hour'] as int, minute: map['minute'] as int);
}

class NotificationPreferences {
  final Set<int> weekdays;
  final List<ReminderTime> times;

  const NotificationPreferences({required this.weekdays, required this.times});

  factory NotificationPreferences.empty() =>
      const NotificationPreferences(weekdays: {}, times: []);

  Map<String, dynamic> toMap() => {
    'weekdays': weekdays.toList(),
    'times': times.map((t) => t.toMap()).toList(),
  };

  factory NotificationPreferences.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return NotificationPreferences(
      weekdays: (data['weekdays'] as List).map((e) => e as int).toSet(),
      times: (data['times'] as List)
          .map((e) => ReminderTime.fromMap(e as Map<String, dynamic>))
          .toList(),
    );
  }
}