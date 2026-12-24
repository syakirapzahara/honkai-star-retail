// HTTP client for the Honkai Star Retail backend.
//
// Every call returns a typed result so the UI can show a real error message
// instead of silently failing. Admin + checkout calls send the JWT.

import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:google_sign_in/google_sign_in.dart';

import 'api_config.dart';
import '../models/item_model.dart';

class Api {
  static const Duration _timeout = Duration(seconds: 15);
  static const String _networkError =
      'Unable to reach server. Please check your connection.';

  // ========================= AUTH =========================

  static Future<(bool, String)> registerUser(
    String name,
    String email,
    String password,
    String phone,
  ) async {
    try {
      final res = await http
          .post(
            Uri.parse('${ApiConfig.baseUrl}/auth/register'),
            headers: await ApiConfig.jsonHeaders(),
            body: jsonEncode({
              'name': name,
              'email': email,
              'password': password,
              'phone': phone,
            }),
          )
          .timeout(_timeout);
      final data = _decode(res.body);
      if (res.statusCode == 200 || res.statusCode == 201) {
        return (true, 'Registered');
      }
      return (false, _msg(data));
    } catch (_) {
      return (false, _networkError);
    }
  }

  static Future<(bool, dynamic)> loginUser(
    String email,
    String password,
  ) async {
    try {
      final res = await http
          .post(
            Uri.parse('${ApiConfig.baseUrl}/auth/login'),
            headers: await ApiConfig.jsonHeaders(),
            body: jsonEncode({'email': email, 'password': password}),
          )
          .timeout(_timeout);
      final data = _decode(res.body);
      if (res.statusCode == 200) return (true, data);
      return (false, _msg(data));
    } catch (_) {
      return (false, _networkError);
    }
  }

  static Future<(bool, dynamic)> loginWithGoogle() async {
    try {
      final googleUser = await GoogleSignIn(
        scopes: ['email', 'profile'],
        clientId: ApiConfig.googleClientId.isNotEmpty
            ? ApiConfig.googleClientId
            : null,
      ).signIn();

      if (googleUser == null) return (false, 'User cancelled login');

      final res = await http
          .post(
            Uri.parse('${ApiConfig.baseUrl}/auth/google'),
            headers: await ApiConfig.jsonHeaders(),
            body: jsonEncode({
              'email': googleUser.email,
              'name': googleUser.displayName,
            }),
          )
          .timeout(_timeout);
      final data = _decode(res.body);
      if (res.statusCode == 200) return (true, data);
      return (false, _msg(data));
    } catch (e) {
      return (false, e.toString());
    }
  }

  static Future<(bool, String)> updateUserProfile(
    int id,
    String name,
    String email,
  ) async {
    try {
      // id comes from the token on the server; we only send the new values.
      final res = await http
          .put(
            Uri.parse('${ApiConfig.baseUrl}/auth/profile'),
            headers: await ApiConfig.jsonHeaders(auth: true),
            body: jsonEncode({'name': name, 'email': email}),
          )
          .timeout(_timeout);
      final data = _decode(res.body);
      if (res.statusCode == 200) return (true, 'Profile updated');
      return (false, _msg(data));
    } catch (_) {
      return (false, _networkError);
    }
  }

  // ======================= PRODUCTS =======================

  static Future<List<Item>> fetchMainItems() async {
    final res = await http
        .get(Uri.parse('${ApiConfig.baseUrl}/products'))
        .timeout(_timeout);
    return _items(res);
  }

  static Future<List<Item>> fetchEventItems(String eventTag) async {
    final encoded = Uri.encodeQueryComponent(eventTag);
    final res = await http
        .get(Uri.parse('${ApiConfig.baseUrl}/products?event=$encoded'))
        .timeout(_timeout);
    return _items(res);
  }

  static Future<List<Item>> fetchAllItems() async {
    final res = await http
        .get(Uri.parse('${ApiConfig.baseUrl}/products?all=true'))
        .timeout(_timeout);
    return _items(res);
  }

  // Admin — all send the JWT so the server's role gate passes.
  static Future<(bool, String)> createResource(
    Map<String, dynamic> data,
  ) async {
    try {
      final res = await http
          .post(
            Uri.parse('${ApiConfig.baseUrl}/products'),
            headers: await ApiConfig.jsonHeaders(auth: true),
            body: jsonEncode(data),
          )
          .timeout(_timeout);
      final body = _decode(res.body);
      if (res.statusCode == 200 || res.statusCode == 201) {
        return (true, 'Created');
      }
      return (false, _msg(body));
    } catch (_) {
      return (false, _networkError);
    }
  }

  static Future<(bool, String)> updateResource(
    int id,
    Map<String, dynamic> data,
  ) async {
    try {
      final res = await http
          .put(
            Uri.parse('${ApiConfig.baseUrl}/products/$id'),
            headers: await ApiConfig.jsonHeaders(auth: true),
            body: jsonEncode(data),
          )
          .timeout(_timeout);
      final body = _decode(res.body);
      if (res.statusCode == 200) return (true, 'Updated');
      return (false, _msg(body));
    } catch (_) {
      return (false, _networkError);
    }
  }

  static Future<bool> deleteResource(int id) async {
    try {
      final res = await http
          .delete(
            Uri.parse('${ApiConfig.baseUrl}/products/$id'),
            headers: await ApiConfig.jsonHeaders(auth: true),
          )
          .timeout(_timeout);
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  // ======================== ORDERS ========================

  // items: list of { 'productId': int, 'quantity': int }
  static Future<(bool, dynamic)> checkout(
    List<Map<String, dynamic>> items,
    String payment,
  ) async {
    try {
      final res = await http
          .post(
            Uri.parse('${ApiConfig.baseUrl}/orders/checkout'),
            headers: await ApiConfig.jsonHeaders(auth: true),
            body: jsonEncode({'items': items, 'payment': payment}),
          )
          .timeout(_timeout);
      final data = _decode(res.body);
      if (res.statusCode == 200 || res.statusCode == 201) {
        return (true, data['data']);
      }
      return (false, _msg(data));
    } catch (_) {
      return (false, _networkError);
    }
  }

  // ======================== HELPERS =======================

  static Map<String, dynamic> _decode(String body) {
    try {
      final d = jsonDecode(body);
      return d is Map<String, dynamic> ? d : {'data': d};
    } catch (_) {
      return {};
    }
  }

  static String _msg(Map<String, dynamic> data) =>
      (data['message'] ?? 'Request failed').toString();

  static List<Item> _items(http.Response res) {
    if (res.statusCode != 200) return [];
    final decoded = jsonDecode(res.body);
    final list = (decoded['data'] as List?) ?? [];
    return list
        .map((e) => Item.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
