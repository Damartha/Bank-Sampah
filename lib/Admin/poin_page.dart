// file: lib/Admin/poin_page.dart

import 'package:flutter/material.dart';
import '../services/user_service.dart'; 
import '../models/user_model.dart'; 
// Asumsi: UserModel memiliki properti point (num/int) dan membership (object/null)

class PoinPage extends StatefulWidget {
  const PoinPage({super.key});

  @override
  State<PoinPage> createState() => _PoinPageState();
}

class _PoinPageState extends State<PoinPage> {
  final UserService _userService = UserService();
  late Future<List<UserModel>> _futureLeaderboard;

  final Color primaryYellow = const Color(0xFFFFB300);
  final Color backgroundYellow = const Color(0xFFF9F9F9); // Warna latar belakang yang lebih netral

  @override
  void initState() {
    super.initState();
    _fetchLeaderboard();
  }
  
  // Fungsi terpisah untuk memuat data agar bisa dipanggil ulang
  Future<void> _fetchLeaderboard() async {
     setState(() {
       _futureLeaderboard = _userService.getLeaderboardPoin();
     });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundYellow,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.white,
        elevation: 1,
        title: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.black87),
              onPressed: () => Navigator.pop(context),
            ),
            const Text(
              'Bank ',
              style: TextStyle(
                color: Colors.black87,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
            Text(
              'Sampah',
              style: TextStyle(
                color: primaryYellow,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
          ],
        ),
      ),

      // ================= BODY =================
      body: RefreshIndicator( // Tambahkan refresh indicator
        onRefresh: _fetchLeaderboard,
        color: primaryYellow,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _headerCard(),
              const SizedBox(height: 24),

              FutureBuilder<List<UserModel>>(
                future: _futureLeaderboard,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: Padding(
                       padding: EdgeInsets.only(top: 50.0),
                       child: CircularProgressIndicator(color: Colors.amber),
                    ));
                  }

                  if (snapshot.hasError) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Text(
                            // Tampilkan error yang lebih rapi
                            "❌ Gagal memuat poin: ${snapshot.error.toString().replaceFirst("Exception: ", "")}",
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.red, fontSize: 16)),
                      ),
                    );
                  }

                  final leaderboard = snapshot.data ?? [];

                  if (leaderboard.isEmpty) {
                    return const Center(
                        child: Padding(
                            padding: EdgeInsets.only(top: 50.0),
                            child: Text("Tidak ada data poin nasabah.")));
                  }

                  // ===== Daftar Pengguna =====
                  return ListView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    shrinkWrap: true,
                    itemCount: leaderboard.length,
                    itemBuilder: (context, index) {
                      final user = leaderboard[index];
                      final isTop = index == 0;
                      
                      // 🎯 Penggunaan Null Safety dan Formatting yang lebih aman
                      final displayPoin = user.point?.toString() ?? "0"; 
                      final displayNama = user.name ?? "Pengguna Tak Dikenal";
                      
                      // Cek status membership (asumsi properti 'membership' adalah Map/Object yang nullable)
                      final isMember = user.membership != null && (user.membership as Map?)?['is_active'] == 1;

                      return _leaderboardCard(index, displayNama, displayPoin, isTop, isMember);
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Widget Header
  Widget _headerCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.15),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(Icons.monetization_on, color: primaryYellow, size: 32),
          const SizedBox(width: 10),
          Text(
            "Poin Nasabah",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: primaryYellow,
            ),
          ),
        ],
      ),
    );
  }

  // Widget Leaderboard Card
  Widget _leaderboardCard(int index, String nama, String poin, bool isTop, bool isMember) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isTop ? const Color(0xFFFFF3E0) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        // Tambahkan border tipis untuk kontras
        border: Border.all(color: isTop ? primaryYellow : Colors.grey.shade200, width: isTop ? 1.5 : 1), 
        boxShadow: [
          BoxShadow(
            color: Colors.orangeAccent.withOpacity(isTop ? 0.3 : 0.1),
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        // Ranking Icon/Number
        leading: CircleAvatar(
          radius: 20,
          backgroundColor: isTop ? primaryYellow : Colors.grey.shade300,
          child: Text(
            '${index + 1}',
            style: TextStyle(
              color: isTop ? Colors.white : Colors.black87,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ),
        
        // Nama dan Status
        title: Row(
          children: [
            Text(
              nama,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.black87,
                fontSize: 16,
              ),
            ),
            if (isMember) ...[ // Tampilkan ikon jika member
              const SizedBox(width: 6),
              const Tooltip(
                 message: "Member Aktif",
                 child: Icon(Icons.verified, color: Colors.blue, size: 18),
              ),
            ],
            if (isTop) ...[ // Tampilkan ikon jika Top 1
              const SizedBox(width: 6),
              const Icon(Icons.emoji_events, color: Colors.amber, size: 18),
            ],
          ],
        ),
        
        // Subtitle (Poin)
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            "Poin: ${poin} (Rp)",
            style: const TextStyle(
              color: Colors.black54,
              fontWeight: FontWeight.w500,
              fontSize: 14,
            ),
          ),
        ),
        
        // Trailing (Reward)
        
      ),
    );
  }
}