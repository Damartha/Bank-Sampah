import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// Import Service dan Model Artikel
import 'package:bank_sampah/Models/model_artikel.dart';
import 'package:bank_sampah/Service/artikel_service.dart';

// Import Halaman & Widget Lain
import 'package:bank_sampah/widgets/bottom_nav_page.dart';
import 'package:bank_sampah/User/service_page.dart';
import 'package:bank_sampah/User/langganan_page.dart';
import 'package:bank_sampah/Provider/user_provider.dart';
import 'package:bank_sampah/User/detail_artikel_page.dart';
import 'package:bank_sampah/User/service_history_page.dart';
import 'package:bank_sampah/User/all_articles_page.dart';

// --- PALET WARNA MODERN ---
class AppColors {
  static const Color primaryGreen = Color(0xFF2E7D32);
  static const Color lightGreen = Color(0xFFA5D6A7);
  static const Color background = Color(0xFFF4F7F6);
  static const Color textDark = Color(0xFF263238);
}

// =============================================================================
// 1. HOME PAGE (DIPERBAIKI - STATIC LAYOUT)
// =============================================================================
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    // Ambil ukuran layar untuk penyesuaian responsif
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // BACKGROUND HIJAU (Header)
          Container(
            height: 220,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.primaryGreen, Color(0xFF66BB6A)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
          ),

          // KONTEN UTAMA (Tanpa Scroll Vertikal)
          SafeArea(
            child: Column(
              children: [
                // 1. Custom App Bar (Fixed di atas)
                _buildCustomAppBar(context),

                // 2. Area Konten Utama (Mengisi sisa layar)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 10), // Sedikit jarak dari navigasi bawah
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        const SizedBox(height: 10),

                        // A. Kartu Saldo
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Consumer<UserProvider>(
                            builder: (context, authProvider, _) {
                              return _buildModernBalanceCard(context, authProvider);
                            },
                          ),
                        ),

                        // Gunakan Spacer agar layout merenggang otomatis mengisi layar
                        const Spacer(), 

                        // B. Menu Fitur
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: _buildFeatureButtons(context),
                        ),

                        const Spacer(), 

                        // C. Bagian Artikel (Header & List)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min, // Agar tidak memaksa expand
                          children: [
                            // Header Info
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 20),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'Info & Edukasi',
                                    style: TextStyle(
                                      fontSize: 18, // Sedikit diperkecil agar muat
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textDark,
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(builder: (context) => const AllArticlesPage()),
                                      );
                                    },
                                    child: const Text("Lihat Semua", style: TextStyle(color: AppColors.primaryGreen)),
                                  )
                                ],
                              ),
                            ),
                            
                            // List Artikel Horizontal
                            // Kita kurangi tinggi sedikit jika layarnya kecil
                            SizedBox(
                              height: screenHeight < 700 ? 210 : 240, 
                              child: _buildArticleListHorizontal(context),
                            ),
                          ],
                        ),

                        // Sedikit jarak di paling bawah
                        const SizedBox(height: 10),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: const BottomNavBar(currentIndex: 0),
    );
  }

  // --- WIDGET LIST ARTIKEL HORIZONTAL ---
  Widget _buildArticleListHorizontal(BuildContext context) {
    return FutureBuilder<List<ArticleModel>>(
      future: ArticleService().getAllArticles(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: 3,
            itemBuilder: (_, __) => _buildShimmerCardHorizontal(),
          );
        }
        if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
          return Container(
             margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
             width: double.infinity,
             decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
             child: const Center(child: Text("Belum ada berita terbaru.")),
          );
        }

        final articles = snapshot.data!;
        final displayedArticles = articles.length > 5 ? articles.sublist(0, 5) : articles;

        return ListView.builder(
          scrollDirection: Axis.horizontal, // HANYA INI YANG BISA SCROLL
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
          itemCount: displayedArticles.length,
          itemBuilder: (context, index) {
            return _buildArticleCardHorizontal(context, displayedArticles[index]);
          },
        );
      },
    );
  }

  Widget _buildArticleCardHorizontal(BuildContext context, ArticleModel article) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => DetailArtikelPage(articleId: article.id)),
        );
      },
      child: Container(
        width: 200, // Lebar kartu sedikit disesuaikan
        margin: const EdgeInsets.only(right: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Gambar
            Expanded(
              flex: 3,
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                child: Image.network(
                  article.urlImage ?? '',
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(color: Colors.grey[200], child: const Icon(Icons.image)),
                ),
              ),
            ),
            // Teks
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      article.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                      ),
                    ),
                    Text(
                      "Baca selengkapnya",
                      style: TextStyle(fontSize: 10, color: Colors.grey[600]),
                    )
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShimmerCardHorizontal() {
    return Container(
      width: 200,
      margin: const EdgeInsets.only(right: 16),
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(20),
      ),
    );
  }

  // --- WIDGET PENDUKUNG (AppBar, BalanceCard, FeatureButtons sama seperti sebelumnya) ---

  Widget _buildCustomAppBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Kiri: Logo & Nama
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.recycling, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'Bank Sampahku',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  Text(
                    'Jaga lingkungan kita',
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ],
          ),

          // Kanan: Tombol Riwayat Service
          Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withOpacity(0.3))
            ),
            child: IconButton(
              icon: const Icon(Icons.receipt_long_rounded, color: Colors.white),
              tooltip: 'Daftar Panggilan Service',
              onPressed: () {
                Navigator.push(
                  context, 
                  MaterialPageRoute(builder: (context) => const ServiceHistoryPage())
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModernBalanceCard(BuildContext context, UserProvider authProvider) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 20, offset: const Offset(0, 10)),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Total Poin', style: TextStyle(color: Colors.grey, fontSize: 14, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 5),
                  authProvider.isLoading
                      ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                      : Text('${authProvider.currentPoints}', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: AppColors.textDark)),
                ],
              ),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: Colors.orange.shade50, shape: BoxShape.circle),
                child: const Icon(Icons.monetization_on, color: Colors.orange, size: 30),
              ),
            ],
          ),
          const SizedBox(height: 15), // Jarak sedikit diperkecil
          Divider(color: Colors.grey.shade200),
          const SizedBox(height: 10),
          InkWell(
            onTap: () {},
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Text("Tukar Poin Sekarang", style: TextStyle(color: AppColors.primaryGreen, fontWeight: FontWeight.bold)),
                SizedBox(width: 8),
                Icon(Icons.arrow_forward_rounded, size: 18, color: AppColors.primaryGreen)
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildFeatureButtons(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: <Widget>[
        _buildFeatureItem(context, Icons.recycling_rounded, 'Daur Ulang', Colors.green),
        _buildFeatureItem(context, Icons.cleaning_services_rounded, 'Kebersihan', Colors.blue),
        _buildFeatureItem(context, Icons.card_membership_rounded, 'Langganan', Colors.orange),
      ],
    );
  }

  Widget _buildFeatureItem(BuildContext context, IconData icon, String label, Color color) {
    return GestureDetector(
      onTap: () {
        if (label == 'Daur Ulang') {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const ServicePage(serviceType: 'daur_ulang')));
        } else if (label == 'Kebersihan') {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const ServicePage(serviceType: 'jasa_kebersihan')));
        } else if (label == 'Langganan') {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const LanggananPage()));
        }
      },
      child: Column(
        children: [
          Container(
            width: 60, height: 60, // Sedikit diperkecil
            decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textDark)),
        ],
      ),
    );
  }
}