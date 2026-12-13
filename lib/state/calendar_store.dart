import 'package:flutter/material.dart';
import 'package:moodlinkd/models/journal_entry.dart';
import 'package:moodlinkd/models/calendar_event.dart';
import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

DateTime _normalize(DateTime d) => DateTime(d.year, d.month, d.day);

class CalendarStore extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  String? _uid;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _eventsSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _journalSub;

  Map<DateTime, List<CalendarEvent>> _events = {};
  Map<DateTime, List<JournalEntry>> _journalEntries = {};

  bool _isLoading = false;
  String? _error;

  bool get isLoading => _isLoading;
  String? get error => _error;

  List<CalendarEvent> eventsFor(DateTime date) => _events[_normalize(date)] ?? const [];
  List<JournalEntry> journalEntriesFor(DateTime date) => _journalEntries[_normalize(date)] ?? const [];

  void attachUser(String? uid) {
    if (_uid == uid) return;

    _uid = uid;
    _eventsSub?.cancel();
    _journalSub?.cancel();
    _events = {};
    _journalEntries = {};
    _error = null;

    if (uid == null) {
      _isLoading = false;
      notifyListeners();
      return;
    }

    _isLoading = true;
    notifyListeners();

    final userDoc = _db.collection('users').doc(uid);

    _eventsSub = userDoc.collection('events').snapshots().listen(
      (snapshot) {
        final map = <DateTime, List<CalendarEvent>>{};
        for (final doc in snapshot.docs) {
          final event = CalendarEvent.fromDoc(doc);
          final key = _normalize(event.startDate);
          map.putIfAbsent(key, () => []).add(event);
        }
        _events = map;
        _isLoading = false;
        notifyListeners();
      },
      onError: (e) {
        _error = 'Failed to load events: $e';
        _isLoading = false;
        notifyListeners();
      },
    );

    _journalSub = userDoc.collection('journalEntries').snapshots().listen(
      (snapshot) {
        final map = <DateTime, List<JournalEntry>>{};
        for (final doc in snapshot.docs) {
          final entry = JournalEntry.fromDoc(doc);
          final key = _normalize(entry.date);
          map.putIfAbsent(key, () => []).add(entry);
        }
        _journalEntries = map;
        notifyListeners();
      },
      onError: (e) {
        _error = 'Failed to load journal entries: $e';
        notifyListeners();
      },
    );
  }

  Future<void> addEvent(CalendarEvent event) async {
    if (_uid == null) return;
    await _db
        .collection('users')
        .doc(_uid)
        .collection('events')
        .add(event.toMap());
  }

  Future<void> deleteEvent(String id) async {
    if (_uid == null) return;
    await _db
        .collection('users')
        .doc(_uid)
        .collection('events')
        .doc(id)
        .delete();
  }

  Future<void> addJournalEntry(JournalEntry entry) async {
    if (_uid == null) return;
    await _db
        .collection('users')
        .doc(_uid)
        .collection('journalEntries')
        .add(entry.toMap());
  }

  Future<void> deleteJournalEntry(String id) async {
    if (_uid == null) return;
    await _db
        .collection('users')
        .doc(_uid)
        .collection('journalEntries')
        .doc(id)
        .delete();
  }

  List<JournalEntry> get allJournalEntries {
    final all = _journalEntries.values.expand((e) => e).toList();
    all.sort((a, b) => b.date.compareTo(a.date));
    return all;
  }

  List<CalendarEvent> get allEvents {
  final all = _events.values.expand((e) => e).toList();
  all.sort((a, b) => a.startDate.compareTo(b.startDate));
  return all;
}

  @override
  void dispose() {
    _eventsSub?.cancel();
    _journalSub?.cancel();
    super.dispose();
  }
}