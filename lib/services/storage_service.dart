import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:get/get.dart';

class StorageService extends GetxService {
  late Box _usersBox;
  late Box _submissionsBox;
  late SharedPreferences _prefs;

  static StorageService get to => Get.find();

  Future<StorageService> init() async {
    await Hive.initFlutter();
    _usersBox = await Hive.openBox('usersBox');
    _submissionsBox = await Hive.openBox('submissionsBox');
    _prefs = await SharedPreferences.getInstance();
    return this;
  }

  // Auth Operations
  Future<void> saveUser(String email, Map<String, dynamic> userData) async {
    await _usersBox.put(email.toLowerCase().trim(), userData);
  }

  Map<String, dynamic>? getUser(String email) {
    final data = _usersBox.get(email.toLowerCase().trim());
    if (data == null) return null;
    return Map<String, dynamic>.from(data);
  }

  bool userExists(String email) {
    return _usersBox.containsKey(email.toLowerCase().trim());
  }

  // Session management
  Future<void> setLoggedInUser(String email) async {
    await _prefs.setString('logged_in_user_email', email.toLowerCase().trim());
  }

  String? getLoggedInUser() {
    return _prefs.getString('logged_in_user_email');
  }

  Future<void> clearSession() async {
    await _prefs.remove('logged_in_user_email');
  }

  // Submission Operations
  Future<void> saveSubmission(String id, Map<String, dynamic> submissionData) async {
    await _submissionsBox.put(id, submissionData);
  }

  List<Map<String, dynamic>> getAllSubmissions() {
    final list = <Map<String, dynamic>>[];
    for (var key in _submissionsBox.keys) {
      final value = _submissionsBox.get(key);
      if (value != null) {
        list.add(Map<String, dynamic>.from(value));
      }
    }
    // Sort by timestamp descending
    list.sort((a, b) {
      final tA = a['timestamp'] != null ? DateTime.parse(a['timestamp']) : DateTime.now();
      final tB = b['timestamp'] != null ? DateTime.parse(b['timestamp']) : DateTime.now();
      return tB.compareTo(tA);
    });
    return list;
  }

  Future<void> deleteSubmission(String id) async {
    await _submissionsBox.delete(id);
  }
}
