import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:infinite_scroll_news_app/models/article.dart';

class NewsService {
  static const String _apiUrl =
      'https://698af0ea0013e143a638.sfo.appwrite.run/';

  // Fetch news from API
  Future<List<Article>> fetchNews({int page = 1, String search = ''}) async {
    final uri = Uri.parse(_apiUrl).replace(
      queryParameters: {
        'page': page.toString(),
        if (search.isNotEmpty) 'search': search,
      },
    );

    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['success'] == true) {
        final List articles = data['articles'];
        return articles.map((json) => Article.fromJson(json)).toList();
      }
    }
    throw Exception('Failed to load news');
  }
}
