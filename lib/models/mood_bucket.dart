import 'package:moodlinkd/models/journal_entry.dart';


enum MoodBucketGranularity { day, week, month }
enum MoodRange { week, month, threeMonths, sixMonths, year, fiveYears, lifetime }

MoodBucketGranularity granularityFor(MoodRange range) => switch (range) {
  MoodRange.week => MoodBucketGranularity.day,
  MoodRange.month => MoodBucketGranularity.day,
  MoodRange.threeMonths => MoodBucketGranularity.week,
  MoodRange.sixMonths => MoodBucketGranularity.week,
  MoodRange.year => MoodBucketGranularity.month,
  MoodRange.fiveYears => MoodBucketGranularity.month,
  MoodRange.lifetime => MoodBucketGranularity.month,
};

class MoodPoint {
  final DateTime bucketStart;
  final double averageScore;
  final int entryCount;

  MoodPoint({
    required this.bucketStart,
    required this.averageScore,
    required this.entryCount,
  });
}

DateTime _bucketStart(DateTime date, MoodBucketGranularity granularity) {
  final dayOnly = DateTime(date.year, date.month, date.day);
  switch (granularity) {
    case MoodBucketGranularity.day:
      return dayOnly;
    case MoodBucketGranularity.week:
      // Normalize to the Monday of that week.
      return dayOnly.subtract(Duration(days: dayOnly.weekday - 1));
    case MoodBucketGranularity.month:
      return DateTime(date.year, date.month, 1);
  }
}

List<MoodPoint> bucketEntries(
  List<JournalEntry> entries,
  MoodBucketGranularity granularity,
) {
  final buckets = <DateTime, List<JournalEntry>>{};
  for (final e in entries) {
    final key = _bucketStart(e.date, granularity);
    buckets.putIfAbsent(key, () => []).add(e);
  }

  final points = buckets.entries.map((kv) {
    final scores = kv.value.map((e) => moodScore(e.mood));
    final avg = scores.reduce((a, b) => a + b) / kv.value.length;
    return MoodPoint(
      bucketStart: kv.key,
      averageScore: avg,
      entryCount: kv.value.length,
    );
  }).toList();

  points.sort((a, b) => a.bucketStart.compareTo(b.bucketStart));
  return points;
}

String moodRangeLabel(MoodRange r) => switch (r) {
  MoodRange.week => '1W',
  MoodRange.month => '1M',
  MoodRange.threeMonths => '3M',
  MoodRange.sixMonths => '6M',
  MoodRange.year => '1Y',
  MoodRange.fiveYears => '5Y',
  MoodRange.lifetime => 'All',
};

DateTime? moodRangeStart(MoodRange r, DateTime now) {
  switch (r) {
    case MoodRange.week: return now.subtract(const Duration(days: 7));
    case MoodRange.month: return _subtractMonths(now, 1);
    case MoodRange.threeMonths: return _subtractMonths(now, 3);
    case MoodRange.sixMonths: return _subtractMonths(now, 6);
    case MoodRange.year: return _subtractMonths(now, 12);
    case MoodRange.fiveYears: return _subtractMonths(now, 60);
    case MoodRange.lifetime: return null; // no lower bound = all data
  }
}

DateTime _subtractMonths(DateTime from, int months) {
  final totalMonths = from.month - 1 - months;
  final year = from.year + totalMonths ~/ 12;
  var month = totalMonths % 12;
  if (month < 0) { month += 12; }
  return DateTime(year, month + 1, from.day);
}