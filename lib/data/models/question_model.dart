class QuestionModel {
  final String question;
  final List<String> options;

  const QuestionModel({
    required this.question,
    required this.options,
  });
}

class QuestionnaireModel {
  final String id;
  final String title;
  final String description;
  final List<QuestionModel> questions;

  const QuestionnaireModel({
    required this.id,
    required this.title,
    required this.description,
    required this.questions,
  });
}
