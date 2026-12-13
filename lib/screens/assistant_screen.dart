import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:moodlinkd/state/calendar_store.dart';
import 'package:moodlinkd/models/mood_pattern.dart';
import 'package:moodlinkd/models/reflection_result.dart';
import 'package:moodlinkd/services/reflection_prompt_engine.dart';

class AssistantScreen extends StatelessWidget {
  const AssistantScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final entries = context.watch<CalendarStore>().allJournalEntries;
    final pattern = computeMoodPattern(entries);
    final result = generateReflection(pattern);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _ReflectionCard(
          title: '✨ AI Reflection (beta)',
          subtitle: result.source == ReflectionSource.personalized
              ? 'Based on your recent mood entries'
              : (result.reason ?? 'General prompt'),
          promptText: result.promptText,
          accentColor: result.source == ReflectionSource.abstained
              ? Colors.orange
              : Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(height: 16),
        _ReflectionCard(
          title: '📝 General Prompt',
          subtitle: 'Same for everyone, not based on your data',
          promptText: fixedReflectionPrompt,
          accentColor: Colors.grey,
        ),
        const SizedBox(height: 24),
        Text(
          "This feature offers generic reflection prompts based on mood "
          "patterns you've logged. It is not a diagnostic tool and does "
          "not provide medical or mental health advice. If you're "
          "struggling, please reach out to a mental health professional "
          "or someone you trust.",
          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey),
        ),
      ],
    );
  }
}

class _ReflectionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String promptText;
  final Color accentColor;

  const _ReflectionCard({
    required this.title,
    required this.subtitle,
    required this.promptText,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(
        side: BorderSide(color: accentColor, width: 1.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 12),
            Text(promptText, style: Theme.of(context).textTheme.bodyLarge),
          ],
        ),
      ),
    );
  }
}
