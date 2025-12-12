class TrashModel {
  final int id;
  final String trashType;
  final int weight;
  final String createdAt;
  final String updatedAt;
  final int userId;
  final int officer;

  TrashModel({
    required this.id,
    required this.trashType,
    required this.weight,
    required this.createdAt,
    required this.updatedAt,
    required this.userId,
    required this.officer,
  });

  factory TrashModel.fromJson(Map<String, dynamic> json) {
    return TrashModel(
      id: json['id'],
      trashType: json['trash_type'],
      weight: json['weight'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
      userId: json['user_id'],
      officer: json['officer'],
    );
  }
}
