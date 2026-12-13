import 'package:flutter/material.dart';
import 'package:moodlinkd/models/calendar_event.dart';

Future<CalendarEvent?> showEventForm(
  BuildContext context, {
  DateTime? initialDate,
}) {
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();
  final formKey = GlobalKey<FormState>();
  DateTime startDate = initialDate ?? DateTime.now();
  DateTime endDate = initialDate ?? DateTime.now();
  TimeOfDay startTime = TimeOfDay.now();
  TimeOfDay endTime = TimeOfDay.now();
  bool reminderEnabled = false;
  int reminderMinutesBefore = 30;

  return showModalBottomSheet<CalendarEvent>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheetContext) {
      return StatefulBuilder(
        builder: (context, updateForm) {
          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.viewInsetsOf(context).bottom +
                  MediaQuery.viewPaddingOf(context).bottom,
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Create Event', style: Theme.of(context).textTheme.headlineSmall),
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: titleController,
                      decoration: const InputDecoration(labelText: 'Event Name', border: OutlineInputBorder()),
                      validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter a name' : null,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            icon: const Icon(Icons.calendar_today),
                            label: Text('Start: ${MaterialLocalizations.of(context).formatMediumDate(startDate)}'),
                            onPressed: () async {
                              final picked = await showDatePicker(
                                context: context, initialDate: startDate,
                                firstDate: DateTime(1900), lastDate: DateTime(2100),
                              );
                              if (picked != null) updateForm(() => startDate = picked);
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton.icon(
                          icon: const Icon(Icons.access_time),
                          label: Text(startTime.format(context)),
                          onPressed: () async {
                            final picked = await showTimePicker(
                              context: context, initialTime: startTime,
                            );
                            if (picked != null) updateForm(() => startTime = picked);
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            icon: const Icon(Icons.calendar_today),
                            label: Text('End: ${MaterialLocalizations.of(context).formatMediumDate(endDate)}'),
                            onPressed: () async {
                              final picked = await showDatePicker(
                                context: context, initialDate: endDate,
                                firstDate: startDate, lastDate: DateTime(2100),
                              );
                              if (picked != null) updateForm(() => endDate = picked);
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton.icon(
                          icon: const Icon(Icons.access_time),
                          label: Text(endTime.format(context)),
                          onPressed: () async {
                            final picked = await showTimePicker(
                              context: context, initialTime: endTime,
                            );
                            if (picked != null) updateForm(() => endTime = picked);
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: descriptionController,
                      maxLines: 4,
                      decoration: const InputDecoration(labelText: 'Description', border: OutlineInputBorder(), alignLabelWithHint: true),
                    ),
                    const SizedBox(height: 24),
                    CheckboxListTile(
                      value: reminderEnabled,
                      title: const Text('Remind me before this event'),
                      onChanged: (v) => updateForm(() => reminderEnabled = v ?? false),
                    ),
                    if (reminderEnabled)
                      DropdownButtonFormField<int>(
                        initialValue: reminderMinutesBefore,
                        decoration: const InputDecoration(labelText: 'Remind me'),
                        items: const [
                          DropdownMenuItem(value: 10, child: Text('10 minutes before')),
                          DropdownMenuItem(value: 30, child: Text('30 minutes before')),
                          DropdownMenuItem(value: 60, child: Text('1 hour before')),
                          DropdownMenuItem(value: 1440, child: Text('1 day before')),
                        ],
                        onChanged: (v) => updateForm(() => reminderMinutesBefore = v ?? 30),
                      ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                        const SizedBox(width: 12),
                        FilledButton(
                          onPressed: () {
                            if (!formKey.currentState!.validate()) return;
                            final combinedStart = DateTime(
                              startDate.year, startDate.month, startDate.day,
                              startTime.hour, startTime.minute,
                            );
                            final combinedEnd = DateTime(
                              endDate.year, endDate.month, endDate.day,
                              endTime.hour, endTime.minute,
                            );
                            Navigator.pop(context, CalendarEvent(
                              id: '', // ignored by toMap(); Firestore assigns the real id on .add()
                              title: titleController.text.trim(),
                              startDate: combinedStart,
                              endDate: combinedEnd,
                              description: descriptionController.text.trim(),
                              reminderEnabled: reminderEnabled,
                              reminderMinutesBefore: reminderMinutesBefore,
                            ));
                          },
                          child: const Text('Save'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    },
  );
}