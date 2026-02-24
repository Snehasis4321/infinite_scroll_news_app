import 'package:flutter/material.dart';
import 'package:infinite_scroll_news_app/models/article.dart';
import 'package:infinite_scroll_news_app/screens/search_page.dart';
import 'package:infinite_scroll_news_app/screens/web_view_page.dart';
import 'package:infinite_scroll_news_app/services/news_service.dart';
import 'package:infinite_scroll_news_app/widgets/fullscreen_news_card.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final NewsService _newsService = NewsService();
  final List<Article> _articles = [];
  bool _isLoading = false;
  int _currentPage = 1;

  // Function to call api and load news
  Future<void> _loadNews() async {
    if (_isLoading) return;

    setState(() => _isLoading = true);

    try {
      final newArticles = await _newsService.fetchNews(page: _currentPage);
      setState(() {
        _articles.addAll(newArticles);
        _currentPage++;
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
  void initState() {
    _loadNews();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text("News Feed", style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SearchPage()),
              );
            },
            icon: Icon(Icons.search),
          ),
        ],
      ),
      body: _articles.isEmpty && _isLoading
          ? Center(child: CircularProgressIndicator())
          : PageView.builder(
              scrollDirection: Axis.vertical,
              itemCount: _articles.length,
              onPageChanged: (index) {
                // Load more when near the end
                if (index >= _articles.length - 2) _loadNews();
              },
              itemBuilder: (context, index) => FullscreenNewsCard(
                article: _articles[index],
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => WebViewPage(
                        url: _articles[index].url,
                        title: _articles[index].title,
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}
