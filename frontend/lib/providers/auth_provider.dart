import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_model.dart';
import '../api/api.dart';

class AuthProvider extends ChangeNotifier {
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
        password: "",
        phone: prefs.getString('saved_phone') ?? "",
        role: prefs.getString('saved_role') ?? "user",
        authType: prefs.getString('saved_auth_type') ?? "local",
      );

      notifyListeners();
    }
  }

  Future<String?> login(
    String email,
    String password
  ) async {
    _isLoading = true;
    notifyListeners();

    final (success, userData) = await Api.loginUser(
      email,
      password,
    );

    _isLoading = false;

    if (!success) {
      return "Invalid credentials";
    }

    final token = userData['token'];
    _currentUser = UserAccount.fromJson(userData['user']);
    
    final prefs = await SharedPreferences.getInstance();

    await prefs.setInt(
      'saved_id',
      currentUser!.id,
    );
    await prefs.setString(
      'saved_name',
      currentUser!.name,
    );
    await prefs.setString(
      'saved_email',
      currentUser!.email,
    );
    await prefs.setString(
      'saved_role',
      currentUser!.role,
    );
    await prefs.setString(
      'saved_phone',
      currentUser!.phone,
    );
    await prefs.setString(
      'token',
      token,
    );

    notifyListeners();
    return null;
  }

  Future<String?> loginWithGoogle() async {
    _isLoading = true;
    notifyListeners();

    final (success, userData) = await Api.loginWithGoogle();
    _isLoading = false;

    if (!success) {
      notifyListeners();
      return userData.toString();
    }

    // Backend returns { token, user } — same shape as email login.
    final token = userData['token'];
    _currentUser = UserAccount.fromJson(userData['user']);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('saved_id', _currentUser!.id);
    await prefs.setString('saved_name', _currentUser!.name);
    await prefs.setString('saved_email', _currentUser!.email);
    await prefs.setString('saved_role', _currentUser!.role);
    await prefs.setString('saved_auth_type', _currentUser!.authType);
    if (token != null) await prefs.setString('token', token);

    notifyListeners();
    return null;
  }

  Future<String?> register({
    required String name,
    required String email,
    required String password,
    required String phone,
  }) async {
    _isLoading = true;

    notifyListeners();

    final (success, message) = await Api.registerUser(
      name,
      email,
      password,
      phone
    );

    _isLoading = false;

    notifyListeners();

    if (!success) {
      return message;
    }

    return null;
  }

  Future<String?> updateProfile({
    required String name,
    required String email,
  }) async {
    if (_currentUser == null) return "User not found";

    final (success, message) = await Api.updateUserProfile(
      _currentUser!.id, name, email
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

    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    notifyListeners();
  }
}
