import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:bank_sampah/Provider/user_provider.dart';
import 'package:bank_sampah/User/home_page.dart'; // Pastikan import ke HomePage asli benar

class HomePageWrapper extends StatefulWidget {
  const HomePageWrapper({super.key});

  @override
  State<HomePageWrapper> createState() => _HomePageWrapperState();
}

class _HomePageWrapperState extends State<HomePageWrapper> {
  bool _isCheckingSession = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkSession();
    });
  }

  Future<void> _checkSession() async {
    // Ambil provider
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    
    // ERROR SEBELUMNYA HILANG KARENA loadUserSession SEKARANG RETURN bool
    final bool success = await userProvider.loadUserSession();

    if (!mounted) return;

    if (success) {
      // Jika session valid, matikan loading agar HomePage tampil
      setState(() {
        _isCheckingSession = false;
      });
    } else {
      // Jika session invalid (token expired), lempar ke Login
      Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Tampilkan Loading Hijau selama pengecekan berlangsung
    if (_isCheckingSession) {
      return const Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: CircularProgressIndicator(color: Colors.green),
        ),
      );
    }

    // Jika selesai loading dan sukses, tampilkan HomePage asli
    return const HomePage();
  }
}