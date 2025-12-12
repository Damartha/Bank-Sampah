import 'package:flutter/material.dart';
import 'package:bank_sampah/Models/model_artikel.dart';
import 'package:bank_sampah/Service/artikel_service.dart';
import 'package:bank_sampah/User/detail_artikel_page.dart';

// Pastikan import AppColors sesuai lokasi file Anda, 
// atau Anda bisa menyalin class AppColors ke dalam file ini jika terpisah.
import 'package:bank_sampah/User/home_page.dart'; // Asumsi AppColors ada di home_page.dart

class AllArticlesPage extends StatelessWidget {
  const AllArticlesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F6), // AppColors.background
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Color(0xFF263238)), // AppColors.textDark
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Info & Edukasi",
          style: TextStyle(color: Color(0xFF263238), fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: FutureBuilder<List<ArticleModel>>(
        future: ArticleService().getAllArticles(),
        builder: (context, snapshot) {
          // 1. Loading State
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFF2E7D32)), // AppColors.primaryGreen
            );
          }
          
          // 2. Error State
          if (snapshot.hasError) {
            return Center(child: Text("Terjadi kesalahan: ${snapshot.error}"));
          }

          // 3. Empty State
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("Belum ada artikel tersedia."));
          }

          final articles = snapshot.data!;
          
          // 4. Data Ada -> Tampilkan List Vertikal
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: articles.length,
            physics: const BouncingScrollPhysics(),
            itemBuilder: (context, index) {
              final article = articles[index];
              return _buildVerticalArticleCard(context, article);
            },
          );
        },
      ),
    );
  }

  Widget _buildVerticalArticleCard(BuildContext context, ArticleModel article) {
    return GestureDetector(
      onTap: () {
        // Navigasi ke Detail Artikel
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => DetailArtikelPage(articleId: article.id)),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.08),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Gambar Besar
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              child: Image.network(
                article.urlImage ?? '',
                height: 180, 
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  height: 180, 
                  color: Colors.grey[200], 
                  child: const Icon(Icons.broken_image, color: Colors.grey)
                ),
              ),
            ),
            // Konten Teks
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                        color: const Color(0xFF2E7D32).withOpacity(0.1), // Green tint
                        borderRadius: BorderRadius.circular(6)
                    ),
                    child: const Text(
                      "Info Terbaru", 
                      style: TextStyle(
                        fontSize: 10, 
                        color: Color(0xFF2E7D32), 
                        fontWeight: FontWeight.bold
                      )
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    article.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF263238),
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.access_time, size: 14, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text(
                        "Baca selengkapnya", 
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                      ),
                    ],
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}