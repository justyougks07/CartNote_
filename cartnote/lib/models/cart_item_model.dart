class CartItemModel {
  final String id;
  final String listId;
  String productName;
  String brand;
  String imageUrl;
  String barcode;
  int quantity;
  double priceEstimate;
  bool isChecked;
  String note;
  final DateTime createdAt;

  CartItemModel({
    required this.id,
    required this.listId,
    required this.productName,
    this.brand = '',
    this.imageUrl = '',
    this.barcode = '',
    this.quantity = 1,
    this.priceEstimate = 0,
    this.isChecked = false,
    this.note = '',
    required this.createdAt,
  });

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    return CartItemModel(
      id: json['id'],
      listId: json['list_id'],
      productName: json['product_name'] ?? '',
      brand: json['brand'] ?? '',
      imageUrl: json['image_url'] ?? '',
      barcode: json['barcode'] ?? '',
      quantity: json['quantity'] ?? 1,
      priceEstimate:
          double.tryParse(json['price_estimate'].toString()) ?? 0,
      isChecked: json['is_checked'] ?? false,
      note: json['note'] ?? '',
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() => {
        'list_id': listId,
        'product_name': productName,
        'brand': brand,
        'image_url': imageUrl,
        'barcode': barcode,
        'quantity': quantity,
        'price_estimate': priceEstimate,
        'is_checked': isChecked,
        'note': note,
      };
}