class HiveBoxes {
  // Prevent instantiation
  HiveBoxes._();

  // Box to persist Questionnaire submissions (using SubmissionModelAdapter)
  static const String submissions = 'submissions_box';

  // Box to store registered users locally (using Map representation)
  static const String users = 'users_box';
}
