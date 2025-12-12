class ArticleModel {
  final int id;
  final String title;
  final String description;
  final String? image;     // Path relatif (ex: article/foto.png)
  final String? urlImage;  // URL lengkap (ex: https://domain.../foto.png)
  final String postBy;
  final String createdAt;

  ArticleModel({
    required this.id,
    required this.title,
    required this.description,
    this.image,
    this.urlImage,
    required this.postBy,
    required this.createdAt,
  });

  factory ArticleModel.fromJson(Map<String, dynamic> json) {
    return ArticleModel(
      id: json['id'],
      title: json['title'] ?? 'Tanpa Judul',
      description: json['description'] ?? '',
      image: json['image'],
      urlImage: json['url_image'], // Gunakan ini untuk menampilkan gambar di UI
      postBy: json['post_by'].toString(), // Convert ke string jaga-jaga jika API kirim int
      createdAt: json['created_at'] ?? '-',
    );
  }
}