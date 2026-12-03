import 'package:flutter/material.dart';
import '../models/item_model.dart';
import '../data/repositories/inventory_repository.dart';

// Holds the catalogue the UI shows and talks to the repository (which talks
// to the backend). After any admin write or a checkout, it reloads from the
// server so the screen always reflects real data.
class InventoryProvider extends ChangeNotifier {
  final InventoryRepository _repository;
  List<Item> _items = [];
  bool _isLoading = false;

  InventoryProvider(this._repository) {
    loadMainItems();
  }

  List<Item> get items => _items;
  bool get isLoading => _isLoading;

  Future<void> loadItems() async {
    _isLoading = true;
    notifyListeners();
    _items = await _repository.getItems();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadMainItems() async {
    _isLoading = true;
    notifyListeners();
    _items = await _repository.getMainItems();
    _isLoading = false;
    notifyListeners();
  }

  Future<List<Item>> loadEventItems(String eventTag) async {
    return _repository.getEventItems(eventTag);
  }

  Future<bool> addItem(Item item) async {
    final ok = await _repository.addItem(item);
    if (ok) await loadMainItems();
    return ok;
  }

  Future<bool> updateItem(Item updatedItem) async {
    final ok = await _repository.updateItem(updatedItem);
    if (ok) await loadMainItems();
    return ok;
  }

  Future<bool> deleteItem(int id) async {
    final ok = await _repository.deleteItem(id);
    if (ok) await loadMainItems();
    return ok;
  }

  // Called after a successful order so stock numbers refresh from the server
  // (the backend already decremented stock inside the checkout transaction).
  Future<void> refreshAfterOrder() async {
    await loadMainItems();
  }
}
