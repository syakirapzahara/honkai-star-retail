import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_model.dart';
import '../api/api.dart';

class AuthProvider extends ChangeNotifier {
  static const List<String> _authKeys = [
    'token',
    'saved_id',
    'saved_name',
    'saved_email',
    'saved_role',
    'saved_phone',
    'saved_auth_type',
  ];

  UserAccount? _currentUser;
  bool _isLoading = false;

  AuthProvider() {
    checkPersistentSession();
  }

  UserAccount? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _currentUser != null;
  String get userRole => _currentUser?.role ?? 'user';

  Future<void> checkPersistentSession() async {
    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString('saved_email');

    if (email != null) {
      final savedId = prefs.getInt('saved_id') ?? 0;
      final savedName = prefs.getString('saved_name') ?? 'unknown_user';

      _currentUser = UserAccount(
        id: savedId,
        name: savedName,
        email: email,
        password: '',
        phone: prefs.getString('saved_phone') ?? '',
        role: prefs.getString('saved_role') ?? 'user',
        authType: prefs.getString('saved_auth_type') ?? 'local',
      );

      notifyListeners();
    }
  }

  Future<void> _persistSession(UserAccount user, String? token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('saved_id', user.id);
    await prefs.setString('saved_name', user.name);
    await prefs.setString('saved_email', user.email);
    await prefs.setString('saved_role', user.role);
    await prefs.setString('saved_phone', user.phone);
    await prefs.setString('saved_auth_type', user.authType);
    if (token != null && token.isNotEmpty) {
      await prefs.setString('token', token);
    }
  }

  Future<String?> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      final (success, userData) = await Api.loginUser(email.trim(), password);

      if (!success) {
        return userData is String && userData.isNotEmpty
            ? userData
            : 'Invalid credentials';
      }

      final token = userData['token'] as String?;
      _currentUser = UserAccount.fromJson(userData['user']);
      await _persistSession(_currentUser!, token);
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<String?> loginWithGoogle() async {
    _isLoading = true;
    notifyListeners();

    try {
      final (success, userData) = await Api.loginWithGoogle();

      if (!success) {
        return userData.toString();
      }

      // Backend returns { token, user } — same shape as email login.
      final token = userData['token'] as String?;
      _currentUser = UserAccount.fromJson(userData['user']);
      await _persistSession(_currentUser!, token);
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<String?> register({
    required String name,
    required String email,
    required String password,
    required String phone,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final (success, message) = await Api.registerUser(
        name.trim(),
        email.trim(),
        password,
        phone.trim(),
      );
      if (!success) return message;
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<String?> updateProfile({
    required String name,
    required String email,
  }) async {
    if (_currentUser == null) return 'User not found';

    final (success, message) = await Api.updateUserProfile(
      _currentUser!.id,
      name,
      email,
    );
    if (!success) {
      return message;
    }

    _currentUser = UserAccount(
      id: _currentUser!.id,
      name: name,
      email: email,
      password: _currentUser!.password,
      phone: _currentUser!.phone,
      role: _currentUser!.role,
      authType: _currentUser!.authType,
    );
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('saved_name', name);
    await prefs.setString('saved_email', email);
    notifyListeners();
    return null;
  }

  Future<void> logout() async {
    _currentUser = null;

    // Remove only auth keys so display/theme preferences remain intact.
    final prefs = await SharedPreferences.getInstance();
    for (final key in _authKeys) {
      await prefs.remove(key);
    }

    notifyListeners();
  }
}
