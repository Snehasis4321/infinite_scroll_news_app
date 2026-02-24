// Simplified Article model
class Article {
  final String title;
  final String description;
  final String url;
  final String imageUrl;
  final String source;
  final String publishedAt;

  Article({
    required this.title,
    required this.description,
    required this.url,
    required this.imageUrl,
    required this.source,
    required this.publishedAt,
  });

  // Parse from API response
  factory Article.fromJson(Map<String, dynamic> data) {
    return Article(
      title: data['title'] ?? 'No Title',
      description: data['description'] ?? '',
      url: data['url'] ?? '',
      imageUrl: data['urlToImage'] ?? '',
      source: data['source']['name'] ?? 'Unknown',
      publishedAt: data['publishedAt'] ?? '',
    );
  }
}
