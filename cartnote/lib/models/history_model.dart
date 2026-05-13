class HistoryModel {
  final String id;
  final String userId;
  final String listTitle;
  final int totalItems;
  final int checkedItems;
  final double totalSpent;
  final List<dynamic> itemsSnapshot;
  final DateTime completedAt;

  HistoryModel({
    required this.id,
    required this.userId,
    required this.listTitle,
    required this.totalItems,
    required this.checkedItems,
    required this.totalSpent,
    required this.itemsSnapshot,
    required this.completedAt,
  });

  factory HistoryModel.fromJson(Map<String, dynamic> json) {
    return HistoryModel(
      id: json['id'],
      userId: json['user_id'],
      listTitle: json['list_title'] ?? '',
      totalItems: json['total_items'] ?? 0,
      checkedItems: json['checked_items'] ?? 0,
      totalSpent:
          double.tryParse(json['total_spent'].toString()) ?? 0,
      itemsSnapshot: json['items_snapshot'] ?? [],
      completedAt: DateTime.parse(json['completed_at']),
    );
  }
}