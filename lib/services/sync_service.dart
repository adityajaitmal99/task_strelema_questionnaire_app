import 'package:get/get.dart';

class SyncService extends GetxService {
  Future<bool> uploadSubmission(Map<String, dynamic> submissionData) async {
    // Simulate network latency (e.g. 1.5 seconds)
    await Future.delayed(const Duration(milliseconds: 1500));
    // Assume success for simulator (the SyncController governs whether network is simulated "online" or "offline")
    return true;
  }
}
