// file: lib/services/admin_dashboard_service.dart

import 'dart:async';
import 'order_service.dart';
import 'trash_service.dart';
import 'user_service.dart';

class AdminDashboardService {
  final UserService _userService = UserService();
  final TrashService _trashService = TrashService();
  final OrderService _orderService = OrderService();

  Future<Map<String, String>> fetchDashboardData() async {
    // Gunakan Future.wait untuk memanggil semua service secara paralel
    final results = await Future.wait([
      _getTotalMasyarakat(),       // Dari UserService
      _getTotalBeratSampah(),      // Dari TrashService
      _getTotalPoin(),             // Dari UserService
      _getTotalPesananPending(),   // Dari OrderService
    ]);

    return {
      "totalNasabah": results[0],
      "totalSampahKg": results[1],
      "totalPoin": results[2],
      "totalPesananPending": results[3],
    };
  }

  // --- Helper Functions untuk Ekstraksi Data ---

  // 1. Ambil Total User dengan Role 'Masyarakat'
  Future<String> _getTotalMasyarakat() async {
    try {
      final users = await _userService.getMasyarakat();
      // Asumsi getMasyarakat hanya mengembalikan user yang rolenya 'masyarakat'
      return users.length.toString(); 
    } catch (e) {
      print("Error fetching Masyarakat: $e");
      return "N/A";
    }
  }

  // 2. Ambil Total Berat Sampah (Agregasi dari data Trash Sold)
  Future<String> _getTotalBeratSampah() async {
    try {
      final trashList = await _trashService.getAllTrashSold();
      // Asumsi TrashModel memiliki properti 'weight' (int atau num)
      final totalWeight = trashList.fold<int>(0, (sum, item) => sum + (item.weight ?? 0));
      return "${totalWeight.toString()} Kg";
    } catch (e) {
      print("Error fetching Total Sampah: $e");
      return "N/A";
    }
  }

  // 3. Ambil Total Poin (Agregasi dari semua user)
  Future<String> _getTotalPoin() async {
    try {
      final users = await _userService.getLeaderboardPoin();
      // Asumsi UserModel memiliki properti 'point' (int atau num)
      final totalPoin = users.fold<int>(0, (sum, user) => sum + (user.point ?? 0));
      // Format poin menjadi string dengan pemisah ribuan (contoh sederhana)
      return totalPoin.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.');
    } catch (e) {
      print("Error fetching Total Poin: $e");
      return "N/A";
    }
  }

  // 4. Ambil Total Order Daur Ulang yang statusnya 'Pending'
  // Asumsi: Fungsi ini berada di kelas yang memiliki akses ke OrderService _orderService
Future<String> _getTotalPesananPending() async {
    int totalPending = 0;

    try {
        // 1. Ambil dan hitung Pesanan Pending (Daur Ulang)
        final recycleOrders = await _orderService.getAllRecycleOrders();
        final pendingRecycleCount = recycleOrders
            .where((order) => order.status.toLowerCase() == 'pending')
            .length;
        
        totalPending += pendingRecycleCount;

    } catch (e) {
        print("Warning: Gagal fetching Pesanan Pending Daur Ulang: $e");
        // Kita lanjutkan proses, asumsikan count = 0 untuk jenis ini
    }

    try {
        // 2. Ambil dan hitung Pesanan Pending (Jasa Kebersihan)
        // Catatan: Fungsi ini sudah difilter di service pada revisi sebelumnya,
        // tetapi kita tetap melakukan filter lokal untuk keamanan.
        final trashRequests = await _orderService.getTakeTrashRequests();
        final pendingTrashCount = trashRequests
            .where((request) => request.status.toLowerCase() == 'pending')
            .length;
            
        totalPending += pendingTrashCount;

    } catch (e) {
        print("Warning: Gagal fetching Pesanan Pending Jasa Kebersihan: $e");
        // Kita lanjutkan proses, asumsikan count = 0 untuk jenis ini
    }

    // 3. Kembalikan total gabungan
    if (totalPending == 0 && totalPending < 0) { // Jika semua fetch gagal
        return "N/A";
    }
    
    return totalPending.toString();
}
}