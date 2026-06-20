class Article {
  final int id;
  final String title;
  final String? summary;
  final String? imageUrl;
  final String? newsSite;
  final String? url;
  final DateTime? publishedAt;

  Article({
    required this.id,
    required this.title,
    this.summary,
    this.imageUrl,
    this.newsSite,
    this.url,
    this.publishedAt,
  });

  factory Article.fromJson(Map<String, dynamic> json) {
    return Article(
      id: json['id'] as int,
      title: json['title'] as String,
      summary: json['summary'] as String?,
      imageUrl: json['image_url'] as String?,
      newsSite: json['news_site'] as String?,
      url: json['url'] as String?,
      publishedAt: json['published_at'] != null
          ? DateTime.parse(json['published_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'summary': summary,
      'image_url': imageUrl,
      'news_site': newsSite,
      'url': url,
      'published_at': publishedAt?.toIso8601String(),
    };
  }
}
