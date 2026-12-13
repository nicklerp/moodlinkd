import 'package:cloud_firestore/cloud_firestore.dart';
class CalendarEvent {
  final String id;
  final String title;
  final DateTime startDate;
  final DateTime endDate;
  final String description;
  final bool reminderEnabled;
  final int reminderMinutesBefore;

  CalendarEvent({
    required this.id,
    required this.title,
    required this.startDate,
    required this.endDate,
    required this.description,
    this.reminderEnabled = false,
    this.reminderMinutesBefore = 30,
  });

  Map<String, dynamic> toMap() => {
    'title': title,
    'startDate': Timestamp.fromDate(startDate),
    'endDate': Timestamp.fromDate(endDate),
    'description': description,
    'reminderEnabled': reminderEnabled,
    'reminderMinutesBefore': reminderMinutesBefore,
  };

  factory CalendarEvent.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return CalendarEvent(
      id: doc.id,
      title: data['title'],
      startDate: (data['startDate'] as Timestamp).toDate(),
      endDate: (data['endDate'] as Timestamp).toDate(),
      description: data['description'],
      reminderEnabled: data['reminderEnabled'] as bool? ?? false,
      reminderMinutesBefore: data['reminderMinutesBefore'] as int? ?? 30,
    );
  }
}