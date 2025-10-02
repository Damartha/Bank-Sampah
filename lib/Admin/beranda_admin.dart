import 'package:flutter/material.dart';
import '../widgets/admin_sidebar.dart';

class AdminHomePage extends StatefulWidget {
  const AdminHomePage({super.key});

  @override
  State<AdminHomePage> createState() => _AdminHomePageState();
}

class _AdminHomePageState extends State<AdminHomePage> {
  int selectedIndex = 0;

  void _onItemSelected(int index) {
    setState(() {
      selectedIndex = index;
    });
    Navigator.pop(context); // tutup drawer setelah pilih menu
  }

  // Data dashboard dalam bentuk list biar gampang dikembangkan
  final List<Map<String, dynamic>> dashboardItems = [
    {
      "icon": Icons.people,
      "title": "Nasabah",
      "value": "87",
    },
    {
      "icon": Icons.recycling,
      "title": "Sampah",
      "value": "300 Kg",
    },
    {
      "icon": Icons.attach_money,
      "title": "Poin",
      "value": "5.500.000",
    },
    {
      "icon": Icons.local_shipping,
      "title": "Pesanan Penjemputan",
      "value": "10",
    },
    {
      "icon": Icons.payment,
      "title": "Pembayaran Membership Cash",
      "value": "-",
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Beranda Admin",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.green.shade100,
        iconTheme: const IconThemeData(color: Colors.black),
        elevation: 0,
      ),
      drawer: Sidebar(
        selectedIndex: selectedIndex,
        onItemSelected: _onItemSelected,
      ),
      body: SafeArea(
        child: Container(
          color: Colors.green[50],
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Dashboard",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),

              // Gunakan GridView untuk menampilkan card dashboard
              Expanded(
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.5,
                  ),
                  itemCount: dashboardItems.length,
                  itemBuilder: (context, index) {
                    final item = dashboardItems[index];
                    return _dashboardCard(
                      item["icon"],
                      item["title"],
                      item["value"],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _dashboardCard(IconData icon, String title, String value) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: Colors.green),
            const SizedBox(height: 10),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              value,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
