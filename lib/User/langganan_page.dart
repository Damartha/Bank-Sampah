import 'package:flutter/material.dart';
import 'package:bank_sampah/Service/membership_service.dart';
import 'package:url_launcher/url_launcher.dart';

class LanggananPage extends StatefulWidget {
  const LanggananPage({super.key});

  @override
  State<LanggananPage> createState() => _LanggananPageState();
}

class _LanggananPageState extends State<LanggananPage> {
  bool isLoading = false;
  final MembershipService membershipService = MembershipService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50], // Background agak abu agar card menonjol
      body: Stack(
        children: [
          // 1. Konten Utama
          SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              children: [
                _buildModernHeader(context),
                
                const SizedBox(height: 20),
                
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      // --- PAKET INDIVIDU ---
                      _buildPremiumCard(
                        title: 'Paket Individu',
                        price: 'Rp 20.000',
                        duration: '/ bulan',
                        description: 'Solusi tepat untuk pengelolaan sampah rumah tangga Anda.',
                        features: [
                          'Penjemputan Rutin',
                          'Laporan Sampah Harian',
                          'Prioritas Layanan',
                        ],
                        color: const Color(0xFF38C172), // Hijau
                        icon: Icons.person_rounded,
                        onTap: () => _subscribe(context, 'individu'),
                      ),

                      const SizedBox(height: 20),

                      // --- PAKET USAHA ---
                      _buildPremiumCard(
                        title: 'Paket Usaha',
                        price: 'Rp 30.000',
                        duration: '/ bulan',
                        description: 'Optimalkan kebersihan toko dan tempat usaha Anda.',
                        features: [
                          'Volume Sampah Lebih Besar',
                          'Penjemputan Prioritas',
                          'Sertifikat Kebersihan',
                          'Laporan Bisnis Bulanan',
                        ],
                        color: const Color(0xFF0EADCF), // Biru Laut
                        icon: Icons.store_rounded,
                        onTap: () => _subscribe(context, 'usaha'),
                      ),
                      
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // 2. Loading Overlay
          if (isLoading)
            Container(
              color: Colors.black.withOpacity(0.5),
              child: const Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
            ),
        ],
      ),
    );
  }

  // --- WIDGET HEADER BARU ---
  Widget _buildModernHeader(BuildContext context) {
    return Container(
      height: 220,
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2E7D32), Color(0xFF4CAF50)],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(40),
          bottomRight: Radius.circular(40),
        ),
      ),
      child: SafeArea(
        child: Stack(
          children: [
            // Dekorasi lingkaran transparan
            Positioned(
              top: -30,
              right: -30,
              child: Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            
            // Konten Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                    padding: EdgeInsets.zero,
                    alignment: Alignment.centerLeft,
                  ),
                  const SizedBox(height: 10),
                  const Center(
                    child: Column(
                      children: [
                        Text(
                          'Pilih Paket Langganan',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Nikmati fitur premium untuk pengelolaan\nsampah yang lebih baik',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- WIDGET KARTU PAKET BARU ---
  Widget _buildPremiumCard({
    required String title,
    required String price,
    required String duration,
    required String description,
    required List<String> features,
    required Color color,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          // 1. Header Kartu (Warna)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: Colors.white, size: 24),
                ),
                const SizedBox(width: 15),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      "Paling Populer", // Label opsional
                      style: TextStyle(fontSize: 12, color: color.withOpacity(0.7)),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // 2. Body Kartu (Konten)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Harga
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      price,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4, left: 4),
                      child: Text(
                        duration,
                        style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 10),
                Text(
                  description,
                  style: TextStyle(color: Colors.grey[600], fontSize: 14),
                ),
                
                const SizedBox(height: 20),
                const Divider(),
                const SizedBox(height: 10),

                // List Fitur
                ...features.map((feature) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    children: [
                      Icon(Icons.check_circle, color: color, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          feature,
                          style: const TextStyle(fontSize: 14, color: Colors.black87),
                        ),
                      ),
                    ],
                  ),
                )),

                const SizedBox(height: 24),

                // Tombol Subscribe
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: onTap,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: color,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    child: const Text(
                      'Pilih Paket Ini',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- LOGIKA SUBSCRIBE (TIDAK BERUBAH) ---
  Future<void> _subscribe(BuildContext context, String paket) async {
    // 1. Tampilkan Dialog Konfirmasi
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text('Konfirmasi Langganan'),
        content: Text('Anda yakin ingin berlangganan Paket ${paket[0].toUpperCase()}${paket.substring(1)}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF38C172)),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Ya, Lanjutkan', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => isLoading = true);

    try {
      final membership = await membershipService.createMembership(paket);
      
      if (membership != null) {
        final payment = await membershipService.createPayment(membership.id);

        if (payment != null && payment.paymentUrl.isNotEmpty) {
          final uri = Uri.parse(payment.paymentUrl);
          await launchUrl(
            uri,
            mode: LaunchMode.externalApplication,
          );
        } else {
          _showToast(context, 'Gagal mendapatkan Link Pembayaran.');
        }
      } else {
        _showToast(context, 'Gagal memproses membership.');
      }
    } catch (e) {
      _showToast(context, 'Terjadi kesalahan koneksi.');
      print('Error: $e');
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  void _showToast(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }
}