// file: lib/Admin/admin_home_page.dart

import 'package:flutter/material.dart';
import '../widgets/admin_sidebar.dart';
import '../services/dashboard_service.dart'; // Import service baru
// Import pages yang dibutuhkan
import 'sampah_page.dart';
import 'nasabah_page.dart';
import 'poin_page.dart';
import 'pesanan_page.dart';

class AdminHomePage extends StatefulWidget {
  const AdminHomePage({super.key});

  @override
  State<AdminHomePage> createState() => _AdminHomePageState();
}

class _AdminHomePageState extends State<AdminHomePage> {
  final AdminDashboardService _service = AdminDashboardService();
  late Future<Map<String, String>> _dashboardFuture;

  int selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _dashboardFuture = _service.fetchDashboardData();
  }

  // Fungsi refresh data dashboard
  void _refreshDashboard() {
    setState(() {
      _dashboardFuture = _service.fetchDashboardData();
    });
  }

  void _onItemSelected(int index) {
    Navigator.pop(context);

    setState(() => selectedIndex = index);

    // Navigasi yang sudah ada
    switch (index) {
      case 0:
        Navigator.pushNamed(context, "/admin_home");
        break;
      case 1:
        Navigator.pushNamed(context, "/profile_admin");
        break;
      case 2:
        Navigator.pushNamed(context, "/riwayat_admin");
        break;
      case 3:
        Navigator.pushNamed(context, "/transaksi_admin");
        break;
    }
  }

  // Definisikan item dasar TANPA nilai dinamis awal
  final List<Map<String, dynamic>> baseDashboardItems = [
    {
      "key": "totalNasabah",
      "icon": Icons.people,
      "title": "Nasabah",
      "color": const Color(0xFF4FC3F7),
      "page": const NasabahPage(),
    },
    {
      "key": "totalSampahKg",
      "icon": Icons.recycling,
      "title": "Sampah",
      "color": const Color(0xFF81C784),
      "page": const SampahPage(),
    },
    {
      "key": "totalPoin",
      "icon": Icons.attach_money,
      "title": "Poin",
      "color": const Color(0xFFFFD54F),
      "page": const PoinPage(),
    },
    {
      "key": "totalPesananPending",
      "icon": Icons.local_shipping,
      "title": "Pesanan Penjemputan",
      "color": const Color(0xFF90A4AE),
      "page": const PesananPage(),
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: AppBar(
        title: const Text(
          "Dashboard Admin",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87),
        ),
        backgroundColor: Colors.white,
        elevation: 2,
        iconTheme: const IconThemeData(color: Colors.black87),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshDashboard, // Tombol refresh
          ),
        ],
      ),
      drawer: Sidebar(
        selectedIndex: selectedIndex,
        onItemSelected: _onItemSelected,
      ),

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FutureBuilder<Map<String, String>>(
            future: _dashboardFuture,
            builder: (context, snapshot) {
              // 1. Loading State
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              // 2. Error State
              if (snapshot.hasError) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: Colors.red,
                        size: 40,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        "Gagal memuat data: ${snapshot.error.toString().replaceFirst("Exception: ", "")}",
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.red),
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton.icon(
                        onPressed: _refreshDashboard,
                        icon: const Icon(Icons.refresh),
                        label: const Text("Coba Lagi"),
                      ),
                    ],
                  ),
                );
              }

              // 3. Data Loaded State
              final Map<String, String> data = snapshot.data ?? {};

              final List<Map<String, dynamic>> finalDashboardItems =
                  baseDashboardItems.map((baseItem) {
                    final String key = baseItem["key"]!;
                    // Ambil nilai dari data yang dimuat, default ke 0 atau N/A
                    final String value =
                        data[key] ??
                        (key.contains("totalNasabah") ||
                                key.contains("totalPesananPending")
                            ? "0"
                            : "N/A");

                    return {...baseItem, "value": value};
                  }).toList();

              return ListView.separated(
                itemCount: finalDashboardItems.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 14),
                itemBuilder: (context, index) {
                  final item = finalDashboardItems[index];

                  return InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => item["page"]),
                      );
                    },
                    child: _dashboardCard(
                      icon: item["icon"],
                      title: item["title"],
                      value: item["value"],
                      color: item["color"],
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _dashboardCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    // ... (Konten _dashboardCard tetap sama) ...
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(2, 2)),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 32),
          ),
          const SizedBox(width: 16),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                    color: Colors.black87,
                  ),
                ),

                if (value.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      value,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: Colors.black,
                      ),
                    ),
                  ),
              ],
            ),
          ),

          const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
        ],
      ),
    );
  }
}
