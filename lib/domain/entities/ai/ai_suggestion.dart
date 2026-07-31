class AISuggestion {
  final String title;
  final List<String> suggestedSubtasks;
  final double confidence;

  const AISuggestion({
    required this.title,
    required this.suggestedSubtasks,
    required this.confidence,
  });
}