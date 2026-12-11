import 'package:flutter/material.dart';
import 'package:moodlinkd/models/journal_entry.dart';
import 'package:moodlinkd/models/calendar_event.dart';

class CalendarStore extends ChangeNotifier {
  Map<DateTime, List<CalendarEvent>> _events = {};
  Map<DateTime, List<JournalEntry>> _journalEntries = {};
}