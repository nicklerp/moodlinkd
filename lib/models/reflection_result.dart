enum ReflectionSource { personalized, fixed, abstained }

class ReflectionResult {
  final String promptText;
  final ReflectionSource source;
  final String? reason; // populated when source == abstained

  const ReflectionResult({
    required this.promptText,
    required this.source,
    this.reason,
  });
}
