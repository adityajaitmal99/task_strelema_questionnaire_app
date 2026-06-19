import 'package:get/get.dart';
import '../models/user_model.dart';
import '../services/storage_service.dart';

class AuthController extends GetxController {
  final _currentUser = Rxn<UserModel>();
  UserModel? get currentUser => _currentUser.value;
  
  final _isLoading = false.obs;
  bool get isLoading => _isLoading.value;

  final StorageService _storageService = StorageService.to;

  @override
  void onInit() {
    super.onInit();
    checkLoginStatus();
  }

  void checkLoginStatus() {
    final email = _storageService.getLoggedInUser();
    if (email != null) {
      final userData = _storageService.getUser(email);
      if (userData != null) {
        _currentUser.value = UserModel.fromJson(userData);
      }
    }
  }

  Future<bool> login(String email, String password) async {
    _isLoading.value = true;
    try {
      // Small simulated delay for modern UX
      await Future.delayed(const Duration(milliseconds: 600));
      
      final normalizedEmail = email.toLowerCase().trim();
      final userData = _storageService.getUser(normalizedEmail);
      if (userData == null) {
        Get.snackbar(
          'Login Failed',
          'No account found with this email.',
          snackPosition: SnackPosition.BOTTOM,
        );
        return false;
      }

      final user = UserModel.fromJson(userData);
      if (user.password != password) {
        Get.snackbar(
          'Login Failed',
          'Incorrect password.',
          snackPosition: SnackPosition.BOTTOM,
        );
        return false;
      }

      _currentUser.value = user;
      await _storageService.setLoggedInUser(user.email);
      
      Get.offAllNamed('/home');
      return true;
    } finally {
      _isLoading.value = false;
    }
  }

  Future<bool> register(String username, String email, String password) async {
    _isLoading.value = true;
    try {
      await Future.delayed(const Duration(milliseconds: 600));

      final normalizedEmail = email.toLowerCase().trim();
      if (_storageService.userExists(normalizedEmail)) {
        Get.snackbar(
          'Registration Failed',
          'An account with this email already exists.',
          snackPosition: SnackPosition.BOTTOM,
        );
        return false;
      }

      final newUser = UserModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        email: normalizedEmail,
        username: username.trim(),
        password: password,
      );

      await _storageService.saveUser(newUser.email, newUser.toJson());
      _currentUser.value = newUser;
      await _storageService.setLoggedInUser(newUser.email);

      Get.offAllNamed('/home');
      Get.snackbar(
        'Welcome!',
        'Account created successfully.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return true;
    } finally {
      _isLoading.value = false;
    }
  }

  Future<void> logout() async {
    await _storageService.clearSession();
    _currentUser.value = null;
    Get.offAllNamed('/login');
  }
}
