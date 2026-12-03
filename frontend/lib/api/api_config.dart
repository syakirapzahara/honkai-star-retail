// Central place for the API base URL + the stored auth token.
//
// 10.0.2.2 is how the Android emulator reaches the host machine's localhost.
// For a physical device, change this to your PC's LAN IP (e.g. 192.168.x.x).
// Everything is under /api to match the backend.

import 'package:shared_preferences/shared_preferences.dart';

class ApiConfig {
  static const String host = 'http://10.0.2.2:3000';
  static const String baseUrl = '$host/api';

  static Future<String?> token() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  static Future<Map<String, String>> jsonHeaders({bool auth = false}) async {
    final headers = {'Content-Type': 'application/json'};
    if (auth) {
      final t = await token();
      if (t != null) headers['Authorization'] = 'Bearer $t';
    }
    return headers;
  }
}
