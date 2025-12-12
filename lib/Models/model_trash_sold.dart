// model/trash_sold_model.dart

import 'model_user.dart'; // IMPORT User Model kamu di sini

// ---------------------------------------------------------------------------
// 1. MODEL UNTUK TRANSAKSI (My Trash Sold)
// ---------------------------------------------------------------------------
class TrashSoldModel {
  final int id;
  final String trashType;
  final double weight;
  final int price; // Di JSON tidak ada, kita akan default ke 0
  final String date;
  final String status;

  TrashSoldModel({
    required this.id,
    required this.trashType,
    required this.weight,
    required this.price,
    required this.date,
    required this.status,
  });

  factory TrashSoldModel.fromJson(Map<String, dynamic> json) {
    return TrashSoldModel(
      id: json['id'],
      trashType: json['trash_type'] ?? '-',
      // Handle angka weight (int/double)
      weight: double.tryParse(json['weight'].toString()) ?? 0.0,
      
      // JSON Anda TIDAK punya price/point, jadi kita kasih 0 agar tidak error
      price: int.tryParse(json['price'].toString()) ?? 
             int.tryParse(json['point'].toString()) ?? 0,
      
      date: json['created_at'] ?? '-',
      status: json['status'] ?? 'Selesai', // Default status jika tidak ada
    );
  }
}

// ---------------------------------------------------------------------------
// 2. MODEL UNTUK LEADERBOARD
// ---------------------------------------------------------------------------
class LeaderboardModel {
  // Kita reuse UserModel agar tidak tulis ulang name, email, dll
  final UserModel user; 
  final int point;
  final int totalTrashSold;

  LeaderboardModel({
    required this.user,
    required this.point,
    required this.totalTrashSold,
  });

  factory LeaderboardModel.fromJson(Map<String, dynamic> json) {
    return LeaderboardModel(
      // TEKNIK KOMPOSISI:
      // Kita lempar JSON yang sama ke UserModel.
      // UserModel akan ambil id, name, email. 
      // LeaderboardModel ambil sisanya.
      user: UserModel.fromJson(json),
      
      // Parsing data khusus leaderboard
      point: json['point'] is int ? json['point'] : int.tryParse(json['point'].toString()) ?? 0,
      // Mengatasi data "80" (string) menjadi int
      totalTrashSold: int.tryParse(json['trashsold'].toString()) ?? 0,
    );
  }
}