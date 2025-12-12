// file: lib/models/recycle_order_model.dart

import 'user_model.dart'; // Import model user yang baru

class OrderModel {
  final int id;
  final String type;
  final String takeLocation;
  final String additionalNote;
  final String status;
  final int userId;
  final int? officerId; 
  final UserModel user; // ➡️ Properti baru: Objek User

  OrderModel({
    required this.id,
    required this.type,
    required this.takeLocation,
    required this.additionalNote,
    required this.status,
    required this.userId,
    this.officerId,
    required this.user, 
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['id'] as int,
      type: json['type'] as String,
      takeLocation: json['take_location'] as String? ?? 'Lokasi tidak tersedia',
      additionalNote: json['additional_note'] as String? ?? 'Tidak ada catatan',
      status: json['status'] as String,
      userId: json['user_id'] as int,
      officerId: json['officer_id'] as int?, 
      
      // ➡️ Mengurai objek 'user' ke dalam UserModel
      user: UserModel.fromJson(json['user']),
    );
  }
}