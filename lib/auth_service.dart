import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService extends ChangeNotifier {
  AuthService(this._preferences);

  final SharedPreferences _preferences;

  static const _currentUserKey = 'currentUser';
  String? _username;

  String? get username => _username;
  bool get isLoggedIn => _username != null;

  Future<void> restoreSession() async {
    final savedUsername = _preferences.getString(_currentUserKey);
    if (savedUsername != null &&
        _preferences.containsKey(_accountKey(savedUsername))) {
      _username = savedUsername;
    } else {
      await _preferences.remove(_currentUserKey);
    }
  }

  Future<bool> createAccount(String username, String password) async {
    final normalizedUsername = username.trim().toLowerCase();
    final key = _accountKey(normalizedUsername);
    if (_preferences.containsKey(key)) return false;
    await _preferences.setString(key, password);
    return true;
  }

  Future<bool> logIn(String username, String password) async {
    final normalizedUsername = username.trim().toLowerCase();
    if (_preferences.getString(_accountKey(normalizedUsername)) != password) {
      return false;
    }
    await _preferences.setString(_currentUserKey, normalizedUsername);
    _username = normalizedUsername;
    notifyListeners();
    return true;
  }

  Future<void> logOut() async {
    await _preferences.remove(_currentUserKey);
    _username = null;
    notifyListeners();
  }

  String _accountKey(String username) => 'account:$username';
}
