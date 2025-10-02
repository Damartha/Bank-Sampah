import 'package:flutter/material.dart';
import 'Admin/beranda_admin.dart';
import 'Admin/profile_admin.dart';

void main() {
  runApp(const BankSampahApp());
}

class BankSampahApp extends StatelessWidget {
  const BankSampahApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Bank Sampah",
      initialRoute: "/admin_home",
      routes: {
        "/admin_home": (context) => const AdminHomePage(),
        "/profile": (context) => const ProfilePage(),
      },
    );
  }
}
