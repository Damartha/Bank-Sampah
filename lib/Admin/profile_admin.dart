import 'package:flutter/material.dart';
import '../widgets/admin_sidebar.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  int selectedIndex = 1; // default ke Profile

  void _onItemSelected(int index) {
    setState(() {
      selectedIndex = index;
    });

    Navigator.pop(context); // tutup drawer dulu

    // Navigasi antar halaman
    if (index == 0) {
      Navigator.pushReplacementNamed(context, "/admin_home");
    } else if (index == 1) {
      // tetap di Profile
    }
    // tambahkan navigasi lain kalau ada page baru
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Profile Admin",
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
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const CircleAvatar(
              radius: 50,
              backgroundColor: Colors.green,
              child: Icon(Icons.person, size: 60, color: Colors.white),
            ),
            const SizedBox(height: 20),
            const Center(
              child: Text(
                "Admin Bank Sampah",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 30),

            // Card informasi
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: const [
                  ListTile(
                    leading: Icon(Icons.person),
                    title: Text("Nama Lengkap"),
                    subtitle: Text("Admin Utama"),
                  ),
                  Divider(height: 1),
                  ListTile(
                    leading: Icon(Icons.email),
                    title: Text("Email"),
                    subtitle: Text("admin@banksampah.com"),
                  ),
                  Divider(height: 1),
                  ListTile(
                    leading: Icon(Icons.phone),
                    title: Text("No. Telepon"),
                    subtitle: Text("+62 812-3456-7890"),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
