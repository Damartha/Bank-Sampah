import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // Pastikan package ini ada di pubspec.yaml
import 'package:bank_sampah/Models/model_trash_sold.dart';
import 'package:bank_sampah/Service/trash_sold_service.dart';

class RiwayatPenjualanPage extends StatefulWidget {
  const RiwayatPenjualanPage({super.key});

  @override
  State<RiwayatPenjualanPage> createState() => _RiwayatPenjualanPageState();
}

class _RiwayatPenjualanPageState extends State<RiwayatPenjualanPage> {
  late Future<List<TrashSoldModel>> _historyFuture;

  @override
  void initState() {
    super.initState();
    _historyFuture = TrashSoldService().getMyTrashSold();
  }

  Future<void> _refreshData() async {
    setState(() {
      _historyFuture = TrashSoldService().getMyTrashSold();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5), // Background abu muda modern
      body: Column(
        children: [
          // 1. Header Custom
          const _CustomHeader(),

          // 2. Konten Utama
          Expanded(
            child: FutureBuilder<List<TrashSoldModel>>(
              future: _historyFuture,
              builder: (context, snapshot) {
                // A. Loading
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: Color(0xFF2E7D32)));
                }

                // B. Error
                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.wifi_off_rounded, size: 50, color: Colors.grey),
                        const SizedBox(height: 10),
                        Text("Gagal memuat data.\n${snapshot.error}", textAlign: TextAlign.center, style: TextStyle(color: Colors.grey[600])),
                        const SizedBox(height: 10),
                        ElevatedButton(
                          onPressed: _refreshData,
                          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2E7D32)),
                          child: const Text("Coba Lagi", style: TextStyle(color: Colors.white)),
                        )
                      ],
                    ),
                  );
                }

                // C. Data Kosong
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return _buildEmptyState();
                }

                // D. Ada Data
                final List<TrashSoldModel> historyList = snapshot.data!;
                
                // Hitung Ringkasan Data (Total Poin & Total Berat)
                double totalWeight = 0;
                int totalPoints = 0;
                for (var item in historyList) {
                  totalWeight += double.tryParse(item.weight.toString()) ?? 0;
                  totalPoints += item.price; // Asumsi 'price' adalah poin/harga
                }

                return RefreshIndicator(
                  onRefresh: _refreshData,
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      children: [
                        // Tampilkan Kartu Ringkasan
                        _buildSummaryCard(totalWeight, totalPoints, historyList.length),
                        
                        // Tampilkan List Transaksi
                        ListView.builder(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                          shrinkWrap: true, // Agar bisa discroll bareng parent
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: historyList.length,
                          itemBuilder: (context, index) {
                            // Sort data terbaru di atas (Opsional, jika API belum sort)
                            final item = historyList[(historyList.length - 1) - index];
                            
                            return _TransactionItem(item: item);
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // --- WIDGET: EMPTY STATE ---
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.history_edu_rounded, size: 60, color: Colors.green[300]),
          ),
          const SizedBox(height: 16),
          Text(
            "Belum Ada Riwayat",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey[800]),
          ),
          const SizedBox(height: 8),
          Text(
            "Mulai setor sampahmu sekarang!",
            style: TextStyle(fontSize: 14, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  // --- WIDGET: KARTU RINGKASAN (SUMMARY) ---
  Widget _buildSummaryCard(double totalWeight, int totalPoints, int totalTrans) {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildSummaryItem(Icons.scale, "${totalWeight.toStringAsFixed(1)} Kg", "Total Berat"),
          Container(width: 1, height: 40, color: Colors.grey[200]), // Divider
          _buildSummaryItem(Icons.monetization_on, "$totalPoints", "Total Poin"),
          Container(width: 1, height: 40, color: Colors.grey[200]), // Divider
          _buildSummaryItem(Icons.receipt_long, "$totalTrans", "Transaksi"),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, color: const Color(0xFF2E7D32), size: 24),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black87),
        ),
        Text(
          label,
          style: TextStyle(fontSize: 11, color: Colors.grey[500]),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// WIDGET HEADER
// ---------------------------------------------------------------------------
class _CustomHeader extends StatelessWidget {
  const _CustomHeader();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(top: 50, bottom: 25, left: 20, right: 20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2E7D32), Color(0xFF4CAF50)],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
            ),
          ),
          const SizedBox(width: 15),
          const Text(
            "Riwayat Penjualan",
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// WIDGET ITEM TRANSAKSI (LIST TILE MODERN)
// ---------------------------------------------------------------------------
class _TransactionItem extends StatelessWidget {
  final TrashSoldModel item;

  const _TransactionItem({required this.item});

  @override
  Widget build(BuildContext context) {
    // Format mata uang/poin
    final currencyFormat = NumberFormat.currency(locale: 'id_ID', symbol: '', decimalDigits: 0);
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.05),
            spreadRadius: 2,
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // 1. Icon Jenis Sampah
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.recycling, color: Color(0xFF2E7D32), size: 24),
          ),
          const SizedBox(width: 16),

          // 2. Info Utama (Nama & Tanggal)
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.trashType,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.calendar_today, size: 12, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(
                      item.date, // Pastikan format tanggal dari API sudah terbaca enak, atau gunakan DateFormat
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // 3. Info Angka (Berat & Poin)
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                "+ ${currencyFormat.format(item.price)}", // Poin Hijau
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF2E7D32),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                "${item.weight} Kg",
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}