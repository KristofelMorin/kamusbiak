import 'package:shared_preferences/shared_preferences.dart';

class AdminAuthService {
  static const String _keyIsLoggedIn = 'admin_is_logged_in';
  static const String _keyAdminUsername = 'admin_username';
  static const String _keyAdminPassword = 'admin_password';

  static const String defaultUsername = 'admin';
  static const String defaultPassword = 'admin123';

  /// Memeriksa apakah admin sedang dalam status login
  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyIsLoggedIn) ?? false;
  }

  /// Mendapatkan username admin saat ini
  Future<String> getUsername() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyAdminUsername) ?? defaultUsername;
  }

  /// Mendapatkan password admin saat ini
  Future<String> _getSavedPassword() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyAdminPassword) ?? defaultPassword;
  }

  /// Proses Login Admin
  Future<bool> login(String username, String password) async {
    final savedUsername = await getUsername();
    final savedPassword = await _getSavedPassword();

    final cleanUser = username.trim();
    final cleanPass = password.trim();

    if (cleanUser == savedUsername && cleanPass == savedPassword) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyIsLoggedIn, true);
      return true;
    }
    return false;
  }

  /// Logout Admin
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyIsLoggedIn, false);
  }

  /// Memperbarui Password Admin
  Future<void> updatePassword(String newPassword) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyAdminPassword, newPassword.trim());
  }
}
