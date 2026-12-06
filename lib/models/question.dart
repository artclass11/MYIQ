class Question {
  const Question({
    required this.id,
    required this.category,
    required this.prompt,
    required this.options,
    required this.answerIndex,
    required this.explanation,
  });

  final String id;
  final String category;
  final String prompt;
  final List<String> options;
  final int answerIndex;
  final String explanation;
}
