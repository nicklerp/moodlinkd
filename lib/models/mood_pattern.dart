import 'package:moodlinkd/models/journal_entry.dart';

class MoodPattern {
  final int entryCount;
  final double averageScore;
  final String trend; // 'improving' | 'stable' | 'declining'
  final int currentStreak;
  final JournalMood? streakMood;

  const MoodPattern({
    required this.entryCount,
    required this.averageScore,
    required this.trend,
    required this.currentStreak,
    required this.streakMood,
  });
}

// Only ever reads entry.mood and entry.date — never entry.title/entry.content.
// That's the structural privacy guarantee: this function cannot leak journal text.
MoodPattern computeMoodPattern(
  List<JournalEntry> allEntries, {
  int lookbackDays = 14,
}) {
  final cutoff = DateTime.now().subtract(Duration(days: lookbackDays));
  final window = allEntries.where((e) => !e.date.isBefore(cutoff)).toList()
    ..sort((a, b) => a.date.compareTo(b.date)); // chronological ascending

  if (window.isEmpty) {
    return const MoodPattern(
      entryCount: 0,
      averageScore: 0.5,
      trend: 'stable',
      currentStreak: 0,
      streakMood: null,
    );
  }

  final scores = window.map((e) => moodScore(e.mood)).toList();
  final average = scores.reduce((a, b) => a + b) / scores.length;

  var trend = 'stable';
  if (window.length >= 4) {
    final mid = window.length ~/ 2;
    final firstHalf = scores.sublist(0, mid).reduce((a, b) => a + b) / mid;
    final secondHalf =
        scores.sublist(mid).reduce((a, b) => a + b) / (scores.length - mid);
    final delta = secondHalf - firstHalf;
    if (delta > 0.15) trend = 'improving';
    if (delta < -0.15) trend = 'declining';
  }

  final mostRecentFirst = window.reversed.toList();
  var streak = 1;
  for (var i = 1; i < mostRecentFirst.length; i++) {
    if (mostRecentFirst[i].mood == mostRecentFirst[0].mood) {
      streak++;
    } else {
      break;
    }
  }

  return MoodPattern(
    entryCount: window.length,
    averageScore: average,
    trend: trend,
    currentStreak: streak,
    streakMood: mostRecentFirst.first.mood,
  );
}
