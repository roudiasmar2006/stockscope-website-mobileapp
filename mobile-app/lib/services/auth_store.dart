import 'package:shared_preferences/shared_preferences.dart';

class AuthStore {
  AuthStore._internal();
  static final AuthStore instance = AuthStore._internal();

  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  // Registered users stored as "email|password|name" entries
  Future<bool> register(String email, String password, String name) async {
    await init();
    final users = _prefs!.getStringList('users') ?? [];
    // Check if email already exists
    for (final u in users) {
      final parts = u.split('|');
      if (parts[0] == email) return false; // already exists
    }
    users.add('$email|$password|$name');
    await _prefs!.setStringList('users', users);
    return true;
  }

  Future<bool> emailExists(String email) async {
    await init();
    final users = _prefs!.getStringList('users') ?? [];
    for (final u in users) {
      if (u.split('|')[0] == email) return true;
    }
    return false;
  }

  // Returns true if email+password match
  Future<bool> validateLogin(String email, String password) async {
    await init();
    final users = _prefs!.getStringList('users') ?? [];
    for (final u in users) {
      final parts = u.split('|');
      if (parts[0] == email && parts[1] == password) return true;
    }
    return false;
  }

  Future<String> getName(String email) async {
    await init();
    final users = _prefs!.getStringList('users') ?? [];
    for (final u in users) {
      final parts = u.split('|');
      if (parts[0] == email) return parts.length > 2 ? parts[2] : email;
    }
    return email;
  }

  // Current session
  Future<void> setLoggedIn(String email) async {
    await init();
    await _prefs!.setString('current_user', email);
  }

  Future<String?> getLoggedInEmail() async {
    await init();
    return _prefs!.getString('current_user');
  }

  Future<bool> isLoggedIn() async {
    await init();
    return _prefs!.getString('current_user') != null;
  }

  Future<void> logout() async {
    await init();
    await _prefs!.remove('current_user');
  }
}
