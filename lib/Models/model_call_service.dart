import 'package:bank_sampah/Models/model_user.dart'; // 1. Pastikan import ini ada

class CallServiceModel {
  final int id;
  final int userId;
  final String type; // 2. Baru: Menampung 'angkutsampah' atau 'daurulang'
  final String takeLocation;
  final String additionalNote;
  final String createdAt;
  final String updatedAt;
  final UserModel? user; // 3. Baru: Data user lengkap (Nested JSON)

  CallServiceModel({
    required this.id,
    required this.userId,
    required this.type,
    required this.takeLocation,
    required this.additionalNote,
    required this.createdAt,
    required this.updatedAt,
    this.user, // Bisa null jika backend tidak mengirim data user
  });

  factory CallServiceModel.fromJson(Map<String, dynamic> json) {
    return CallServiceModel(
      // Menggunakan casting atau null coalescing (??) agar aman dari crash
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      userId: json['user_id'] is int ? json['user_id'] : int.parse(json['user_id'].toString()),
      
      type: json['type'] ?? '', // Default string kosong jika null
      takeLocation: json['take_location'] ?? '',
      additionalNote: json['additional_note'] ?? '',
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
      
      // Parsing Nested Object (User)
      // Jika json['user'] ada isinya, ubah jadi UserModel. Jika tidak, set null.
      user: json['user'] != null ? UserModel.fromJson(json['user']) : null,
    );
  }
}