import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product_model.dart';

class ApiService {
  Future<List<ProductModel>> searchProducts(
      String keyword) async {
    if (keyword.trim().isEmpty) return [];

    final url = Uri.parse(
      'https://world.openfoodfacts.org/api/v2/search'
      '?categories_tags_en=${Uri.encodeComponent(keyword)}'
      '&fields=product_name,brands,image_url,code,categories'
      '&page_size=20',
    );

    try {
      final response = await http.get(url);

      print('STATUS: ${response.statusCode}');
      print(response.body);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        final List products =
            data['products'] ?? [];

        return products
            .map((e) => ProductModel.fromJson(e))
            .where((e) => e.name.isNotEmpty)
            .toList();
      }

      return [];
    } catch (e) {
      print('ERROR API: $e');
      return [];
    }
  }
}