import 'package:flutter/foundation.dart';

import '../models/item.dart';
import '../services/item_service.dart';

class ItemsStore extends ChangeNotifier {
  ItemsStore(this._service);

  final ItemService _service;
  Future<List<Item>>? itemsFuture;

  // DummyJSON simulates write requests without permanently changing its
  // shared database. These overlays keep this app's UI consistent in-session.
  final Map<int, Item> _createdItems = {};
  final Map<int, Item> _updatedItems = {};
  final Set<int> _deletedIds = {};

  Future<List<Item>> refresh() {
    itemsFuture = _service.fetchItems().then((serverItems) {
      final merged = <int, Item>{};
      for (final item in serverItems) {
        if (_deletedIds.contains(item.id)) continue;
        merged[item.id] = _updatedItems[item.id] ?? item;
      }
      for (final item in _createdItems.values) {
        if (!_deletedIds.contains(item.id)) merged[item.id] = item;
      }
      return merged.values.toList();
    });
    notifyListeners();
    return itemsFuture!;
  }

  Future<Item> getItem(int id) async {
    if (_deletedIds.contains(id)) {
      throw Exception('This item has been deleted.');
    }
    if (_createdItems.containsKey(id)) return _createdItems[id]!;
    if (_updatedItems.containsKey(id)) return _updatedItems[id]!;
    return _service.fetchItem(id);
  }

  Future<void> create(Item item) async {
    final created = await _service.createItem(item);
    _createdItems[created.id] = created;
    _deletedIds.remove(created.id);
    await refresh();
  }

  Future<void> update(Item item) async {
    final updated = await _service.updateItem(item);
    if (_createdItems.containsKey(item.id)) {
      _createdItems[item.id] = updated;
    } else {
      _updatedItems[item.id] = updated;
    }
    await refresh();
  }

  Future<void> delete(int id) async {
    await _service.deleteItem(id);
    _createdItems.remove(id);
    _updatedItems.remove(id);
    _deletedIds.add(id);
    await refresh();
  }

  @override
  void dispose() {
    _service.dispose();
    super.dispose();
  }
}
