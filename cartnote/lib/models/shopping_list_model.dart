class ShoppingListModel {
  final String id;
  final String userId;
  final String title;
  final DateTime? deadline;
  final bool isCompleted;
  final DateTime createdAt;

  ShoppingListModel({
    required this.id,
    required this.userId,
    required this.title,
    this.deadline,
    required this.isCompleted,
    required this.createdAt,
  });

  factory ShoppingListModel.fromJson(Map<String, dynamic> json) {
    return ShoppingListModel(
      id: json['id'],
      userId: json['user_id'],
      title: json['title'],
      deadline: json['deadline'] != null
          ? DateTime.parse(json['deadline'])
          : null,
      isCompleted: json['is_completed'] ?? false,
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() => {
        'user_id': userId,
        'title': title,
        'deadline': deadline?.toIso8601String().split('T').first,
        'is_completed': isCompleted,
      };
}