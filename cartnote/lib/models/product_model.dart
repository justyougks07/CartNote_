class ProductModel {
  final String id;
  final String name;
  final String brand;
  final String imageUrl;
  final String barcode;
  final String category;

  ProductModel({
    required this.id,
    required this.name,
    required this.brand,
    required this.imageUrl,
    required this.barcode,
    required this.category,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['_id']?.toString() ?? '',
      name: json['product_name']?.toString() ?? '',
      brand: json['brands']?.toString() ?? '',
      imageUrl: json['image_url']?.toString() ?? '',
      barcode: json['code']?.toString() ?? '',
      category: json['categories']?.toString().split(',').first ?? '',
    );
  }
}