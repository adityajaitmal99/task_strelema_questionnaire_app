import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/sync_controller.dart';
import '../../models/submission_model.dart';

class HistoryView extends StatelessWidget {
  HistoryView({super.key});

  final SyncController _syncController = Get.find<SyncController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF131324),
      appBar: AppBar(
        title: const Text('Submission History'),
        backgroundColor: const Color(0xFF1E1E2F),
        elevation: 0,
      ),
      body: Obx(() {
        final submissions = _syncController.submissions;

        if (submissions.isEmpty) {
          return Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.grey[850],
                    ),
                    child: const Icon(
                      Icons.history_toggle_off_rounded,
                      size: 64,
                      color: Colors.white30,
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'No Responses Found',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Fill out a questionnaire to register and save your answers.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[400],
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () => Get.back(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6C63FF),
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Go Back'),
                  ),
                ],
              ),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16.0),
          itemCount: submissions.length,
          itemBuilder: (context, index) {
            final submission = submissions[index];
            return _buildSubmissionCard(submission);
          },
        );
      }),
    );
  }

  Widget _buildSubmissionCard(SubmissionModel submission) {
    final dateString = _formatDateTime(submission.timestamp);
    final hasLocation = submission.latitude != null && submission.longitude != null;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E2F),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: ExpansionTile(
          collapsedIconColor: Colors.white54,
          iconColor: Colors.white,
          backgroundColor: Colors.transparent,
          collapsedBackgroundColor: Colors.transparent,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    dateString,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  _buildSyncBadge(submission.isSynced),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    hasLocation ? Icons.location_on_rounded : Icons.location_off_rounded,
                    size: 14,
                    color: hasLocation ? const Color(0xFF00C9A7) : Colors.grey,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      hasLocation
                          ? '${submission.latitude!.toStringAsFixed(6)}, ${submission.longitude!.toStringAsFixed(6)}'
                          : 'Location Unavailable',
                      style: TextStyle(
                        color: hasLocation ? Colors.grey[300] : Colors.grey[500],
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              color: const Color(0xFF252538),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Submissions Details:',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.white70,
                      fontSize: 13,
                    ),
                  ),
                  const Divider(color: Colors.white12, height: 16),
                  _buildResponseRow('Full Name', submission.answers['q_name']),
                  _buildResponseRow('Frequency', submission.answers['q_frequency']),
                  _buildResponseRow('State Management', _formatCheckboxAnswer(submission.answers['q_state_mgmt'])),
                  _buildResponseRow('Familiarity Score', '${_formatNumber(submission.answers['q_offline_rating'])} / 10'),
                  _buildResponseRow('Future Projects', (submission.answers['q_offline_future'] == true) ? 'Yes' : 'No'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSyncBadge(bool isSynced) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isSynced
            ? const Color(0xFF00C9A7).withValues(alpha: 0.15)
            : Colors.amberAccent.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isSynced ? const Color(0xFF00C9A7) : Colors.amberAccent,
          width: 0.8,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isSynced ? Icons.cloud_done_rounded : Icons.cloud_off_rounded,
            size: 12,
            color: isSynced ? const Color(0xFF00C9A7) : Colors.amberAccent,
          ),
          const SizedBox(width: 4),
          Text(
            isSynced ? 'Synced' : 'Pending',
            style: TextStyle(
              color: isSynced ? const Color(0xFF00C9A7) : Colors.amberAccent,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResponseRow(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: const TextStyle(color: Colors.white38, fontSize: 13),
            ),
          ),
          Expanded(
            child: Text(
              value?.toString() ?? 'N/A',
              style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  String _formatCheckboxAnswer(dynamic value) {
    if (value is List) {
      if (value.isEmpty) return 'None';
      return value.join(', ');
    }
    return value?.toString() ?? 'None';
  }

  String _formatNumber(dynamic value) {
    if (value is double) {
      return value.toInt().toString();
    }
    return value?.toString() ?? '5';
  }

  String _formatDateTime(DateTime dt) {
    final year = dt.year;
    final month = dt.month.toString().padLeft(2, '0');
    final day = dt.day.toString().padLeft(2, '0');
    final hour = dt.hour.toString().padLeft(2, '0');
    final minute = dt.minute.toString().padLeft(2, '0');
    return '$year-$month-$day $hour:$minute';
  }
}
