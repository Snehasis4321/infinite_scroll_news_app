import 'package:flutter/material.dart';
import 'package:infinite_scroll_news_app/models/article.dart';
import 'package:infinite_scroll_news_app/screens/web_view_page.dart';
import 'package:infinite_scroll_news_app/services/news_service.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _searchController = TextEditingController();
  final _newsService = NewsService();
  List<Article> _articles = [];
  bool _isLoading = false;

  Future<void> _search(String query) async {
    if (query.isEmpty) return;

    setState(() => _isLoading = true);

    try {
      final results = await _newsService.fetchNews(search: query);
      setState(() {
        _articles = results;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _searchController,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Search news...',
            border: InputBorder.none,
          ),
          onSubmitted: _search,
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _articles.isEmpty
          ? const Center(child: Text('Search for news'))
          : ListView.builder(
              itemCount: _articles.length,
              itemBuilder: (context, index) {
                final article = _articles[index];
                return ListTile(
                  leading: article.imageUrl.isNotEmpty
                      ? Image.network(
                          article.imageUrl,
                          width: 80,
                          fit: BoxFit.cover,
                        )
                      : const Icon(Icons.article),
                  title: Text(article.title, maxLines: 2),
                  subtitle: Text(article.source),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          WebViewPage(url: article.url, title: article.title),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
