import 'package:flutter/material.dart';

// Widget Header yang dapat digunakan kembali
class CustomHeader extends StatelessWidget implements PreferredSizeWidget {
  const CustomHeader({super.key});

  @override
  Widget build(BuildContextcontext) {
    return AppBar(
      // Mengatur latar belakang menjadi putih agar sesuai dengan gambar
      backgroundColor: Colors.white,
      // Menghilangkan bayangan (shadow) di bawah AppBar
      elevation: 0,
      // Konten di dalam AppBar
      title: Row(
        mainAxisSize: MainAxisSize.min, // Agar Row tidak mengambil seluruh lebar
        children: [
          // Ikon/Logo Bank Sampahku (gunakan ikon kerucut daur ulang hijau)
          // Asumsi: Ikon ini mirip dengan yang ada di gambar (ikon daur ulang hijau)
          const Icon(
            Icons.recycling, // Ikon daur ulang yang tersedia di Material Icons
            color: Color(0xFF4CAF50), // Warna hijau yang cerah (mirip dengan ikon di gambar)
            size: 30,
          ),
          const SizedBox(width: 8), // Memberi sedikit jarak
          // Teks "Bank Sampahku"
          const Text(
            'Bank Sampahku',
            style: TextStyle(
              color: Colors.black, // Warna teks hitam
              fontWeight: FontWeight.bold, // Teks tebal
              fontSize: 20,
            ),
          ),
        ],
      ),
      // Jika ingin ada ikon menu di kiri, bisa menggunakan 'leading'
      // leading: IconButton(
      //   icon: const Icon(Icons.menu),
      //   onPressed: () {},
      // ),
      // Jika ada aksi di kanan (misalnya ikon notifikasi), gunakan 'actions'
      // actions: [
      //   IconButton(
      //     icon: const Icon(Icons.notifications),
      //     onPressed: () {},
      //   ),
      // ],
    );
  }

  // Penting: Implementasi preferredSize untuk AppBar agar berfungsi dengan baik
  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}