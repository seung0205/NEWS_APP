import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:url_launcher/url_launcher.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Intereseted News',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: SearchPage(),
    );
  }
}

class SearchPage extends StatefulWidget {
  @override
  _SearchPageState createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _controller = TextEditingController();
  List<dynamic> _results = [];
  List<dynamic> _likedArticles = [];
  bool _isLoading = false;
  String? _selectedCategory;

  final Map<String, String> _categories = {
    '정치': '100',
    '경제': '101',
    '사회': '102',
    '생활/문화': '103',
    'IT/과학': '104',
  };

  Future<void> _searchNews(String keyword) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final response = await http.post(
        Uri.parse('http://192.168.45.193:5000/search'),
        body: {'keyword': keyword},
      );

      if (response.statusCode == 200) {
        setState(() {
          _results = json.decode(response.body);
          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
        });
        print('Failed to load data. Status code: ${response.statusCode}');
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      print('Failed to load data. Error: $e');
    }
  }

  Future<void> _searchCategoryNews(String category) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final response = await http.post(
        Uri.parse('http://192.168.45.193:5000/section_search'),
        body: {'section': category},
      );

      if (response.statusCode == 200) {
        setState(() {
          _results = json.decode(response.body).values.first;
          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
        });
        print('Failed to load data. Status code: ${response.statusCode}');
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      print('Failed to load data. Error: $e');
    }
  }

  void _launchURL(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      throw 'Could not launch $url';
    }
  }

  void _toggleLikeArticle(dynamic article) {
    setState(() {
      if (_likedArticles.contains(article)) {
        _likedArticles.remove(article);
      } else {
        _likedArticles.add(article);
      }
    });
  }

  bool _isLiked(dynamic article) {
    return _likedArticles.contains(article);
  }

  void _viewLikedArticles() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => LikedArticlesPage(
          articles: _likedArticles,
          onToggleLike: _toggleLikeArticle,
          isLiked: _isLiked,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Interested News'),
        actions: [
          IconButton(
            icon: Icon(Icons.favorite),
            onPressed: _viewLikedArticles,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              decoration: InputDecoration(
                labelText: 'Search For Your Interested News!',
                border: OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: Icon(Icons.search),
                  onPressed: () {
                    if (_controller.text.isNotEmpty) {
                      _searchNews(_controller.text);
                    }
                  },
                ),
              ),
            ),
            SizedBox(height: 20),
            DropdownButtonFormField<String>(
              value: _selectedCategory,
              decoration: InputDecoration(
                labelText: 'Select Your Interested Section',
                border: OutlineInputBorder(),
              ),
              items: _categories.keys.map((String key) {
                return DropdownMenuItem<String>(
                  value: _categories[key],
                  child: Text(key),
                );
              }).toList(),
              onChanged: (newValue) {
                setState(() {
                  _selectedCategory = newValue;
                });
                if (_selectedCategory != null) {
                  _searchCategoryNews(_selectedCategory!);
                }
              },
            ),
            SizedBox(height: 20),
            _isLoading
                ? CircularProgressIndicator()
                : Expanded(
                    child: ListView.builder(
                      itemCount: _results.length,
                      itemBuilder: (context, index) {
                        final article = _results[index];
                        return Card(
                          child: ListTile(
                            title: Text(article['title']),
                            trailing: IconButton(
                              icon: Icon(
                                _isLiked(article)
                                    ? Icons.favorite
                                    : Icons.favorite_border,
                                color: _isLiked(article) ? Colors.red : null,
                              ),
                              onPressed: () {
                                _toggleLikeArticle(article);
                              },
                            ),
                            onTap: () {
                              _launchURL(article['url']);
                            },
                          ),
                        );
                      },
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}

class LikedArticlesPage extends StatefulWidget {
  final List<dynamic> articles;
  final Function(dynamic) onToggleLike;
  final bool Function(dynamic) isLiked;

  LikedArticlesPage({
    required this.articles,
    required this.onToggleLike,
    required this.isLiked,
  });

  @override
  _LikedArticlesPageState createState() => _LikedArticlesPageState();
}

class _LikedArticlesPageState extends State<LikedArticlesPage> {
  void _launchURL(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      throw 'Could not launch $url';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Liked News'),
      ),
      body: ListView.builder(
        itemCount: widget.articles.length,
        itemBuilder: (context, index) {
          final article = widget.articles[index];
          return Card(
            child: ListTile(
              title: Text(article['title']),
              trailing: IconButton(
                icon: Icon(
                  widget.isLiked(article)
                      ? Icons.favorite
                      : Icons.favorite_border,
                  color: widget.isLiked(article) ? Colors.red : null,
                ),
                onPressed: () {
                  setState(() {
                    widget.onToggleLike(article);
                  });
                },
              ),
              onTap: () {
                _launchURL(article['url']);
              },
            ),
          );
        },
      ),
    );
  }
}
