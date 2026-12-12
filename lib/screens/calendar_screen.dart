import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:moodlinkd/state/calendar_store.dart';
import 'package:moodlinkd/models/calendar_event.dart';
import 'package:moodlinkd/models/journal_entry.dart';
import 'package:moodlinkd/widgets/event_form.dart';
import 'package:moodlinkd/widgets/journal_form.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();
  CalendarFormat _format = CalendarFormat.month;


  @override
  Widget build(BuildContext context) {
    final store = context.watch<CalendarStore>();


    if(store.isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }
    if(store.error != null) {
      return Center(child: Text(store.error!));
    }

    final events = store.eventsFor(_selectedDay);
    final journalEntries = store.journalEntriesFor(_selectedDay);

    return Scaffold(
      body: Column(
        children: [
        TableCalendar(
          firstDay: DateTime.utc(2020, 1, 1),
          lastDay: DateTime.utc(2035, 12, 31),
          focusedDay: _focusedDay,
          calendarFormat: _format,
          selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
          eventLoader: (day) => [
            ...store.eventsFor(day),
            ...store.journalEntriesFor(day),
          ],
          onDaySelected: (selected, focused) {
            setState(() {
              _selectedDay = selected;
              _focusedDay = focused;
            });
          },
          onPageChanged: (focused) {
            _focusedDay = focused;
          },
          onFormatChanged: (format) {
            setState(() => _format = format);
          },
          calendarBuilders: CalendarBuilders(
            markerBuilder: (context, day, items) {
              if (items.isEmpty) return null;
              final hasEvent = items.whereType<CalendarEvent>().isNotEmpty;
              final hasJournal = items.whereType<JournalEntry>().isNotEmpty;
              return Positioned(
                bottom: 1,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (hasEvent) _dot(Colors.teal),
                    if (hasJournal) _dot(Colors.amber),
                  ],
                ),
              );
          },
        ),
      ),
      const Divider(height: 1),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Events', style: Theme.of(context).textTheme.titleLarge),
            PopupMenuButton<String>(
              icon: const Icon(Icons.add),
              onSelected: (value) {
                if (value == 'event') {
                  _createEvent(context);
                } else {
                  _createJournalEntry(context);
                }
              },
              itemBuilder: (context) => const [
                PopupMenuItem(value: 'event', child: Text('New Event')),
                PopupMenuItem(value: 'journal', child: Text('New Journal Entry')),
              ],
            )
          ]
        )
        ),
        Expanded(
          child: (events.isEmpty && journalEntries.isEmpty)
          ? const Center(child: Text('Nothing for this day yet.'))
          : ListView(
            children: [
              for( final e in events)
                Dismissible(
                  key: ValueKey('event-${e.id}'),
                  direction: DismissDirection.endToStart,
                  onDismissed: (_) => store.deleteEvent(e.id),
                  child: ListTile(
                    leading: const Icon(Icons.event, color: Colors.teal),
                    title: Text(e.title),
                    subtitle: Text(e.description),
                  ),
                ),
              for (final j in journalEntries)
                Dismissible(
                  key: ValueKey('journal-${j.id}'),
                  direction: DismissDirection.endToStart,
                  onDismissed: (_) => store.deleteJournalEntry(j.id),
                  child: ListTile(
                    leading: const Icon(Icons.book, color: Colors.amber),
                    title: Text(j.title),
                    subtitle: Text(j.content),
                  ),
                ),
            ],
          )
        )
        ],
    )
    );
  }

  Widget _dot(Color color) => Container(
    margin: const EdgeInsets.symmetric(horizontal: 1),
    width: 6,
    height: 6,
    decoration: BoxDecoration(
      color: color,
      shape: BoxShape.circle,
    ),
  );

  Future<void> _createEvent(BuildContext context) async {
    final store = context.read<CalendarStore>();
    final newEvent = await showEventForm(context, initialDate: _selectedDay);
    if (newEvent != null) {
      await store.addEvent(newEvent);
    }
  }

  Future<void> _createJournalEntry(BuildContext context) async {
  final store = context.read<CalendarStore>();
  final entry = await showJournalForm(context, initialDate: _selectedDay);
  if (entry != null) {
    await store.addJournalEntry(entry);
  }
}
}