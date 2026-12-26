// Central place for the API base URL, Google Sign-In client ID, Demo Mode
// detection, and stored JWT.
//
// Override at build/run time without touching source code:
//   flutter run --dart-define=API_URL=https://api.example.com
//   flutter build web --dart-define=API_URL=https://api.example.com
//
// Hybrid behavior:
//   - If API_URL is provided -> always uses that live backend.
//   - If running on a hosted web domain (e.g. *.netlify.app) without API_URL ->
//     automatically enables Interactive Demo Mode so every feature works live.
//   - Otherwise defaults to localhost:3000 (web/desktop/iOS) or 10.0.2.2:3000 (Android).

import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:shared_preferences/shared_preferences.dart';

class ApiConfig {
  static const String _envApiUrl = String.fromEnvironment('API_URL');
  static const bool _forceDemoMode = bool.fromEnvironment('DEMO_MODE');

  static const String googleClientId = String.fromEnvironment(
    'GOOGLE_CLIENT_ID',
  );

  /// True when running an interactive standalone preview without a live backend.
  static bool get isDemoMode {
    if (_forceDemoMode) return true;
    if (_envApiUrl.isNotEmpty) return false;
    if (kIsWeb) {
      final hostname = Uri.base.host;
      return hostname.isNotEmpty &&
          hostname != 'localhost' &&
          hostname != '127.0.0.1';
    }
    return false;
  }

  static String get host {
    if (_envApiUrl.isNotEmpty) {
      return _envApiUrl.endsWith('/')
          ? _envApiUrl.substring(0, _envApiUrl.length - 1)
          : _envApiUrl;
    }
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:3000';
    }
    return 'http://localhost:3000';
  }

  static String get baseUrl => '$host/api';

  static Future<String?> token() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  static Future<Map<String, String>> jsonHeaders({bool auth = false}) async {
    final headers = {'Content-Type': 'application/json'};
    if (auth) {
      final t = await token();
      if (t != null && t.isNotEmpty) {
        headers['Authorization'] = 'Bearer $t';
      }
    }
    return headers;
  }
}
