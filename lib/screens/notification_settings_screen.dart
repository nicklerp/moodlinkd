import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:moodlinkd/models/notification_preferences.dart';
import 'package:moodlinkd/state/notification_preferences_store.dart';
class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});
  @override
  State<NotificationSettingsScreen> createState() => _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState extends State<NotificationSettingsScreen> {
  late Set<int> _weekdays;
  late List<ReminderTime> _times;

  static const _weekdayLabels = {1: 'Mon', 2: 'Tue', 3: 'Wed', 4: 'Thu', 5: 'Fri', 6: 'Sat', 7: 'Sun'};

  @override
  void initState() {
    super.initState();
    final prefs = context.read<NotificationPreferencesStore>().prefs;
    _weekdays = Set.of(prefs.weekdays);
    _times = List.of(prefs.times);
  }

  Future<void> _addTime() async {
    final picked = await showTimePicker(context: context, initialTime: TimeOfDay.now());
    if (picked != null) {
      setState(() => _times.add(ReminderTime(hour: picked.hour, minute: picked.minute)));
    }
  }

  Future<void> _save() async {
    await context.read<NotificationPreferencesStore>().save(
      NotificationPreferences(weekdays: _weekdays, times: _times),
    );
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Reminder schedule saved')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Journal Reminders')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Remind me on', style: Theme.of(context).textTheme.titleMedium),
          Wrap(
            spacing: 8,
            children: _weekdayLabels.entries.map((e) {
              return FilterChip(
                label: Text(e.value),
                selected: _weekdays.contains(e.key),
                onSelected: (sel) => setState(() {
                  sel ? _weekdays.add(e.key) : _weekdays.remove(e.key);
                }),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('At these times', style: Theme.of(context).textTheme.titleMedium),
              IconButton(icon: const Icon(Icons.add), onPressed: _addTime),
            ],
          ),
          for (final t in _times)
            ListTile(
              title: Text(TimeOfDay(hour: t.hour, minute: t.minute).format(context)),
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline),
                onPressed: () => setState(() => _times.remove(t)),
              ),
            ),
          const SizedBox(height: 24),
          FilledButton(onPressed: _save, child: const Text('Save')),
        ],
      ),
    );
  }
}