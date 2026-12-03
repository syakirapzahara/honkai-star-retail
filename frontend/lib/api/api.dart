// HTTP client for the Honkai Star Retail backend.
//
// Every call returns a typed result so the UI can show a real error message
// instead of silently failing. Admin + checkout calls send the JWT.

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:google_sign_in/google_sign_in.dart';

import 'api_config.dart';
import '../models/item_model.dart';

class Api {
  // ========================= AUTH =========================

  static Future<(bool, String)> registerUser(
    String name,
    String email,
    String password,
    String phone,
  ) async {
    final res = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/auth/register'),
      headers: await ApiConfig.jsonHeaders(),
      body: jsonEncode({
        'name': name,
        'email': email,
        'password': password,
        'phone': phone,
      }),
    );
    final data = _decode(res.body);
    if (res.statusCode == 200 || res.statusCode == 201) return (true, ' ');
    return (false, _msg(data));
  }

  static Future<(bool, dynamic)> loginUser(String email, String password) async {
    final res = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/auth/login'),
      headers: await ApiConfig.jsonHeaders(),
      body: jsonEncode({'email': email, 'password': password}),
    );
    final data = _decode(res.body);
    if (res.statusCode == 200) return (true, data);
    return (false, _msg(data));
  }

  static Future<(bool, dynamic)> loginWithGoogle() async {
    try {
      final googleUser = await GoogleSignIn(
        scopes: ['email', 'profile'],
        clientId:
            '48148865519-gat83j38rgpvhmstnjogvdj8mrjse4r5.apps.googleusercontent.com',
      ).signIn();

      if (googleUser == null) return (false, 'User cancelled login');

      final res = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/auth/google'),
        headers: await ApiConfig.jsonHeaders(),
        body: jsonEncode({
          'email': googleUser.email,
          'name': googleUser.displayName,
        }),
      );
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
    // id comes from the token on the server; we only send the new values.
    final res = await http.put(
      Uri.parse('${ApiConfig.baseUrl}/auth/profile'),
      headers: await ApiConfig.jsonHeaders(auth: true),
      body: jsonEncode({'name': name, 'email': email}),
    );
    final data = _decode(res.body);
    if (res.statusCode == 200) return (true, 'Profile updated');
    return (false, _msg(data));
  }

  // ======================= PRODUCTS =======================

  static Future<List<Item>> fetchMainItems() async {
    final res = await http.get(Uri.parse('${ApiConfig.baseUrl}/products'));
    return _items(res);
  }

  static Future<List<Item>> fetchEventItems(String eventTag) async {
    final res = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/products?event=$eventTag'),
    );
    return _items(res);
  }

  static Future<List<Item>> fetchAllItems() async {
    final res = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/products?all=true'),
    );
    return _items(res);
  }

  // Admin — all send the JWT so the server's role gate passes.
  static Future<(bool, String)> createResource(Map<String, dynamic> data) async {
    final res = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/products'),
      headers: await ApiConfig.jsonHeaders(auth: true),
      body: jsonEncode(data),
    );
    final body = _decode(res.body);
    if (res.statusCode == 200 || res.statusCode == 201) return (true, 'Created');
    return (false, _msg(body));
  }

  static Future<(bool, String)> updateResource(int id, Map<String, dynamic> data) async {
    final res = await http.put(
      Uri.parse('${ApiConfig.baseUrl}/products/$id'),
      headers: await ApiConfig.jsonHeaders(auth: true),
      body: jsonEncode(data),
    );
    final body = _decode(res.body);
    if (res.statusCode == 200) return (true, 'Updated');
    return (false, _msg(body));
  }

  static Future<bool> deleteResource(int id) async {
    final res = await http.delete(
      Uri.parse('${ApiConfig.baseUrl}/products/$id'),
      headers: await ApiConfig.jsonHeaders(auth: true),
    );
    return res.statusCode == 200;
  }

  // ======================== ORDERS ========================

  // items: list of { 'productId': int, 'quantity': int }
  static Future<(bool, dynamic)> checkout(
    List<Map<String, dynamic>> items,
    String payment,
  ) async {
    final res = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/orders/checkout'),
      headers: await ApiConfig.jsonHeaders(auth: true),
      body: jsonEncode({'items': items, 'payment': payment}),
    );
    final data = _decode(res.body);
    if (res.statusCode == 200 || res.statusCode == 201) return (true, data['data']);
    return (false, _msg(data));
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
