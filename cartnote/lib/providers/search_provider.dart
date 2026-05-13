import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../services/api_service.dart';

class SearchProvider extends ChangeNotifier {
  final _api = ApiService();
  List<ProductModel> _results = [];
  bool _isLoading = false;
  String _error = '';

  List<ProductModel> get results => _results;
  bool get isLoading => _isLoading;
  String get error => _error;

  Future<void> search(String keyword) async {
    if (keyword.trim().isEmpty) {
      _results = [];
      notifyListeners();
      return;
    }
    _isLoading = true;
    _error = '';
    notifyListeners();
    try {
      _results = await _api.searchProducts(keyword);
    } catch (e) {
      _error = 'Gagal memuat produk. Coba lagi.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clear() {
    _results = [];
    _error = '';
    notifyListeners();
  }
}