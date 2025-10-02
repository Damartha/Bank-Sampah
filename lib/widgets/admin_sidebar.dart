import 'package:flutter/material.dart';
import '../Admin/profile_admin.dart';
import '../Admin/transaksi_manual.dart'; // pastikan path sesuai

class Sidebar extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onItemSelected;

  const Sidebar({
    super.key,
    required this.selectedIndex,
    required this.onItemSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(color: Colors.green),
            child: Text(
              "Bank Sampah",
              style: TextStyle(color: Colors.white, fontSize: 18),
            ),
          ),
          _drawerItem(Icons.home, "Beranda", 0, context),
          _drawerItem(Icons.person, "Profile", 1, context),
          _drawerItem(Icons.history, "Riwayat", 2, context),
          _drawerItem(Icons.swap_horiz, "Transaksi", 3, context),
          _drawerItem(Icons.exit_to_app, "Keluar", 4, context),
        ],
      ),
    );
  }

  Widget _drawerItem(IconData icon, String title, int index, BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      selected: selectedIndex == index,
      onTap: () {
        onItemSelected(index);

        if (index == 1) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const ProfilePage()),
          );
        } else if (index == 3) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const TransaksiPage()),
          );
        }
      },
    );
  }
}
