import 'package:flutter/material.dart';
import 'package:moodlinkd/models/journal_entry.dart';

Future<JournalEntry?> showJournalForm(
  BuildContext context, {
  DateTime? initialDate,
}) {
  final titleController = TextEditingController();
  final contentController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  DateTime selectedDate = initialDate ?? DateTime.now();
  JournalMood selectedMood = JournalMood.neutral;

  return showModalBottomSheet<JournalEntry>(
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
                    Text('Create Journal Entry', style: Theme.of(context).textTheme.headlineSmall),
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: titleController,
                      decoration: const InputDecoration(labelText: 'Title', border: OutlineInputBorder()),
                      validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter a title' : null,
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      icon: const Icon(Icons.calendar_today),
                      label: Text(MaterialLocalizations.of(context).formatMediumDate(selectedDate)),
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: context, initialDate: selectedDate,
                          firstDate: DateTime(1900), lastDate: DateTime(2100),
                        );
                        if (picked != null) updateForm(() => selectedDate = picked);
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: contentController,
                      maxLines: 5,
                      decoration: const InputDecoration(
                        labelText: 'Journal', hintText: 'Write about your day...',
                        border: OutlineInputBorder(), alignLabelWithHint: true,
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty) ? 'Please write an entry' : null,
                    ),
                    const SizedBox(height: 20),
                    const Text('How are you feeling?'),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: JournalMood.values.map((mood) {
                        return ChoiceChip(
                          label: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [Icon(moodIcon(mood), size: 32), Text(moodLabel(mood))],
                          ),
                          selected: selectedMood == mood,
                          onSelected: (_) => updateForm(() => selectedMood = mood),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                        const SizedBox(width: 12),
                        FilledButton(
                          onPressed: () {
                            if (!formKey.currentState!.validate()) return;
                            Navigator.pop(context, JournalEntry(
                              id: '', // ignored by toMap(); Firestore assigns the real id on .add()
                              title: titleController.text.trim(),
                              content: contentController.text.trim(),
                              date: selectedDate,
                              mood: selectedMood,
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