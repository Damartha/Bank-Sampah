import 'package:flutter/material.dart';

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
    final List<Map<String, dynamic>> menu = [
      {"title": "Beranda", "icon": Icons.home},
      {"title": "Profile", "icon": Icons.person},
      {"title": "Riwayat", "icon": Icons.history},
      {"title": "Transaksi Manual", "icon": Icons.swap_horiz},
      {"title": "Logout", "icon": Icons.logout},
    ];

    return Drawer(
      child: ListView.builder(
        padding: EdgeInsets.zero,
        itemCount: menu.length,
        itemBuilder: (context, index) {
          final item = menu[index];
          final bool isSelected = selectedIndex == index;

          return ListTile(
            leading: Icon(
              item['icon'],
              color: isSelected ? Colors.green : Colors.black54,
            ),
            title: Text(
              item['title'],
              style: TextStyle(
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? Colors.green : Colors.black87,
              ),
            ),
            onTap: () {
              Navigator.pop(context); // tutup drawer
              Future.delayed(const Duration(milliseconds: 180), () {
                onItemSelected(index); // kirim index ke halaman
              });
            },
          );
        },
      ),
    );
  }
}
