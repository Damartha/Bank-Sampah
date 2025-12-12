import 'package:flutter/material.dart';
import 'package:bank_sampah/Service/auth_service.dart'; // Import AuthService
import 'package:bank_sampah/User/home_page.dart'; // Import HomePage
// import 'login.dart'; // Tidak diperlukan lagi jika langsung ke HomePage

class VerifyEmailPage extends StatefulWidget {
  final String email; // Bisa digunakan untuk menampilkan email yang diverifikasi

  const VerifyEmailPage({super.key, required this.email});

  @override
  State<VerifyEmailPage> createState() => _VerifyEmailPageState();
}

class _VerifyEmailPageState extends State<VerifyEmailPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController otpController = TextEditingController();
  
  final AuthService _authService = AuthService(); // Inisiasi Service
  
  bool _isVerifying = false; // State untuk tombol Verifikasi
  bool _isResending = false; // State untuk tombol Kirim Ulang

    // ------------------------------------------------
  // Aksi 1: Verifikasi Kode OTP
  // ------------------------------------------------
  Future<void> _verifyOTP() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isVerifying = true);
    try {
      await _authService.verifyEmail(otpController.text.trim());

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Verifikasi email berhasil!')),
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomePage()),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      if (mounted) setState(() => _isVerifying = false);
    }
  }

  // ------------------------------------------------
  // Aksi 2: Kirim Ulang Kode OTP
  // ------------------------------------------------
  Future<void> _resendOTP() async {
    setState(() => _isResending = true);
    try {
      await _authService.resendOTP(widget.email);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kode OTP baru telah dikirim ke email Anda.')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      if (mounted) setState(() => _isResending = false);
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.purpleAccent, Colors.deepPurple],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: Card(
            margin: const EdgeInsets.symmetric(horizontal: 24),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            elevation: 8,
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Verifikasi Email',
                      style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Masukkan kode OTP yang dikirim ke\n${widget.email}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: otpController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.lock),
                        labelText: 'Kode OTP',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Kode OTP tidak boleh kosong';
                        }
                        if (value.length != 6) {
                          return 'Kode OTP harus 6 digit';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        // Gunakan state loading _isVerifying
                        onPressed: _isVerifying ? null : _verifyOTP,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        child: _isVerifying
                            ? const CircularProgressIndicator(strokeWidth: 2, color: Colors.white)
                            : const Text(
                                'Verifikasi',
                                style: TextStyle(fontSize: 18),
                              ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      // Gunakan state loading _isResending
                      onPressed: _isResending ? null : _resendOTP,
                      child: _isResending
                          ? const SizedBox(
                                height: 14,
                                width: 14,
                                child: CircularProgressIndicator(strokeWidth: 1),
                            )
                          : const Text(
                              'Kirim ulang kode OTP',
                              style: TextStyle(decoration: TextDecoration.underline),
                            ),
                    )
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}