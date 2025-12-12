import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

// ⚠️ Sesuaikan path import ini jika struktur file Anda berbeda
import '../models/trash_model.dart';
import '../services/trash_service.dart';

// ========================================================
// FUNGSI & KONSTANTA PEMBANTU
// ========================================================

// Helper: Palet Warna untuk jenis sampah agar konsisten
const Map<String, Color> _trashTypeColors = {
  'plastik': Color(0xFF26A69A), // Teal Gelap
  'kertas': Color(0xFF80CBC4), // Teal Sedang
  'kaleng': Color(0xFFB2DFDB), // Teal Terang
  'kaca': Color(0xFF004D40),   // Teal Sangat Gelap
  'lainnya': Colors.grey,     // Default untuk jenis lain
};

// Helper: Mendapatkan warna untuk jenis sampah
Color _getColorForTrashType(String type) {
  final normalizedType = type.toLowerCase();
  return _trashTypeColors[normalizedType] ?? _trashTypeColors['lainnya']!;
}

// Helper: Mengelompokkan data sampah berdasarkan jenis dan menjumlahkan berat
Map<String, double> _aggregateTrashData(List<TrashModel> trashList) {
  final Map<String, double> aggregatedData = {};
  for (var trash in trashList) {
    // Normalisasi jenis sampah ke huruf kecil untuk pengelompokan yang konsisten
    final type = trash.trashType.toLowerCase();
    // Konversi berat ke double untuk perhitungan, dan tambahkan ke total
    aggregatedData[type] = (aggregatedData[type] ?? 0.0) + trash.weight.toDouble();
  }
  return aggregatedData;
}

// ====== Widget Baris Kategori ======
class KategoriRow extends StatelessWidget {
  final String nama;
  final double berat; // Menggunakan double untuk konsistensi dengan agregasi
  final Color color;

  const KategoriRow({
    super.key,
    required this.nama,
    required this.berat,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    // Kapitalisasi huruf pertama untuk tampilan
    final String displayNama = nama.substring(0, 1).toUpperCase() + nama.substring(1);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            CircleAvatar(radius: 6, backgroundColor: color),
            const SizedBox(width: 8),
            Text(
              displayNama,
              style: const TextStyle(
                color: Colors.black87,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        Text(
          "${berat.toStringAsFixed(0)} KG", // Tampilkan sebagai integer terdekat dengan 'KG'
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 14,
          ),
        ),
      ],
    );
  }
}

// ========================================================
// HALAMAN SAMPAH UTAMA (SampahPage)
// ========================================================
class SampahPage extends StatelessWidget {
  const SampahPage({super.key});

  // Future untuk mengambil data sekali saat widget dibuat
  // static final memastikan data tidak diambil ulang setiap kali widget rebuild
  static final Future<List<TrashModel>> _trashFuture = TrashService().getAllTrashSold();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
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
            const Text(
              'Sampah',
              style: TextStyle(
                color: Color(0xFF00BFA6),
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
          ],
        ),
      ),

      // ==================== BODY dengan FutureBuilder ====================
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // ===== Header Card (Tidak Berubah) =====
            Container(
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
                children: const [
                  Icon(Icons.recycling, color: Color(0xFF00BFA6), size: 32),
                  SizedBox(width: 10),
                  Text(
                    "Data Sampah",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF00BFA6),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ===== FutureBuilder untuk Pemuatan Data dan Tampilan Chart/List =====
            FutureBuilder<List<TrashModel>>(
              future: _trashFuture,
              builder: (context, snapshot) {
                // 1. STATE: Sedang Memuat (Loading)
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } 
                // 2. STATE: Error
                else if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Text(
                        "Gagal memuat data: ${snapshot.error}",
                        style: const TextStyle(color: Colors.red),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                } 
                // 3. STATE: Data Tersedia
                else if (snapshot.hasData && snapshot.data!.isNotEmpty) {
                  final List<TrashModel> trashList = snapshot.data!;
                  final Map<String, double> aggregatedData = _aggregateTrashData(trashList);

                  if (aggregatedData.isEmpty) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Text("Tidak ada data sampah yang tersedia."),
                        ),
                      );
                  }

                  // Konversi data agregasi ke Pie Chart sections dan list rows
                  final List<PieChartSectionData> pieSections = [];
                  final List<Widget> categoryRows = [];
                  double totalWeight = aggregatedData.values.fold(0.0, (sum, weight) => sum + weight);

                  aggregatedData.forEach((type, weight) {
                    final color = _getColorForTrashType(type);
                    final String displayType = type.substring(0, 1).toUpperCase() + type.substring(1);
                    final double percentage = (weight / totalWeight) * 100;
                    
                    // Buat Pie Chart Section
                    pieSections.add(
                      PieChartSectionData(
                        color: color,
                        value: weight,
                        title: '$displayType\n${weight.toStringAsFixed(0)}KG\n(${percentage.toStringAsFixed(1)}%)',
                        // Radius dinamis agar slice yang lebih besar terlihat lebih menonjol
                        radius: weight / totalWeight * 100 + 45, 
                        titleStyle: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                        titlePositionPercentageOffset: 0.55,
                      ),
                    );

                    // Buat Baris Kategori
                    categoryRows.add(
                      KategoriRow(
                        nama: type,
                        berat: weight,
                        color: color,
                      ),
                    );
                    categoryRows.add(const Divider()); // Tambahkan divider setelah setiap baris
                  });

                  // Hapus divider terakhir
                  if (categoryRows.isNotEmpty) {
                      categoryRows.removeLast();
                  }

                  return Column(
                    children: [
                      // ===== Pie Chart (Dinamis) =====
                      Container(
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
                        child: Column(
                          children: [
                            const Text(
                              "Distribusi Jenis Sampah",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 16),
                            SizedBox(
                              height: 250, 
                              child: PieChart(
                                PieChartData(
                                  sectionsSpace: 4,
                                  centerSpaceRadius: 50,
                                  sections: pieSections,
                                  borderData: FlBorderData(show: false),
                                  pieTouchData: PieTouchData(enabled: true),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              "Total Sampah: ${totalWeight.toStringAsFixed(0)} KG",
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: Colors.black54,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      // ===== Kategori List (Dinamis) =====
                      Container(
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
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Kategori Sampah",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 10),
                            ...categoryRows, // Menyebar daftar baris kategori dan divider
                          ],
                        ),
                      ),
                    ],
                  );
                }
                
                // 4. STATE: Tidak Ada Data
                else {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Text("Tidak ada data sampah yang tersedia."),
                    ),
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}