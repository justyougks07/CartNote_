import 'package:flutter/material.dart';
import '../models/shopping_list_model.dart';
import '../models/cart_item_model.dart';
import '../models/product_model.dart';
import '../services/supabase_service.dart';

class CartProvider extends ChangeNotifier {
  final _service = SupabaseService();

  List<ShoppingListModel> _lists = [];
  List<CartItemModel> _items = [];
  ShoppingListModel? _activeList;
  bool _isLoading = false;

  List<ShoppingListModel> get lists => _lists;
  List<CartItemModel> get items => _items;
  ShoppingListModel? get activeList => _activeList;
  bool get isLoading => _isLoading;

  int get totalItems => _items.length;
  int get checkedItems => _items.where((i) => i.isChecked).length;
  double get totalEstimate => _items.fold(
      0, (s, i) => s + (i.priceEstimate * i.quantity));
  double get progress =>
      totalItems == 0 ? 0 : checkedItems / totalItems;

  Future<void> loadLists() async {
    _isLoading = true;
    notifyListeners();
    try {
      _lists = await _service.getLists();
      if (_lists.isNotEmpty && _activeList == null) {
        await setActiveList(_lists.first);
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> setActiveList(ShoppingListModel list) async {
    _activeList = list;
    _items = await _service.getCartItems(list.id);
    notifyListeners();
  }

  Future<void> createList(String title, DateTime? deadline) async {
    final newList = await _service.createList(title, deadline);
    _lists.insert(0, newList);
    await setActiveList(newList);
    notifyListeners();
  }

  Future<void> addFromProduct(
  ProductModel product, {
  int quantity = 1,
  double price = 0,
}) async {
  if (_activeList == null) return;

  final item = CartItemModel(
    id: '',
    listId: _activeList!.id,
    productName: product.name,
    brand: product.brand,
    imageUrl: product.imageUrl,
    barcode: product.barcode,
    quantity: quantity,
    priceEstimate: price,
    createdAt: DateTime.now(),
  );

  final saved = await _service.addCartItem(item);

  _items.add(saved);

  notifyListeners();
}

  Future<void> addManualItem(String name) async {
    if (_activeList == null) return;
    final item = CartItemModel(
      id: '',
      listId: _activeList!.id,
      productName: name,
      createdAt: DateTime.now(),
    );
    final saved = await _service.addCartItem(item);
    _items.add(saved);
    notifyListeners();
  }

  Future<void> toggleItem(CartItemModel item) async {
    await _service.toggleChecked(item.id, !item.isChecked);
    final idx = _items.indexWhere((i) => i.id == item.id);
    if (idx != -1) {
      _items[idx].isChecked = !item.isChecked;
      notifyListeners();
    }
  }

  Future<void> updateItem(CartItemModel item) async {
    await _service.updateCartItem(item);
    final idx = _items.indexWhere((i) => i.id == item.id);
    if (idx != -1) {
      _items[idx] = item;
      notifyListeners();
    }
  }

  Future<void> deleteItem(String itemId) async {
    await _service.deleteCartItem(itemId);
    _items.removeWhere((i) => i.id == itemId);
    notifyListeners();
  }

  Future<void> completeList() async {
    if (_activeList == null) return;
    await _service.completeList(_activeList!, _items);
    _lists.removeWhere((l) => l.id == _activeList!.id);
    _activeList = _lists.isNotEmpty ? _lists.first : null;
    _items = _activeList != null
        ? await _service.getCartItems(_activeList!.id)
        : [];
    notifyListeners();
  }

  Future<void> deleteList(String listId) async {
    await _service.deleteList(listId);
    _lists.removeWhere((l) => l.id == listId);
    if (_activeList?.id == listId) {
      _activeList = _lists.isNotEmpty ? _lists.first : null;
      _items = _activeList != null
          ? await _service.getCartItems(_activeList!.id)
          : [];
    }
    notifyListeners();
  }
}