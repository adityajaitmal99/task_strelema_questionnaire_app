import 'package:get/get.dart';
import '../models/submission_model.dart';
import '../services/storage_service.dart';
import '../services/sync_service.dart';

class SyncController extends GetxController {
  final _submissions = <SubmissionModel>[].obs;
  List<SubmissionModel> get submissions => _submissions;

  final _isOnline = true.obs;
  bool get isOnline => _isOnline.value;

  final _isSyncing = false.obs;
  bool get isSyncing => _isSyncing.value;

  final _pendingSyncCount = 0.obs;
  int get pendingSyncCount => _pendingSyncCount.value;

  final StorageService _storageService = StorageService.to;
  final SyncService _syncService = Get.find<SyncService>();

  @override
  void onInit() {
    super.onInit();
    loadSubmissions();
  }

  void loadSubmissions() {
    final list = _storageService.getAllSubmissions();
    _submissions.value = list.map((json) => SubmissionModel.fromJson(json)).toList();
    _updatePendingCount();
  }

  void toggleOnlineStatus() {
    _isOnline.value = !_isOnline.value;
    Get.snackbar(
      'Network State Changed',
      _isOnline.value ? 'You are now ONLINE. Ready to sync.' : 'You are now OFFLINE. Submissions will cache locally.',
      snackPosition: SnackPosition.TOP,
      duration: const Duration(seconds: 2),
    );
  }

  void _updatePendingCount() {
    _pendingSyncCount.value = _submissions.where((sub) => !sub.isSynced).length;
  }

  Future<void> addSubmission(SubmissionModel submission) async {
    await _storageService.saveSubmission(submission.id, submission.toJson());
    loadSubmissions();

    // If online, perform automatic synchronization
    if (_isOnline.value) {
      syncPendingSubmissions(silent: true);
    }
  }

  Future<void> syncPendingSubmissions({bool silent = false}) async {
    final pendingList = _submissions.where((sub) => !sub.isSynced).toList();
    
    if (pendingList.isEmpty) {
      if (!silent) {
        Get.snackbar(
          'Sync Info',
          'All submissions are already synchronized.',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
      return;
    }

    if (!_isOnline.value) {
      if (!silent) {
        Get.snackbar(
          'Sync Error',
          'Cannot sync while offline. Please toggle the Online simulator.',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
      return;
    }

    _isSyncing.value = true;
    try {
      int successCount = 0;
      for (var sub in pendingList) {
        final success = await _syncService.uploadSubmission(sub.toJson());
        if (success) {
          final updatedSub = sub.copyWith(isSynced: true);
          await _storageService.saveSubmission(updatedSub.id, updatedSub.toJson());
          successCount++;
        }
      }

      loadSubmissions();
      
      Get.snackbar(
        'Sync Successful',
        'Uploaded $successCount responses to the server.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Sync Failed',
        'An error occurred during synchronization.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      _isSyncing.value = false;
    }
  }
}
