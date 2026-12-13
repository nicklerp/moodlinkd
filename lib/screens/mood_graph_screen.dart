import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:moodlinkd/state/calendar_store.dart';
import 'package:moodlinkd/models/journal_entry.dart';
import 'package:moodlinkd/models/mood_bucket.dart';

class MoodGraphScreen extends StatefulWidget {
  const MoodGraphScreen({super.key});

  @override
  State<MoodGraphScreen> createState() => _MoodGraphScreenState();
}

class _MoodGraphScreenState extends State<MoodGraphScreen> {
  MoodRange _range = MoodRange.month;

  @override
  Widget build(BuildContext context) {
    final allEntries = context.watch<CalendarStore>().allJournalEntries;

    final start = moodRangeStart(_range, DateTime.now());
    final filtered = allEntries
        .where((e) => start == null || !e.date.isBefore(start))
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date)); // chronological for the chart

    final average = filtered.isEmpty
        ? null
        : filtered.map((e) => moodScore(e.mood)).reduce((a, b) => a + b) / filtered.length;

    final granularity = granularityFor(_range);
    final points = bucketEntries(filtered, granularity);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            children: MoodRange.values.map((r) {
              return ChoiceChip(
                label: Text(moodRangeLabel(r)),
                selected: _range == r,
                onSelected: (_) => setState(() => _range = r),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          if (average != null)
            Center(
              child: Column(
                children: [
                  Text(_emojiForScore(average), style: const TextStyle(fontSize: 48)),
                  Text(
                    'Average mood (${moodRangeLabel(_range)})',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          const SizedBox(height: 16),
          Expanded(
            child: points.isEmpty
                ? const Center(child: Text('No journal entries in this range yet.'))
                : _MoodLineChart(points: points, granularity: granularity),
          ),
        ],
      ),
    );
  }

  String _emojiForScore(double score) {
    if (score < 0.25) return '😢';
    if (score < 0.75) return '😐';
    return '🙂';
  }
}

class _MoodLineChart extends StatelessWidget {
  final List<MoodPoint> points;
  final MoodBucketGranularity granularity;
  const _MoodLineChart({required this.points, required this.granularity});

  @override
  Widget build(BuildContext context) {
    final minX = points.first.bucketStart.millisecondsSinceEpoch.toDouble();
    final maxXRaw = points.last.bucketStart.millisecondsSinceEpoch.toDouble();
    final maxX = maxXRaw == minX ? minX + 1 : maxXRaw;

    final spots = points
        .map((p) => FlSpot(p.bucketStart.millisecondsSinceEpoch.toDouble(), p.averageScore))
        .toList();

    return LineChart(
      LineChartData(
        minY: 0,
        maxY: 1,
        minX: minX,
        maxX: maxX,
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipItems: (spots) => spots.map((s) {
              final point = points[s.spotIndex];
              final label = _bucketLabel(point.bucketStart);
              return LineTooltipItem(
                '$label\n${point.entryCount} ${point.entryCount == 1 ? 'entry' : 'entries'} averaged',
                const TextStyle(color: Colors.white),
              );
            }).toList(),
          ),
        ),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 36,
              interval: 0.5,
              getTitlesWidget: (value, meta) {
                final emoji = value == 0 ? '😢' : (value == 0.5 ? '😐' : (value == 1 ? '🙂' : ''));
                return Text(emoji, style: const TextStyle(fontSize: 18));
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              getTitlesWidget: (value, meta) {
                final date = DateTime.fromMillisecondsSinceEpoch(value.toInt());
                return Text(_bucketLabel(date), style: const TextStyle(fontSize: 10));
              },
            ),
          ),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: false,
            color: Theme.of(context).colorScheme.primary,
            barWidth: 2,
            dotData: FlDotData(
              show: true,
              getDotPainter: (spot, percent, bar, index) =>
                  _EmojiDotPainter(score: points[index].averageScore),
            ),
          ),
        ],
      ),
    );
  }

  String _bucketLabel(DateTime d) => switch (granularity) {
    MoodBucketGranularity.day => '${d.month}/${d.day}',
    MoodBucketGranularity.week => 'Wk ${d.month}/${d.day}',
    MoodBucketGranularity.month => '${d.month}/${d.year % 100}',
  };
}

class _EmojiDotPainter extends FlDotPainter {
  final double score;
  _EmojiDotPainter({required this.score});

  @override
  void draw(Canvas canvas, FlSpot spot, Offset offsetInCanvas) {
    final painter = TextPainter(
      text: TextSpan(text: emojiForMoodScore(score), style: const TextStyle(fontSize: 16)),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, offsetInCanvas - Offset(painter.width / 2, painter.height / 2));
  }

  @override
  Size getSize(FlSpot spot) => const Size(16, 16);

  @override
  Color get mainColor => Colors.transparent;

  @override
  List<Object?> get props => [score];

  @override
  FlDotPainter lerp(FlDotPainter a, FlDotPainter b, double t) => this;
}
