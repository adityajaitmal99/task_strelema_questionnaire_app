class UserModel {
  final String phoneNumber;
  final String password;

  const UserModel({
    required this.phoneNumber,
    required this.password,
  });

  // Convert user info to a map to persist in Hive/SharedPreferences
  Map<String, dynamic> toMap() {
    return {
      'phoneNumber': phoneNumber,
      'password': password,
    };
  }

  // Restore user info from persisted map
  factory UserModel.fromMap(Map<dynamic, dynamic> map) {
    return UserModel(
      phoneNumber: map['phoneNumber'] as String,
      password: map['password'] as String,
    );
  }
}
