import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/shopping_list_model.dart';
import '../models/cart_item_model.dart';
import '../models/history_model.dart';

class SupabaseService {
  final _db = Supabase.instance.client;

  // ── AUTH ──────────────────────────────────────────
  Future<AuthResponse> signUp(
      String email, String password, String username) async {
    return await _db.auth.signUp(
      email: email,
      password: password,
      data: {'username': username},
    );
  }

  Future<AuthResponse> signIn(String email, String password) async {
    return await _db.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  Future<void> signOut() async => await _db.auth.signOut();

  User? get currentUser => _db.auth.currentUser;

  String get username =>
      _db.auth.currentUser?.userMetadata?['username'] ?? 'User';

  // ── SHOPPING LISTS ────────────────────────────────
  Future<List<ShoppingListModel>> getLists() async {
    final res = await _db
        .from('shopping_lists')
        .select()
        .eq('user_id', currentUser!.id)
        .eq('is_completed', false)
        .order('created_at', ascending: false);
    return (res as List)
        .map((e) => ShoppingListModel.fromJson(e))
        .toList();
  }

  Future<ShoppingListModel> createList(
      String title, DateTime? deadline) async {
    final res = await _db
        .from('shopping_lists')
        .insert({
          'user_id': currentUser!.id,
          'title': title,
          'deadline':
              deadline?.toIso8601String().split('T').first,
          'is_completed': false,
        })
        .select()
        .single();
    return ShoppingListModel.fromJson(res);
  }

  Future<void> deleteList(String listId) async {
    await _db
        .from('shopping_lists')
        .delete()
        .eq('id', listId);
  }

  // ── CART ITEMS ────────────────────────────────────
  Future<List<CartItemModel>> getCartItems(String listId) async {
    final res = await _db
        .from('cart_items')
        .select()
        .eq('list_id', listId)
        .order('created_at');
    return (res as List)
        .map((e) => CartItemModel.fromJson(e))
        .toList();
  }

  Future<CartItemModel> addCartItem(CartItemModel item) async {
    final res = await _db
        .from('cart_items')
        .insert(item.toJson())
        .select()
        .single();
    return CartItemModel.fromJson(res);
  }

  Future<void> updateCartItem(CartItemModel item) async {
    await _db
        .from('cart_items')
        .update({
          'product_name': item.productName,
          'quantity': item.quantity,
          'price_estimate': item.priceEstimate,
          'note': item.note,
        })
        .eq('id', item.id);
  }

  Future<void> toggleChecked(String itemId, bool val) async {
    await _db
        .from('cart_items')
        .update({'is_checked': val})
        .eq('id', itemId);
  }

  Future<void> deleteCartItem(String itemId) async {
    await _db.from('cart_items').delete().eq('id', itemId);
  }

  // ── COMPLETE LIST → HISTORY ───────────────────────
  Future<void> completeList(
      ShoppingListModel list, List<CartItemModel> items) async {
    final snapshot = items.map((i) => i.toJson()).toList();
    final checked = items.where((i) => i.isChecked).length;
    final total = items
        .where((i) => i.isChecked)
        .fold<double>(
            0, (s, i) => s + (i.priceEstimate * i.quantity));

    await _db.from('shopping_history').insert({
      'user_id': currentUser!.id,
      'list_title': list.title,
      'total_items': items.length,
      'checked_items': checked,
      'total_spent': total,
      'items_snapshot': snapshot,
      'completed_at': DateTime.now().toIso8601String(),
    });

    await _db
        .from('shopping_lists')
        .update({'is_completed': true})
        .eq('id', list.id);
  }

  // ── HISTORY ───────────────────────────────────────
  Future<List<HistoryModel>> getHistory() async {
    final res = await _db
        .from('shopping_history')
        .select()
        .eq('user_id', currentUser!.id)
        .order('completed_at', ascending: false);
    return (res as List)
        .map((e) => HistoryModel.fromJson(e))
        .toList();
  }
}