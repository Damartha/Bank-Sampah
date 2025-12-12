// file: lib/Admin/nasabah_page.dart

import 'package:flutter/material.dart';
import '../services/user_service.dart';
import '../models/user_model.dart';
import 'detail_pengguna.dart';
import '../Admin/beranda_admin.dart';

class NasabahPage extends StatefulWidget {
  const NasabahPage({super.key});

  @override
  State<NasabahPage> createState() => _NasabahPageState();
}

class _NasabahPageState extends State<NasabahPage> {
  final UserService _userService = UserService();
  late Future<List<UserModel>> _futureNasabah;

  @override
  void initState() {
    super.initState();
    _futureNasabah = _userService.getMasyarakat();
  }

  void _navigateToAdminHome(BuildContext context) {
     Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const AdminHomePage()),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6FDFE),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        automaticallyImplyLeading: false,

        title: Row(
          children: [
            // Tombol Back ke Beranda Admin
            IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.black),
              onPressed: () => _navigateToAdminHome(context),
            ),

            const Text(
              'Bank ',
              style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
            ),
            const Text(
              'Sampah',
              style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Column(
          children: [
            _headerCard(),
            const SizedBox(height: 14),

            Expanded(
              child: FutureBuilder<List<UserModel>>(
                future: _futureNasabah,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (snapshot.hasError) {
                    return Center(
                      child: Text(
                        snapshot.error.toString().replaceFirst("Exception: ", "Error: "),
                        style: const TextStyle(color: Colors.red, fontSize: 16),
                      ),
                    );
                  }

                  final nasabah = snapshot.data ?? [];

                  if (nasabah.isEmpty) {
                    return const Center(child: Text("Tidak ada data nasabah."));
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.only(bottom: 16),
                    itemCount: nasabah.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final user = nasabah[index];

                      return GestureDetector(
                        onTap: () {
                          // PERUBAHAN KRUSIAL: Kirim ID Pengguna
                          if (user.id != null) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => DetailPenggunaPage(
                                  userId: user.id!, // Kirim ID
                                ),
                              ),
                            );
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('ID Pengguna tidak tersedia.')),
                            );
                          }
                        },
                        child: _nasabahCard(
                          index,
                          user, // Kirim seluruh objek user
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _headerCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.black.withOpacity(0.1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: const Row(
        children: [
          Icon(Icons.people, color: Color(0xFF00B8D4), size: 28),
          SizedBox(width: 10),
          Text(
            "Daftar Nasabah",
            style: TextStyle(
              color: Color(0xFF00B8D4),
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
        ],
      ),
    );
  }

  // 🎯 REVISI: Menerima objek UserModel penuh
  Widget _nasabahCard(int index, UserModel user) {
    // ASUMSI: Properti 'memberSince' atau 'isVerified' digunakan sebagai indikator membership
    // Gunakan properti yang paling sesuai di UserModel Anda. Saya gunakan user.memberSince sebagai contoh.
    final bool isMember = user.membership != null; 

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.black.withOpacity(0.15)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: CircleAvatar(
          backgroundColor: const Color(0xFF00B8D4).withOpacity(0.2),
          radius: 22,
          child: Text(
            '${index + 1}',
            style: const TextStyle(
              color: Color(0xFF00B8D4),
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Row(
          children: [
            Text(
              user.name ?? "Tanpa Nama",
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            const SizedBox(width: 8),
            // 🎯 IKON MEMBERSHIP
            if (isMember)
              const Tooltip(
                message: "Verified Member",
                child: Icon(Icons.verified, color: Colors.green, size: 20),
              ),
          ],
        ),
        subtitle: Text(user.email ?? "-"),
        trailing: const Icon(Icons.chevron_right, color: Colors.grey),
      ),
    );
  }
}