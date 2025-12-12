import 'package:flutter/material.dart';
import 'package:bank_sampah/Models/model_artikel.dart';
import 'package:bank_sampah/Service/artikel_service.dart';

class DetailArtikelPage extends StatefulWidget {
  final int articleId;

  const DetailArtikelPage({super.key, required this.articleId});

  @override
  State<DetailArtikelPage> createState() => _DetailArtikelPageState();
}

class _DetailArtikelPageState extends State<DetailArtikelPage> {
  late Future<ArticleModel> _detailFuture;

  @override
  void initState() {
    super.initState();
    // Memanggil service getDetailArticle berdasarkan ID yang dikirim
    _detailFuture = ArticleService().getDetailArticle(widget.articleId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: FutureBuilder<ArticleModel>(
        future: _detailFuture,
        builder: (context, snapshot) {
          // 1. Loading State
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.green));
          }

          // 2. Error State
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.red),
                  const SizedBox(height: 16),
                  Text("Gagal memuat artikel:\n${snapshot.error}", textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _detailFuture = ArticleService().getDetailArticle(widget.articleId);
                      });
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                    child: const Text("Coba Lagi"),
                  )
                ],
              ),
            );
          }

          // 3. Data Loaded
          if (!snapshot.hasData) {
            return const Center(child: Text("Artikel tidak ditemukan"));
          }

          final article = snapshot.data!;

          // --- UI UTAMA (MODERN SCROLL) ---
          return CustomScrollView(
            slivers: [
              // HEADER GAMBAR YANG BISA DISCROLL (SliverAppBar)
              SliverAppBar(
                expandedHeight: 300.0, // Tinggi gambar header
                pinned: true, // AppBar tetap nempel di atas saat scroll
                backgroundColor: Colors.green,
                leading: Container(
                  margin: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.5), // Lingkaran transparan di belakang tombol back
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.black),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      // Gambar Artikel
                      Image.network(
                        article.urlImage ?? '',
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: Colors.grey[300],
                          child: const Icon(Icons.broken_image, size: 50, color: Colors.grey),
                        ),
                      ),
                      // Gradient Gelap di Bawah Gambar (Agar teks putih terbaca jika ada)
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Colors.transparent, Colors.black26],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // ISI KONTEN (Body)
              SliverToBoxAdapter(
                child: Container(
                  // Efek lengkung menarik ke atas
                  transform: Matrix4.translationValues(0.0, -20.0, 0.0), 
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
                  ),
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Garis Indikator Kecil (Hiasan)
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          margin: const EdgeInsets.only(bottom: 20),
                          decoration: BoxDecoration(
                            color: Colors.grey[300],
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),

                      // Judul Artikel
                      Text(
                        article.title,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                          height: 1.3,
                        ),
                      ),
                      
                      const SizedBox(height: 16),

                      // Info Metadata (Penulis & Tanggal)
                      Row(
                        children: [
                          _buildMetadataItem(
                            Icons.person_outline, 
                            "Penulis: ${article.postBy}", // Tampilkan ID atau Nama jika ada
                            Colors.blue,
                          ),
                          const SizedBox(width: 16),
                          _buildMetadataItem(
                            Icons.calendar_today_outlined, 
                            _formatDate(article.createdAt), // Format tanggal sederhana
                            Colors.orange,
                          ),
                        ],
                      ),

                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 20),
                        child: Divider(thickness: 1, color: Color(0xFFEEEEEE)),
                      ),

                      // Deskripsi / Isi Berita
                      Text(
                        article.description,
                        textAlign: TextAlign.justify, // Rata kiri-kanan
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.black54,
                          height: 1.8, // Jarak antar baris agar nyaman dibaca
                        ),
                      ),
                      
                      const SizedBox(height: 50), // Jarak aman bawah
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // Widget kecil untuk icon + teks (Penulis/Tanggal)
  Widget _buildMetadataItem(IconData icon, String text, Color color) {
    return Row(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 6),
        Text(
          text,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  // Helper format tanggal sederhana (Ambil 10 karakter pertama: YYYY-MM-DD)
  String _formatDate(String dateString) {
    if (dateString.length >= 10) {
      return dateString.substring(0, 10);
    }
    return dateString;
  }
}