import 'dart:math';

import '../data/datasources/local_inventory_datasource.dart';
import '../models/item_model.dart';

/// In-memory interactive demo backend used automatically when the Flutter web
/// app is hosted as a standalone preview without an external API_URL.
///
/// Supports full auth (demo user, demo admin, new registrations), profile edits,
/// full product CRUD, event filtering, and transactional stock checkout.
class DemoBackend {
  static final List<Item> _items =
      LocalInventoryDataSource().items.map(_clone).toList();

  static final List<Map<String, dynamic>> _users = [
    {
      'id': 1,
      'name': 'Admin',
      'email': 'admin@honkai.com',
      'password': 'admin123',
      'phone': '08123456789',
      'role': 'admin',
      'auth_type': 'local',
    },
    {
      'id': 2,
      'name': 'Trailblazer',
      'email': 'user@honkai.com',
      'password': 'user123',
      'phone': '08198765432',
      'role': 'user',
      'auth_type': 'local',
    },
  ];

  static int _nextItemId = 1000;
  static int _nextUserId = 3;

  static Item _clone(Item i) => Item(
        id: i.id,
        name: i.name,
        type: i.type,
        label: i.label,
        desc: i.desc,
        stock: i.stock,
        price: i.price,
        emoji: i.emoji,
        imagePath: i.imagePath,
        rarity: i.rarity,
        category: i.category,
        eventTag: i.eventTag,
      );

  static Map<String, dynamic> _publicUser(Map<String, dynamic> u) => {
        'id': u['id'],
        'name': u['name'],
        'email': u['email'],
        'phone': u['phone'] ?? '',
        'role': u['role'],
        'auth_type': u['auth_type'],
      };

  static Future<(bool, String)> registerUser(
    String name,
    String email,
    String password,
    String phone,
  ) async {
    await Future<void>.delayed(const Duration(milliseconds: 220));
    final cleanEmail = email.trim().toLowerCase();
    final exists = _users.any((u) => u['email'] == cleanEmail);
    if (exists) return (false, 'Email is already registered');

    _users.add({
      'id': _nextUserId++,
      'name': name.trim(),
      'email': cleanEmail,
      'password': password,
      'phone': phone.trim(),
      'role': 'user',
      'auth_type': 'local',
    });
    return (true, 'Registered');
  }

  static Future<(bool, dynamic)> loginUser(
    String email,
    String password,
  ) async {
    await Future<void>.delayed(const Duration(milliseconds: 220));
    final cleanEmail = email.trim().toLowerCase();
    final idx = _users.indexWhere(
      (u) => u['email'] == cleanEmail && u['password'] == password,
    );
    if (idx == -1) return (false, 'Invalid email or password');

    final user = _users[idx];
    return (
      true,
      {
        'token': 'demo-jwt-${user['role']}-${user['id']}',
        'user': _publicUser(user),
      }
    );
  }

  static Future<(bool, String)> updateUserProfile(
    int id,
    String name,
    String email,
  ) async {
    await Future<void>.delayed(const Duration(milliseconds: 180));
    final cleanEmail = email.trim().toLowerCase();
    final conflict =
        _users.any((u) => u['email'] == cleanEmail && u['id'] != id);
    if (conflict) return (false, 'Email is already in use by another account');

    final idx = _users.indexWhere((u) => u['id'] == id);
    if (idx == -1) return (false, 'User not found');

    _users[idx]['name'] = name.trim();
    _users[idx]['email'] = cleanEmail;
    return (true, 'Profile updated');
  }

  static Future<List<Item>> fetchMainItems() async {
    return _items.where((i) => i.eventTag == null).map(_clone).toList();
  }

  static Future<List<Item>> fetchEventItems(String eventTag) async {
    return _items.where((i) => i.eventTag == eventTag).map(_clone).toList();
  }

  static Future<List<Item>> fetchAllItems() async {
    return _items.map(_clone).toList();
  }

  static Future<(bool, String)> createResource(
    Map<String, dynamic> data,
  ) async {
    await Future<void>.delayed(const Duration(milliseconds: 180));
    final item = Item(
      id: _nextItemId++,
      name: (data['name'] ?? '').toString().trim(),
      type: (data['type'] ?? 'resource').toString(),
      label: (data['label'] ?? 'RES').toString(),
      desc: (data['description'] ?? '').toString(),
      stock: (data['stock'] as int?) ?? 0,
      price: (data['price'] as int?) ?? 0,
      emoji: (data['emoji'] ?? '✦').toString(),
      imagePath: data['imagePath'] as String?,
      rarity: (data['rarity'] ?? '4-star').toString(),
      category: (data['category'] ?? 'RESOURCE').toString(),
      eventTag: data['eventTag'] as String?,
    );
    _items.insert(0, item);
    return (true, 'Created');
  }

  static Future<(bool, String)> updateResource(
    int id,
    Map<String, dynamic> data,
  ) async {
    await Future<void>.delayed(const Duration(milliseconds: 180));
    final idx = _items.indexWhere((i) => i.id == id);
    if (idx == -1) return (false, 'Product not found');

    final prev = _items[idx];
    _items[idx] = Item(
      id: id,
      name: (data['name'] ?? prev.name).toString().trim(),
      type: (data['type'] ?? prev.type).toString(),
      label: (data['label'] ?? prev.label).toString(),
      desc: (data['description'] ?? prev.desc).toString(),
      stock: (data['stock'] as int?) ?? prev.stock,
      price: (data['price'] as int?) ?? prev.price,
      emoji: (data['emoji'] ?? prev.emoji).toString(),
      imagePath: data.containsKey('imagePath')
          ? data['imagePath'] as String?
          : prev.imagePath,
      rarity: (data['rarity'] ?? prev.rarity).toString(),
      category: (data['category'] ?? prev.category).toString(),
      eventTag: data.containsKey('eventTag')
          ? data['eventTag'] as String?
          : prev.eventTag,
    );
    return (true, 'Updated');
  }

  static Future<bool> deleteResource(int id) async {
    await Future<void>.delayed(const Duration(milliseconds: 150));
    final before = _items.length;
    _items.removeWhere((i) => i.id == id);
    return _items.length < before;
  }

  static Future<(bool, dynamic)> checkout(
    List<Map<String, dynamic>> items,
    String payment,
  ) async {
    await Future<void>.delayed(const Duration(milliseconds: 220));
    if (items.isEmpty) return (false, 'Cart is empty');

    int total = 0;
    for (final line in items) {
      final productId = line['productId'] as int?;
      final qty = (line['quantity'] as int?) ?? 0;
      final idx = _items.indexWhere((i) => i.id == productId);
      if (idx == -1) return (false, 'Product not found');
      if (qty < 1 || _items[idx].stock < qty) {
        return (false, 'Not enough stock for ${_items[idx].name}');
      }
      total += _items[idx].price * qty;
    }

    for (final line in items) {
      final productId = line['productId'] as int?;
      final qty = (line['quantity'] as int?) ?? 0;
      final idx = _items.indexWhere((i) => i.id == productId);
      if (idx != -1) _items[idx].stock -= qty;
    }

    final code = 'HSR-DEMO-${1000 + Random().nextInt(9000)}';
    return (
      true,
      {
        'orderCode': code,
        'totalPrice': total,
        'payment': payment,
        'status': 'paid',
      }
    );
  }
}
