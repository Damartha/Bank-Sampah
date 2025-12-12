import 'package:flutter/material.dart';
// Sesuaikan import dengan struktur project Anda
import 'package:bank_sampah/widgets/bottom_nav_page.dart';
import 'package:bank_sampah/User/riwayat_penjualan.dart';
import 'package:bank_sampah/Models/model_trash_sold.dart';
import 'package:bank_sampah/Service/trash_sold_service.dart';

class PeringkatPage extends StatefulWidget {
  const PeringkatPage({super.key});

  @override
  State<PeringkatPage> createState() => _PeringkatPageState();
}

class _PeringkatPageState extends State<PeringkatPage> {
  late Future<List<LeaderboardModel>> _leaderboardFuture;

  // --- PALET WARNA ---
  final Color _primaryGreen = const Color(0xFF2E7D32); // Hijau Hutan
  final Color _accentGreen = const Color(0xFF66BB6A);  // Hijau Cerah
  final Color _bgWhite = const Color(0xFFF5F7FA);      // Putih Abu (Modern Background)
  
  // Warna Podium
  final Color _gold = const Color(0xFFFFCA28);
  final Color _silver = const Color(0xFFE0E0E0);
  final Color _bronze = const Color(0xFF8D6E63);

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    _leaderboardFuture = TrashSoldService().getLeaderboard();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgWhite,
      // Kita gunakan Stack agar Header Background bisa berada di paling belakang
      body: RefreshIndicator(
        onRefresh: () async {
          setState(() {
            _loadData();
          });
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            children: [
              Stack(
                clipBehavior: Clip.none, // Izinkan elemen keluar dari batas stack
                alignment: Alignment.topCenter,
                children: [
                  // 1. BACKGROUND HEADER HIJAU
                  _buildHeaderBackground(),

                  // 2. KONTEN DI ATAS HEADER
                  SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        children: [
                          const SizedBox(height: 10),
                          // Judul Halaman
                          const Text(
                            "Papan Peringkat",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 5),
                          const Text(
                            "Top 10 Pahlawan Lingkungan",
                            style: TextStyle(color: Colors.white70, fontSize: 14),
                          ),
                          
                          const SizedBox(height: 25),

                          // 3. TOMBOL RIWAYAT PENJUALAN (CARD OVERLAY)
                          // Ini dibuat sangat jelas dan menonjol
                          _buildHistoryCardButton(),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20), // Jarak setelah Card History

              // 4. LOGIKA LOAD DATA
              FutureBuilder<List<LeaderboardModel>>(
                future: _leaderboardFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Padding(
                      padding: const EdgeInsets.all(30),
                      child: CircularProgressIndicator(color: _primaryGreen),
                    );
                  }
                  if (snapshot.hasError) {
                    return Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text("Error: ${snapshot.error}"),
                    );
                  }
                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.all(20),
                      child: Text("Belum ada data peringkat."),
                    );
                  }

                  // Proses Data
                  List<LeaderboardModel> data = snapshot.data!;
                  data.sort((a, b) => b.point.compareTo(a.point));
                  List<LeaderboardModel> top10 = data.take(10).toList();

                  LeaderboardModel? rank1 = top10.isNotEmpty ? top10[0] : null;
                  LeaderboardModel? rank2 = top10.length > 1 ? top10[1] : null;
                  LeaderboardModel? rank3 = top10.length > 2 ? top10[2] : null;
                  List<LeaderboardModel> listRest = top10.length > 3 ? top10.sublist(3) : [];

                  return Column(
                    children: [
                      // 5. PODIUM (JUARA 1, 2, 3)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end, // Rata bawah
                          children: [
                            if (rank2 != null) _buildPodiumItem(rank2, 2, _silver, 130),
                            if (rank1 != null) _buildPodiumItem(rank1, 1, _gold, 170), // Juara 1 lebih tinggi
                            if (rank3 != null) _buildPodiumItem(rank3, 3, _bronze, 100),
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: 25),

                      // 6. LIST PERINGKAT 4-10
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
                          boxShadow: [
                            BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, -5))
                          ]
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Peringkat Lainnya",
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey[800]),
                            ),
                            const SizedBox(height: 15),
                            
