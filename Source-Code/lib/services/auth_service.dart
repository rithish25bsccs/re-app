import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_profile.dart';

class AuthService extends ChangeNotifier {
  static const _sessionKey = 'sitesupervisor_current_user';
  static const _usersKey = 'sitesupervisor_users';

  UserProfile? _currentUser;
  bool _isLoading = true;

  UserProfile? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  bool get isLoading => _isLoading;

  AuthService() {
    _restoreSession();
  }

  Future<void> _restoreSession() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_sessionKey);
    if (raw != null) {
      try {
        _currentUser = UserProfile.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      } catch (_) {
        await prefs.remove(_sessionKey);
      }
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<String?> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required UserRole role,
  }) async {
    if (name.trim().isEmpty || email.trim().isEmpty || password.length < 6) {
      return 'Please provide a valid name, email, and password (min 6 chars).';
    }
    final prefs = await SharedPreferences.getInstance();
    final users = _loadUsers(prefs);
    final normalizedEmail = email.trim().toLowerCase();
    if (users.any((u) => u.email.toLowerCase() == normalizedEmail)) {
      return 'An account with this email already exists.';
    }

    final now = DateTime.now();
    final user = UserProfile(
      id: 'usr_${now.millisecondsSinceEpoch}',
      name: name.trim(),
      email: normalizedEmail,
      phone: phone.trim(),
      role: role,
      createdAt: now,
      updatedAt: now,
    );
    users.add(user);
    await prefs.setString(_usersKey, jsonEncode(users.map((u) => u.toJson()).toList()));
    await _setSession(prefs, user);
    return null;
  }

  Future<String?> login({
    required String email,
    required String password,
  }) async {
    if (email.trim().isEmpty || password.isEmpty) {
      return 'Email and password are required.';
    }
    final prefs = await SharedPreferences.getInstance();
    final users = _loadUsers(prefs);
    final normalizedEmail = email.trim().toLowerCase();
    final match = users.where((u) => u.email.toLowerCase() == normalizedEmail).toList();
    if (match.isEmpty) {
      return 'No account found for this email.';
    }
    await _setSession(prefs, match.first);
    return null;
  }

  Future<String?> requestPasswordReset(String email) async {
    if (!email.contains('@')) return 'Enter a valid email address.';
    return null;
  }

  Future<void> updateProfile({
    required String name,
    required String phone,
    String? photoUrl,
  }) async {
    if (_currentUser == null) return;
    final updated = _currentUser!.copyWith(
      name: name.trim(),
      phone: phone.trim(),
      photoUrl: photoUrl,
      updatedAt: DateTime.now(),
    );
    final prefs = await SharedPreferences.getInstance();
    final users = _loadUsers(prefs);
    final idx = users.indexWhere((u) => u.id == updated.id);
    if (idx != -1) {
      users[idx] = updated;
      await prefs.setString(_usersKey, jsonEncode(users.map((u) => u.toJson()).toList()));
    }
    await _setSession(prefs, updated);
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);
    _currentUser = null;
    notifyListeners();
  }

  List<UserProfile> _loadUsers(SharedPreferences prefs) {
    final raw = prefs.getString(_usersKey);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list.map((e) => UserProfile.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> _setSession(SharedPreferences prefs, UserProfile user) async {
    await prefs.setString(_sessionKey, jsonEncode(user.toJson()));
    _currentUser = user;
    notifyListeners();
  }
}
