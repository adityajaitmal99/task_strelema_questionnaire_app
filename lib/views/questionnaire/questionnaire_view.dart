import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/questionnaire_controller.dart';
import '../../models/question_model.dart';

class QuestionnaireView extends StatelessWidget {
  QuestionnaireView({super.key});

  final QuestionnaireController _controller = Get.find<QuestionnaireController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF131324),
      appBar: AppBar(
        title: const Text('New Questionnaire'),
        backgroundColor: const Color(0xFF1E1E2F),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: Colors.grey),
            tooltip: 'Reset Form',
            onPressed: () => _showResetDialog(context),
          ),
        ],
      ),
      body: Obx(() {
        final isSubmitting = _controller.isSubmitting.value;
        return Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 550),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Form Header Intro
                      _buildHeaderBanner(),
                      const SizedBox(height: 20),

                      // Questions List
                      ..._controller.questions.map((q) => _buildQuestionCard(q)),
                      const SizedBox(height: 24),

                      // Submit Area
                      SizedBox(
                        height: 50,
                        child: ElevatedButton.icon(
                          onPressed: isSubmitting ? null : () => _controller.submitQuestionnaire(),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF6C63FF),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 4,
                          ),
                          icon: const Icon(Icons.send_rounded, size: 18),
                          label: const Text(
                            'Submit Response',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ),
            
            // Submitting Glassmorphism Overlay
            if (isSubmitting)
              Container(
                color: Colors.black.withValues(alpha: 0.6),
                child: const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(
                        color: Color(0xFF6C63FF),
                        strokeWidth: 3,
                      ),
                      SizedBox(height: 20),
                      Text(
                        'Fetching GPS coordinates...',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'Please grant location permissions if prompted',
                        style: TextStyle(
                          color: Colors.white60,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      }),
    );
  }

  Widget _buildHeaderBanner() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF6C63FF).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFF6C63FF).withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          const Icon(Icons.gps_fixed_rounded, color: Color(0xFF6C63FF)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Your GPS location will be captured at the moment of submission.',
              style: TextStyle(
                color: Colors.grey[300],
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionCard(Question q) {
    return Obx(() {
      final error = _controller.validationErrors[q.id];
      final hasError = error != null;

      return Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E2F),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: hasError ? Colors.redAccent.withValues(alpha: 0.5) : Colors.transparent,
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Question Title & Requirement Asterisk
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    q.title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                if (q.isRequired)
                  const Text(
                    ' *',
                    style: TextStyle(
                      color: Colors.redAccent,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
              ],
            ),
            if (q.description.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                q.description,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[400],
                ),
              ),
            ],
            const SizedBox(height: 16),
            
            // Render Input Control based on type
            _buildInputControl(q),
            
            // Validation Error Message
            if (hasError) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(Icons.error_outline_rounded, color: Colors.redAccent, size: 16),
                  const SizedBox(width: 6),
                  Text(
                    error,
                    style: const TextStyle(color: Colors.redAccent, fontSize: 12),
                  ),
                ],
              ),
            ]
          ],
        ),
      );
    });
  }

  Widget _buildInputControl(Question q) {
    final value = _controller.answers[q.id];

    switch (q.type) {
      case QuestionType.text:
        return TextFormField(
          initialValue: value as String? ?? '',
          style: const TextStyle(color: Colors.white, fontSize: 14),
          decoration: InputDecoration(
            hintText: 'Enter response...',
            hintStyle: const TextStyle(color: Colors.white24),
            fillColor: const Color(0xFF252538),
            filled: true,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: Colors.grey[800]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFF6C63FF), width: 1.5),
            ),
          ),
          onChanged: (text) => _controller.updateTextAnswer(q.id, text),
        );

      case QuestionType.radio:
        return Column(
          children: (q.options ?? []).map((opt) {
            final isSelected = value == opt;
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFF6C63FF).withValues(alpha: 0.15) : const Color(0xFF252538),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isSelected ? const Color(0xFF6C63FF) : Colors.transparent,
                  width: 1,
                ),
              ),
              child: RadioListTile<String>(
                title: Text(
                  opt,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                ),
                value: opt,
                groupValue: value as String?,
                activeColor: const Color(0xFF6C63FF),
                onChanged: (val) {
                  if (val != null) {
                    _controller.updateRadioAnswer(q.id, val);
                  }
                },
              ),
            );
          }).toList(),
        );

      case QuestionType.checkbox:
        final selectedList = List<String>.from(value ?? []);
        return Column(
          children: (q.options ?? []).map((opt) {
            final isChecked = selectedList.contains(opt);
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: isChecked ? const Color(0xFF00C9A7).withValues(alpha: 0.12) : const Color(0xFF252538),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isChecked ? const Color(0xFF00C9A7) : Colors.transparent,
                  width: 1,
                ),
              ),
              child: CheckboxListTile(
                title: Text(
                  opt,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                ),
                value: isChecked,
                activeColor: const Color(0xFF00C9A7),
                checkColor: Colors.white,
                onChanged: (_) => _controller.toggleCheckboxAnswer(q.id, opt),
              ),
            );
          }).toList(),
        );

      case QuestionType.rating:
        final ratingVal = (value as num?)?.toDouble() ?? 5.0;
        return Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Familiarity: ', style: TextStyle(color: Colors.white60, fontSize: 13)),
                Text(
                  ratingVal.toInt().toString(),
                  style: const TextStyle(
                    color: Color(0xFF6C63FF),
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            Slider.adaptive(
              value: ratingVal,
              min: 1.0,
              max: 10.0,
              divisions: 9,
              activeColor: const Color(0xFF6C63FF),
              inactiveColor: Colors.grey[800],
              onChanged: (val) => _controller.updateRatingAnswer(q.id, val),
            ),
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Beginner (1)', style: TextStyle(color: Colors.grey, fontSize: 10)),
                Text('Expert (10)', style: TextStyle(color: Colors.grey, fontSize: 10)),
              ],
            )
          ],
        );

      case QuestionType.yesNo:
        final yesNoVal = value as bool? ?? false;
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFF252538),
            borderRadius: BorderRadius.circular(10),
          ),
          child: SwitchListTile.adaptive(
            title: Text(
              yesNoVal ? 'Yes, absolutely' : 'No',
              style: const TextStyle(color: Colors.white, fontSize: 14),
            ),
            value: yesNoVal,
            activeColor: const Color(0xFF6C63FF),
            onChanged: (val) => _controller.updateYesNoAnswer(q.id, val),
          ),
        );
    }
  }

  void _showResetDialog(BuildContext context) {
    Get.dialog(
      AlertDialog(
        backgroundColor: const Color(0xFF1E1E2F),
        title: const Text('Reset Questionnaire', style: TextStyle(color: Colors.white)),
        content: const Text('This will clear all entries in the form. Are you sure?', style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
            onPressed: () => Get.back(),
          ),
          TextButton(
            child: const Text('Clear', style: TextStyle(color: Colors.redAccent)),
            onPressed: () {
              _controller.resetForm();
              Get.back();
            },
          ),
        ],
      ),
    );
  }
}