                            if (listRest.isEmpty)
                              const Text("Belum ada peringkat 4-10.")
                            else
                              ListView.separated(
                                padding: EdgeInsets.zero,
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: listRest.length,
                                separatorBuilder: (c, i) => const SizedBox(height: 12),
                                itemBuilder: (context, index) {
                                  final user = listRest[index];
                                  return _buildRankTile(index + 4, user);
                                },
                              ),
                             const SizedBox(height: 30), // Padding bawah agar tidak mepet bottom nav
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const BottomNavBar(currentIndex: 1),
    );
  }

  // --- WIDGETS KOMPONEN ---

  // 1. Background Hijau Melengkung
  Widget _buildHeaderBackground() {
    return Container(
      height: 200, // Tinggi background hijau
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [_primaryGreen, _accentGreen],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
    );
  }

  // 2. Kartu Tombol Riwayat Penjualan (Sangat Terlihat)
  Widget _buildHistoryCardButton() {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const RiwayatPenjualanPage()),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 15,
              offset: const Offset(0, 8), // Efek melayang
            ),
          ],
        ),
        child: Row(
          children: [
            // Icon Container
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.receipt_long_rounded, color: Colors.orange, size: 28),
            ),
            const SizedBox(width: 16),
            // Teks
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    "Riwayat Penjualan",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  Text(
                    "Cek status & poin transaksimu",
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
            // Arrow Icon
            const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  // 3. Widget Podium (Juara 1, 2, 3)
  Widget _buildPodiumItem(LeaderboardModel data, int rank, Color color, double height) {
    bool isFirst = rank == 1;
    return Expanded(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          // Crown Icon for #1
          if (isFirst) 
             
             const Icon(Icons.emoji_events_rounded, color: Colors.amber, size: 30),
          
          const SizedBox(height: 4),

          // Avatar Bulat
          Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: color, width: 3),
            ),
            child: CircleAvatar(
              radius: isFirst ? 30 : 22,
              backgroundColor: Colors.grey[200],
              child: Text(
                data.user.name.isNotEmpty ? data.user.name[0].toUpperCase() : "?",
                style: TextStyle(fontSize: isFirst ? 20 : 16, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
            ),
          ),
          
          const SizedBox(height: 8),
          
          // Nama User
          Text(
            data.user.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            textAlign: TextAlign.center,
          ),
          
          // Poin Kecil
          Text(
            "${data.point} Pts",
            style: TextStyle(color: _primaryGreen, fontSize: 11, fontWeight: FontWeight.w700),
          ),

          const SizedBox(height: 8),

          // Batang Podium
          Container(
            height: height,
            width: double.infinity,
            margin: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [color.withOpacity(0.8), color.withOpacity(0.3)],
              ),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                const SizedBox(height: 10),
                Text(
                  "$rank",
                  style: TextStyle(
                    fontSize: 30, 
                    fontWeight: FontWeight.bold, 
                    color: Colors.white.withOpacity(0.8)
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // 4. Widget List Tile (Rank 4-10)
  Widget _buildRankTile(int rank, LeaderboardModel data) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          // Nomor Urut
          SizedBox(
            width: 30,
            child: Text(
              "$rank",
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.grey),
            ),
          ),
          
          // Avatar Kecil
          CircleAvatar(
            radius: 18,
            backgroundColor: _primaryGreen.withOpacity(0.1),
            child: Text(
              data.user.name.isNotEmpty ? data.user.name[0].toUpperCase() : "?",
              style: TextStyle(color: _primaryGreen, fontWeight: FontWeight.bold, fontSize: 14),
            ),
          ),
          const SizedBox(width: 12),

          // Nama
          Expanded(
            child: Text(
              data.user.name,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
              overflow: TextOverflow.ellipsis,
            ),
          ),

          // Poin
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: _primaryGreen.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              "${data.point} Poin",
              style: TextStyle(color: _primaryGreen, fontWeight: FontWeight.bold, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}