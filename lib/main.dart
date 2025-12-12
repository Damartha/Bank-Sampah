import 'package:bank_sampah/User/home_page_wrapper.dart';
import 'package:flutter/material.dart';

import 'package:provider/provider.dart';

// Import pages
import 'User/login.dart';
import 'User/home_page.dart';
import 'User/peringkat_page.dart';
import 'User/profil_page.dart';

// Import service dan provider
import 'Service/app_client.dart';
import 'Provider/user_provider.dart'; // Pastikan foldernya bernama "Provider"

// Inisialisasi ApiClient
// main.dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await ApiClient.init();
  final token = ApiClient.getToken();

  // 🔹 FIX: Cek token tidak null DAN tidak kosong
  // Jika token kosong, paksa ke '/login'
  final bool hasToken = token != null && token.isNotEmpty;
  final String initialRoute = hasToken ? '/home' : '/login';

  runApp(
    MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => UserProvider())],
      child: BankSampahApp(initialRoute: initialRoute),
    ),
  );
}

class BankSampahApp extends StatelessWidget {
  final String initialRoute;

  const BankSampahApp({super.key, required this.initialRoute});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // ... konfigurasi lain ...
      initialRoute: initialRoute,
      routes: {
        '/login': (context) => const LoginPage(),
        
        // Di dalam routes:
'/home': (context) => const HomePageWrapper(),
        
        '/peringkat': (context) => const PeringkatPage(),
        '/profil': (context) => const ProfilPage(),
      },
    );
  }
}