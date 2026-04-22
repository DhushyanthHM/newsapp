import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:newsapp/Models/Model1.dart';
import 'package:newsapp/services.dart' show ApiService;
import 'package:url_launcher/url_launcher.dart';
import 'article_webview.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  ThemeMode themeMode = ThemeMode.system;

  void toggleTheme(bool isDark) {
    setState(() {
      themeMode = isDark ? ThemeMode.light : ThemeMode.dark;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      theme: ThemeData(
        brightness: Brightness.dark,
        useMaterial3: true,
      ),

      darkTheme: ThemeData(
        brightness: Brightness.light,
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),

      themeMode: themeMode,

      home: NewsScreen(
        onThemeChanged: toggleTheme,
      ),
    );
  }
}
class NewsScreen extends StatefulWidget {
  final Function(bool) onThemeChanged;

  const NewsScreen({super.key, required this.onThemeChanged});

  @override
  State<NewsScreen> createState() => _NewsScreenState();
}

class _NewsScreenState extends State<NewsScreen> {
  late Future<List<Article>> futureNews;
  String selectedCategory = 'general';
  String selectedLanguage = 'en';
  TextEditingController searchController = TextEditingController();
  String searchQuery = '';

  @override
  void initState() {
    super.initState();
    futureNews = ApiService.fetchAndTranslate(
      selectedCategory,
      selectedLanguage,
      searchQuery,
    );
  }

  Future<void> refreshNews() async {
    setState(() {
      futureNews = ApiService.fetchAndTranslate(
        selectedCategory,
        selectedLanguage,
        searchQuery,
      );
    });
  }

  void openUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('News',style: TextStyle(fontWeight: FontWeight.bold),),
        centerTitle: true,
        actions: [
          Switch(
            value: Theme.of(context).brightness == Brightness.dark,
            onChanged: (value) {
              widget.onThemeChanged(value);
            },
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              setState(() {
                selectedLanguage = value;
                futureNews = ApiService.fetchAndTranslate(
                  selectedCategory,
                  selectedLanguage,
                  searchQuery,
                );
              });
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'en', child: Text('English')),
              PopupMenuItem(value: 'hi', child: Text('Hindi')),
              PopupMenuItem(value: 'ta', child: Text('Tamil')),
              PopupMenuItem(value: 'te', child: Text('Telugu')),
            ],
            icon: const Icon(Icons.language),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(10),
            child: TextField(
              controller: searchController,
              decoration: InputDecoration(
                hintText: 'Search news...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: searchController.text.isNotEmpty
                    ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    setState(() {
                      searchController.clear();
                      searchQuery = '';

                      // reload news without search
                      futureNews = ApiService.fetchAndTranslate(
                        selectedCategory,
                        selectedLanguage,
                        searchQuery,
                      );
                    });
                  },
                )
                    : null,

                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),

              onChanged: (value) {
                setState(() {
                  searchQuery = value;
                });
              },

              onSubmitted: (value) {
                setState(() {
                  searchQuery = value;
                  futureNews = ApiService.fetchAndTranslate(
                    selectedCategory,
                    selectedLanguage,
                    searchQuery,
                  );
                });
              },
            ),
          ),
          SizedBox(height: 10,),
          SizedBox(
            height: 50,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: ['general', 'sports', 'technology', 'business'].length,
              separatorBuilder: (context, index) => const SizedBox(width: 2),
              itemBuilder: (context, index) {
                final category = [
                  'general',
                  'sports',
                  'technology',
                  'business',
                ][index];
                return ElevatedButton(
                  onPressed: () {
                    setState(() {
                      selectedCategory = category;
                      futureNews = ApiService.fetchAndTranslate(
                        category,
                        selectedLanguage,
                        searchQuery,
                      );
                    });
                  },
                  child: Text(category),
                );
              },
            ),
          ),
          SizedBox(height: 10,),
          Expanded(
            child: RefreshIndicator(
              onRefresh: refreshNews,
              child: FutureBuilder<List<Article>>(
                future: futureNews,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (snapshot.hasError) {
                    return const Center(child: Text('Error loading news'));
                  } else {
                    final articles = snapshot.data!;
                    return ListView.builder(
                      itemCount: articles.length,
                      itemBuilder: (context, index) {
                        final article = articles[index];

                        return GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    ArticleWebView(url: article.url),
                              ),
                            );
                          },
                          child: Card(
                            margin: const EdgeInsets.all(10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // 🖼 IMAGE
                                if (article.imageUrl.isNotEmpty)
                                  ClipRRect(
                                    borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(15),
                                    ),
                                    child: Image.network(
                                      article.imageUrl,
                                      height: 200,
                                      width: double.infinity,
                                      fit: BoxFit.cover,
                                      errorBuilder:
                                          (context, error, stackTrace) {
                                            return Container(
                                              height: 200,
                                              color: Colors.grey[300],
                                              child: const Icon(
                                                Icons.broken_image,
                                              ),
                                            );
                                          },
                                    ),
                                  )
                                else
                                  Container(
                                    height: 200,
                                    color: Colors.grey[300],
                                    child: const Icon(
                                      Icons.image_not_supported,
                                    ),
                                  ),

                                // 📰 TITLE
                                Padding(
                                  padding: const EdgeInsets.all(10),
                                  child: Text(
                                    article.title,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),

                                // 📄 DESCRIPTION
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                  ),
                                  child: Text(
                                    article.description,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),

                                const SizedBox(height: 10),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  }
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
