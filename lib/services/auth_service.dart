import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_user.dart';

/// Local authentication: users device par save hote hain,
/// password SHA-256 hash kar ke rakha jata hai (plain text nahi).
class AuthService {
  static const _usersKey = 'users';
  static const _sessionKey = 'session_email';

  static String _hash(String password) =>
      sha256.convert(utf8.encode(password)).toString();

  static Future<Map<String, AppUser>> _loadUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_usersKey);
    if (raw == null) return {};
    final map = jsonDecode(raw) as Map<String, dynamic>;
    return map.map((k, v) => MapEntry(k, AppUser.fromJson(v as Map<String, dynamic>)));
  }

  static Future<void> _saveUsers(Map<String, AppUser> users) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _usersKey,
      jsonEncode(users.map((k, v) => MapEntry(k, v.toJson()))),
    );
  }

  /// Signup. Error ho to message return karta hai, warna null.
  static Future<String?> signUp(String name, String email, String password) async {
    email = email.trim().toLowerCase();
    final users = await _loadUsers();
    if (users.containsKey(email)) return 'Is email se account pehle se mojood hai';
    users[email] = AppUser(
      name: name.trim(),
      email: email,
      passwordHash: _hash(password),
      createdAt: DateTime.now(),
    );
    await _saveUsers(users);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_sessionKey, email);
    return null;
  }

  /// Login. Error ho to message return karta hai, warna null.
  static Future<String?> login(String email, String password) async {
    email = email.trim().toLowerCase();
    final users = await _loadUsers();
    final user = users[email];
    if (user == null) return 'Account nahi mila, pehle Sign Up karein';
    if (user.passwordHash != _hash(password)) return 'Password ghalat hai';
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_sessionKey, email);
    return null;
  }

  static Future<AppUser?> currentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString(_sessionKey);
    if (email == null) return null;
    final users = await _loadUsers();
    return users[email];
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);
  }
}
