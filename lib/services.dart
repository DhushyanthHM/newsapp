import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:newsapp/Models/Model1.dart';
import 'package:translator/translator.dart';

class ApiService {
  static const String apiKey = "6cba4ba3f783a94e222bb79b0d8be5a3";

  static Future<List<Article>> fetchAndTranslate(
      String category,
      String targetLang,
      String query,
      ) async {
    final translator = GoogleTranslator();

    final url = Uri.parse(
      'https://gnews.io/api/v4/top-headlines?'
          'category=$category&'
          'q=$query&'
          'lang=$targetLang&'
          'token=$apiKey',
    );

    final response = await http.get(url);
    print("Hello world");
    print(response.statusCode);
    print(response.body);

    if (response.statusCode != 200) {
      throw Exception("Failed to load news");
    }

    final data = jsonDecode(response.body);
    List articles = data['articles'];

    List<Article> translatedArticles = [];

    for (var e in articles) {
      String title = e['title'] ?? '';
      String desc = e['description'] ?? '';

      // 🌍 Translate only if NOT English
      if (targetLang != 'en') {
        try {
          title = (await translator.translate(title, to: targetLang)).text;
          desc = (await translator.translate(desc, to: targetLang)).text;
        } catch (e) {
          // fallback if translation fails
        }
      }

      translatedArticles.add(
        Article(
          title: title,
          description: desc,
          url: e['url'] ?? '',
          imageUrl: e['image'] ?? '',
        ),
      );
    }

    return translatedArticles;
  }
}