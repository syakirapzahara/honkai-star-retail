import '../../api/api.dart';
import '../../models/item_model.dart';
import '../datasources/local_inventory_datasource.dart';

// Repository = the one place the app asks for inventory. It talks to the
// backend API first, and falls back to the bundled local list only if the
// network call fails (so the app still shows something offline / in demos).
class InventoryRepository {
  final LocalInventoryDataSource _fallback;

  InventoryRepository(this._fallback);

  Future<List<Item>> getItems() async {
    try {
      return await Api.fetchAllItems();
    } catch (_) {
      return List.from(_fallback.items);
    }
  }

  Future<List<Item>> getMainItems() async {
    try {
      final items = await Api.fetchMainItems();
      if (items.isNotEmpty) return items;
    } catch (_) {/* fall through */}
    return _fallback.items.where((i) => i.eventTag == null).toList();
  }

  Future<List<Item>> getEventItems(String eventTag) async {
    try {
      final items = await Api.fetchEventItems(eventTag);
      if (items.isNotEmpty) return items;
    } catch (_) {/* fall through */}
    return _fallback.items.where((i) => i.eventTag == eventTag).toList();
  }

  // Admin writes go straight to the server, then callers reload the list.
  Future<bool> addItem(Item item) async {
    final (ok, _) = await Api.createResource(item.toJson());
    return ok;
  }

  Future<bool> updateItem(Item item) async {
    final (ok, _) = await Api.updateResource(item.id, item.toJson());
    return ok;
  }

  Future<bool> deleteItem(int id) async {
    return Api.deleteResource(id);
  }
}
