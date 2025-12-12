import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../widgets/admin_sidebar.dart';
import '../providers/trash_provider.dart';
import '../models/trash_model.dart';

class RiwayatPage extends StatefulWidget {
  const RiwayatPage({super.key});

  @override
  State<RiwayatPage> createState() => _RiwayatPageState();
}

class _RiwayatPageState extends State<RiwayatPage> {
  int selectedIndex = 2;

  @override
  void initState() {
    super.initState();
    // Memanggil loadTrashSold saat halaman dimuat
    Future.microtask(() =>
        Provider.of<TrashProvider>(context, listen: false).loadTrashSold());
  }

  void _onItemSelected(int index) {
    setState(() => selectedIndex = index);

    // Jalankan setelah drawer tertutup
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (index == 0) {
        Navigator.pushReplacementNamed(context, "/admin_home");
      } 
      else if (index == 1) {
        Navigator.pushReplacementNamed(context, "/profile_admin");
      } 
      else if (index == 2) {
        // Tetap di halaman Riwayat (index 2)
      }
      else if (index == 3) {
        Navigator.pushReplacementNamed(context, "/transaksi_admin");
      }
    });
  }


  @override
  Widget build(BuildContext context) {
    // Memanggil Provider di sini (sebelum build Body)
    final trashProv = Provider.of<TrashProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        iconTheme: const IconThemeData(color: Colors.black87),
        title: const Text(
          "Riwayat Transaksi",
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      drawer: Sidebar(
        selectedIndex: selectedIndex,
        onItemSelected: _onItemSelected,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ==== HEADER ====
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.green.shade200),
                ),
                child: Row(
                  children: const [
                    Icon(Icons.receipt_long, color: Colors.green),
                    SizedBox(width: 10),
                    Text(
                      "Riwayat Transaksi",
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // ==== BODY ====
              Expanded(
                child: _buildBody(trashProv),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ===========================================================
  // ==== BAGIAN YANG MENAMPILKAN LOADING / ERROR / LIST ======
  // ===========================================================
  Widget _buildBody(TrashProvider prov) {
    
    // ➡️ PERBAIKAN: Menggunakan prov.isLoading
    

    if (prov.trashList.isEmpty) {
      return const Center(
        child: Text(
          "Belum ada riwayat transaksi",
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    // LIST VIEW
    return ListView.builder(
      itemCount: prov.trashList.length,
      itemBuilder: (context, index) {
        final TrashModel item = prov.trashList[index];

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Nama pengguna
                // Catatan: Asumsi TrashModel memiliki userId
                Text(
                  "ID Pengguna: ${item.userId}", 
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 8),

                _buildInfoRow("Jenis Sampah", item.trashType),
                _buildInfoRow("Berat", "${item.weight} kg"),
                // Asumsi createdAt adalah string yang valid
                _buildInfoRow("Tanggal", item.createdAt.split("T")[0]), 
                _buildInfoRow(
                  "Officer",
                  item.officer.toString(), 
                  highlight: true,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ==== REUSABLE INFO ROW ====
  Widget _buildInfoRow(String label, String value, {bool highlight = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            "$label:",
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 14,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: highlight ? FontWeight.bold : FontWeight.w600,
              fontSize: 14,
              color: highlight ? Colors.green : Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}