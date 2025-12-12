// file: lib/Admin/detail_pengguna_page.dart

import 'package:flutter/material.dart';
import '../services/user_service.dart';
import '../models/user_model.dart';
import '../services/trash_service.dart'; 
import '../models/trash_model.dart'; 

class DetailPenggunaPage extends StatefulWidget {
  final int userId; 

  const DetailPenggunaPage({super.key, required this.userId});

  @override
  State<DetailPenggunaPage> createState() => _DetailPenggunaPageState();
}

class _DetailPenggunaPageState extends State<DetailPenggunaPage> {
  final UserService _userService = UserService();
  final TrashService _trashService = TrashService(); 
  
  late Future<UserModel> _futureUserDetail;
  late Future<List<TrashModel>> _futureTrashHistory; 

  final Color primaryBlue = const Color(0xFF1976D2);
  final Color lightBlue = const Color(0xFFE3F2FD);

  @override
  void initState() {
    super.initState();
    _futureUserDetail = _userService.getDetailMasyarakat(widget.userId);
    
    // Memanggil fungsi riwayat dari TrashService
    // Pastikan fungsi getTrashSoldByUserId ada di TrashService
    _futureTrashHistory = _trashService.getTrashSoldByUserId(widget.userId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F6F9),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        iconTheme: const IconThemeData(color: Colors.black87),
        title: const Row(
          children: [
            Text(
              "Bank ",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            Text(
              "Sampah",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xFF1976D2),
              ),
            ),
          ],
        ),
      ),
      body: FutureBuilder<UserModel>(
        future: _futureUserDetail,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  "Gagal memuat data pengguna: ${snapshot.error.toString().replaceFirst("Exception: ", "")}",
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red, fontSize: 16),
                ),
              ),
            );
          }

          if (!snapshot.hasData) {
            return const Center(child: Text("Data pengguna tidak ditemukan."));
          }

          final UserModel user = snapshot.data!;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // === Kartu Header Profil ===
                _buildHeaderCard(user),

                const SizedBox(height: 20),

                // === Kartu Detail Informasi & Penjualan ===
                _buildDetailCard(user),

                const SizedBox(height: 30),

                // Tombol kembali
                ElevatedButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back),
                  label: const Text("Kembali"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryBlue,
                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // Widget untuk Kartu Header Profil
  Widget _buildHeaderCard(UserModel user) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: lightBlue,
            child: const Icon(Icons.person, color: Color(0xFF1976D2), size: 35),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.name ?? "Nama Tidak Tersedia",
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                Text(
                  user.email ?? "-",
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Widget untuk Kartu Detail Informasi & Penjualan
  Widget _buildDetailCard(UserModel user) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ================= INFORMASI PENGGUNA =================
          const Text(
            "Informasi Pengguna",
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1976D2),
            ),
          ),
          const SizedBox(height: 12),
          _infoRow("ID Pengguna", user.id.toString()),
          _infoRow("Username", user.name ?? "-"),
          _infoRow("Role", user.role ?? "-"),
          _infoRow("Alamat", user.address ?? "Belum diisi"), 
          _infoRow("Poin Saat Ini", user.point?.toString() ?? "0"),

          const SizedBox(height: 16),
          const Divider(thickness: 1),
          const SizedBox(height: 16),

          // ================= RIWAYAT PENJUALAN SAMPAH (FutureBuilder) =================
          const Text(
            "Riwayat Penjualan Sampah",
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1976D2),
            ),
          ),
          const SizedBox(height: 10),

          FutureBuilder<List<TrashModel>>(
            future: _futureTrashHistory, 
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: CircularProgressIndicator(),
                ));
              }
              if (snapshot.hasError) {
                 return Center(child: Text('Gagal memuat riwayat: ${snapshot.error.toString().replaceFirst("Exception: ", "")}', style: const TextStyle(color: Colors.red)));
              }
              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const Center(child: Text("Pengguna ini belum menjual sampah."));
              }
              
              final List<TrashModel> history = snapshot.data!;
              
              // 🎯 PERBAIKAN ERROR: Menggunakan fold dengan konversi .toInt() yang aman
              
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // === Header Kolom ===
                  _itemHeaderRow(),
                  const Divider(),

                  // === List Data Sampah ===
            

                  const Divider(thickness: 1),
                  const SizedBox(height: 6),

                  // === Total Poin ===
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
  
  // Widget Header Kolom Penjualan
  Widget _itemHeaderRow() {
     return const Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text("Kategori", style: TextStyle(fontWeight: FontWeight.bold))),
          SizedBox(width: 50, child: Text("Berat", style: TextStyle(fontWeight: FontWeight.bold), textAlign: TextAlign.right)),
          SizedBox(width: 80, child: Text("Poin", style: TextStyle(fontWeight: FontWeight.bold), textAlign: TextAlign.right)),
        ],
      ),
    );
  }


  // Widget baris info pengguna
  Widget _infoRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            "$title:",
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(color: Colors.black87),
            ),
          ),
        ],
      ),
    );
  }

  // Widget baris item penjualan
  Widget _itemRow(String kategori, String berat, String poin) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text(kategori)),
          SizedBox(width: 50, child: Text(berat, textAlign: TextAlign.right)),
          SizedBox(width: 80, child: Text(poin, textAlign: TextAlign.right)),
        ],
      ),
    );
  }
}