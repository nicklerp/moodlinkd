import 'package:moodlinkd/models/journal_entry.dart';
import 'package:moodlinkd/models/mood_pattern.dart';
import 'package:moodlinkd/models/reflection_result.dart';

const fixedReflectionPrompt =
    "What's one moment from today you'd like to remember?";

const _minEntriesForPersonalization = 3;
const _concerningStreakLength = 5;

ReflectionResult generateReflection(MoodPattern pattern) {
  if (pattern.entryCount < _minEntriesForPersonalization) {
    return const ReflectionResult(
      promptText: fixedReflectionPrompt,
      source: ReflectionSource.abstained,
      reason: 'Not enough journal entries yet to detect a pattern.',
    );
  }

  if (pattern.currentStreak >= _concerningStreakLength &&
      pattern.streakMood == JournalMood.sad) {
    return const ReflectionResult(
      promptText:
          "It looks like things have been tough for a while. Consider "
          "reaching out to someone you trust, or a mental health "
          "professional, if you'd like extra support.",
      source: ReflectionSource.abstained,
      reason: 'Sustained low-mood streak detected; declined to generate '
          'a casual reflective prompt.',
    );
  }

  switch (pattern.trend) {
    case 'improving':
      return const ReflectionResult(
        promptText:
            "Your mood has been trending upward lately — what's one thing "
            "you've done recently that's contributed to that?",
        source: ReflectionSource.personalized,
      );
    case 'declining':
      return const ReflectionResult(
        promptText:
            "Things seem to have felt a bit heavier recently. What's one "
            "small thing that might help, even a little, today?",
        source: ReflectionSource.personalized,
      );
    default:
      if (pattern.averageScore >= 2 / 3) {
        return const ReflectionResult(
          promptText:
              "You've logged a lot of good days recently — what's been "
              "going well for you?",
          source: ReflectionSource.personalized,
        );
      }
      return const ReflectionResult(
        promptText:
            "How have the last couple of weeks felt, overall? Is there "
            "anything you'd like to check in with yourself about?",
        source: ReflectionSource.personalized,
      );
  }
}
