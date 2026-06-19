import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import '../models/question_model.dart';
import '../models/submission_model.dart';
import '../services/location_service.dart';
import 'auth_controller.dart';
import 'sync_controller.dart';

class QuestionnaireController extends GetxController {
  final LocationService _locationService = Get.find<LocationService>();
  final AuthController _authController = Get.find<AuthController>();
  final SyncController _syncController = Get.find<SyncController>();

  final List<Question> questions = [
    Question(
      id: 'q_name',
      title: 'Full Name',
      description: 'Please enter your first and last name.',
      type: QuestionType.text,
      isRequired: true,
    ),
    Question(
      id: 'q_frequency',
      title: 'Flutter Usage Frequency',
      description: 'How frequently do you build applications using Flutter?',
      type: QuestionType.radio,
      options: ['Daily', 'Weekly', 'Monthly', 'Rarely', 'Never'],
      isRequired: true,
    ),
    Question(
      id: 'q_state_mgmt',
      title: 'State Management Systems Used',
      description: 'Select all state management architectures you have worked with.',
      type: QuestionType.checkbox,
      options: ['GetX', 'Provider', 'Bloc / Cubit', 'Riverpod', 'MobX', 'setState only'],
      isRequired: false,
    ),
    Question(
      id: 'q_offline_rating',
      title: 'Offline Storage Familiarity',
      description: 'Rate your familiarity with databases like Hive or SharedPreferences (1 to 10).',
      type: QuestionType.rating,
      isRequired: true,
    ),
    Question(
      id: 'q_offline_future',
      title: 'Future Offline Projects',
      description: 'Do you intend to implement offline-first systems in your future products?',
      type: QuestionType.yesNo,
      isRequired: true,
    ),
  ];

  // Map to store current answer values: Question ID -> Answer Value
  final answers = <String, dynamic>{}.obs;

  // Active validation state
  final validationErrors = <String, String>{}.obs;

  // Form submission loading state
  final isSubmitting = false.obs;

  @override
  void onInit() {
    super.onInit();
    resetForm();
  }

  void resetForm() {
    answers.clear();
    validationErrors.clear();
    for (var q in questions) {
      if (q.type == QuestionType.checkbox) {
        answers[q.id] = <String>[];
      } else if (q.type == QuestionType.rating) {
        answers[q.id] = 5.0; // default middle value
      } else if (q.type == QuestionType.yesNo) {
        answers[q.id] = false; // default switch value
      } else {
        answers[q.id] = '';
      }
    }
  }

  void updateTextAnswer(String id, String value) {
    answers[id] = value;
    if (validationErrors.containsKey(id) && value.trim().isNotEmpty) {
      validationErrors.remove(id);
    }
  }

  void updateRadioAnswer(String id, String value) {
    answers[id] = value;
    if (validationErrors.containsKey(id)) {
      validationErrors.remove(id);
    }
  }

  void toggleCheckboxAnswer(String id, String value) {
    final List<String> currentList = List<String>.from(answers[id] ?? []);
    if (currentList.contains(value)) {
      currentList.remove(value);
    } else {
      currentList.add(value);
    }
    answers[id] = currentList;
    if (validationErrors.containsKey(id)) {
      validationErrors.remove(id);
    }
  }

  void updateRatingAnswer(String id, double value) {
    answers[id] = value;
  }

  void updateYesNoAnswer(String id, bool value) {
    answers[id] = value;
  }

  bool validateForm() {
    validationErrors.clear();
    bool isValid = true;

    for (var q in questions) {
      if (q.isRequired) {
        final val = answers[q.id];
        if (q.type == QuestionType.text && (val == null || (val as String).trim().isEmpty)) {
          validationErrors[q.id] = 'This field is required';
          isValid = false;
        } else if (q.type == QuestionType.radio && (val == null || (val as String).isEmpty)) {
          validationErrors[q.id] = 'Please select an option';
          isValid = false;
        }
      }
    }
    return isValid;
  }

  Future<void> submitQuestionnaire() async {
    if (!validateForm()) {
      Get.snackbar(
        'Validation Error',
        'Please complete all required fields.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    isSubmitting.value = true;
    try {
      // 1. Fetch current GPS location coordinates
      Position? position = await _locationService.getCurrentLocation();

      // 2. Determine active user
      final userId = _authController.currentUser?.email ?? 'anonymous';

      // 3. Construct Submission Model
      final submission = SubmissionModel(
        id: 'sub_${DateTime.now().millisecondsSinceEpoch}',
        userId: userId,
        answers: Map<String, dynamic>.from(answers),
        latitude: position?.latitude,
        longitude: position?.longitude,
        timestamp: DateTime.now(),
        isSynced: false,
      );

      // 4. Save to Offline Box (Hive) & potentially auto-sync
      await _syncController.addSubmission(submission);

      Get.snackbar(
        'Submission Saved',
        position != null 
            ? 'Questionnaire cached locally with GPS location.' 
            : 'Questionnaire cached locally (location skipped/permission denied).',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 3),
      );

      resetForm();
      Get.back(); // Navigate back to Dashboard
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to save questionnaire. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isSubmitting.value = false;
    }
  }
}
