import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// Providers
import 'providers/user_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/trash_provider.dart'; // Pastikan path ini benar (e.g., lowercase providers)
import 'providers/order_provider.dart'; // Menggunakan OrderAdminProvider

import 'services/api_client.dart';

// Pages
import 'login.dart';
import 'Admin/beranda_admin.dart'; 
import 'Admin/profile_admin.dart'; 
import 'Admin/nasabah_page.dart';
import 'Admin/riwayat_page.dart'; 
import 'Admin/transaksi_manual.dart'; 
import 'Admin/daur_ulang_page.dart';
import 'Admin/form_daur_ulang.dart'; // Diperlukan untuk tipe, tapi bukan rute statis

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  ApiClient.init();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => TrashProvider()), 
        ChangeNotifierProvider(create: (_) => OrderAdminProvider()), 
      ],
      child: const BankSampahApp(),
    ),
  );
}

class BankSampahApp extends StatelessWidget {
  const BankSampahApp({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final String initialRoute = "/login"; // Default ke Login

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Bank Sampah",
      navigatorKey: navigatorKey,
      initialRoute: initialRoute, 
      
      routes: {
        "/login": (context) => const LoginPage(),
        "/admin_home": (context) => const AdminHomePage(),
        "/profile_admin": (context) => const ProfilePage(),
        "/riwayat_admin": (context) => const RiwayatPage(),
        "/transaksi_admin": (context) => const TransaksiPage(),
        "/daur_ulang": (context) => const DaurUlangPage(), 
      },
    );
  }}