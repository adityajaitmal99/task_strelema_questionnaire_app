class AppStrings {
  // Prevent instantiation
  AppStrings._();

  // App Title
  static const String appName = 'Questionnaire App';
  static const String appLogo = 'assets/app_logo.png';

  // Validation messages
  static const String phoneEmpty = 'Phone number cannot be empty.';
  static const String phoneInvalid = 'Please enter a valid phone number.';
  static const String passwordShort = 'Password must be at least 6 characters.';
  static const String passwordsMustMatch = 'Passwords do not match.';
  static const String passwordEmpty = 'Password cannot be empty.';

  // Auth Status Messages
  static const String registerSuccess = 'Account created successfully.';
  static const String invalidCredentials = 'Invalid phone number or password';
  static const String logoutConfirm = 'Are you sure you want to logout?';

  // Questionnaire / Submission Messages
  static const String answerAllQuestions = 'Please answer all questions';
  static const String submissionSuccess = 'Questionnaire submitted successfully';
  static const String submissionFailed = 'Failed to submit response. Please try again.';
  static const String locationPermissionDenied = 'Location permission is denied. Please enable it to submit responses.';
  static const String locationPermissionPermanentlyDenied = 'Location permission is permanently denied. Please enable it in system settings.';
  static const String locationServiceDisabled = 'Location services are disabled. Please enable GPS.';

  // Titles
  static const String titleSplash = 'Welcome';
  static const String titleLogin = 'Welcome Back';
  static const String titleRegister = 'Create Account';
  static const String titleHome = 'Surveys';
  static const String titleProfile = 'My Profile';
  static const String titleQuestionnaire = 'Questions';

  // Dummy Survey Titles
  static const String surveyCustomerFeedback = 'Customer Feedback';
  static const String surveyEmployeeSurvey = 'Employee Survey';
  static const String surveyProductSatisfaction = 'Product Satisfaction';
  static const String surveyServiceReview = 'Service Review';
  static const String surveyEventExperience = 'Event Experience';

  // Descriptions
  static const String descCustomerFeedback = 'Help us improve by sharing your thoughts about our service quality.';
  static const String descEmployeeSurvey = 'Internal survey regarding workplace culture and satisfaction.';
  static const String descProductSatisfaction = 'Tell us how you feel about our latest features and usability.';
  static const String descServiceReview = 'Rate your recent support interactions and speed of resolution.';
  static const String descEventExperience = 'Provide feedback on our recent event organization and speakers.';
}
