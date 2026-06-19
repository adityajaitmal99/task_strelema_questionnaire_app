enum QuestionType { text, radio, checkbox, rating, yesNo }

class Question {
  final String id;
  final String title;
  final String description;
  final QuestionType type;
  final List<String>? options;
  final bool isRequired;

  Question({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    this.options,
    this.isRequired = false,
  });
}
