import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:moodlinkd/models/notification_preferences.dart';

class NotificationPreferencesStore extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  String? _uid;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _sub;
  NotificationPreferences _prefs = NotificationPreferences.empty();

  NotificationPreferences get prefs => _prefs;

  void attachUser(String? uid) {
    if (_uid == uid) return;
    _uid = uid;
    _sub?.cancel();
    _prefs = NotificationPreferences.empty();

    if (uid == null) {
      notifyListeners();
      return;
    }

    _sub = _db
        .collection('users')
        .doc(uid)
        .collection('settings')
        .doc('notificationPreferences')
        .snapshots()
        .listen((doc) {
      _prefs = doc.exists ? NotificationPreferences.fromDoc(doc) : NotificationPreferences.empty();
      notifyListeners();
    });
  }

  Future<void> save(NotificationPreferences prefs) async {
    if (_uid == null) return;
    await _db
        .collection('users')
        .doc(_uid)
        .collection('settings')
        .doc('notificationPreferences')
        .set(prefs.toMap());
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}