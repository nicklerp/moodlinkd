import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
enum JournalMood {
  sad,
  neutral,
  happy,
}

// A simple data model for journal entries.
class JournalEntry {
  final String id;
  final String title;
  final String content;
  final DateTime date;
  final JournalMood mood;

  const JournalEntry({
    required this.id,
    required this.title,
    required this.content,
    required this.date,
    required this.mood,
  });

  Map<String, dynamic> toMap() => {
    'title': title,
    'content': content,
    'date': Timestamp.fromDate(date),
    'mood': mood.name,
  };

  factory JournalEntry.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return JournalEntry(
      id: doc.id,
      title: data['title'],
      content: data['content'],
      date: (data['date'] as Timestamp).toDate(),
      mood: JournalMood.values.firstWhere((e) => e.name == data['mood']),
    );
  }
}

// The moods a user can assign to a journal entry.

IconData moodIcon(JournalMood mood) {
  switch (mood) {
    case JournalMood.sad:
      return Icons.sentiment_dissatisfied_outlined;
    case JournalMood.neutral:
      return Icons.sentiment_neutral_outlined;
    case JournalMood.happy:
      return Icons.sentiment_satisfied_alt_outlined;
  }
}

String moodLabel(JournalMood mood) {
  switch (mood) {
    case JournalMood.sad:
      return 'Sad';
    case JournalMood.neutral:
      return 'Neutral';
    case JournalMood.happy:
      return 'Happy';
  }
}

double moodScore(JournalMood mood) {
  switch (mood) {
    case JournalMood.sad:
      return 0.0;
    case JournalMood.neutral:
      return 0.5;
    case JournalMood.happy:
      return 1.0;
  }
}

String emojiForMoodScore(double score) {
  if (score < 1 / 3) return '😢';
  if (score < 2 / 3) return '😐';
  return '🙂';
}
