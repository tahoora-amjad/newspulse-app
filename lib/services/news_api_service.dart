import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../core/config/app_config.dart';
import '../models/article_model.dart';

class NewsApiException implements Exception {
  final String message;
  const NewsApiException(this.message);

  @override
  String toString() => message;
}

class NewsApiService {
  final http.Client _client;

  NewsApiService({http.Client? client}) : _client = client ?? http.Client();

  void _ensureConfigured() {
    if (!AppConfig.hasNewsApiKey) {
      throw const NewsApiException(
        'NEWS_API_KEY is not configured. Copy .env.json.example to .env.json and add your NewsAPI.org key.',
      );
    }
  }

  Future<List<ArticleModel>> _getArticles(
    Uri uri, {
    required String categoryTag,
    int? limit,
  }) async {
    _ensureConfigured();
    try {
      final response = await _client
          .get(
            uri,
            headers: {'X-Api-Key': AppConfig.newsApiKey},
          )
          .timeout(const Duration(seconds: 15));

      final body = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode == 401) {
        throw const NewsApiException('Invalid NewsAPI key. Check your .env.json configuration.');
      }
      if (response.statusCode == 429) {
        throw const NewsApiException('NewsAPI rate limit reached. Please try again shortly.');
      }
      if (response.statusCode != 200 || body['status'] != 'ok') {
        throw NewsApiException(
          (body['message'] as String?) ?? 'Unable to load news articles.',
        );
      }

      final rawList = (body['articles'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .where((item) =>
              (item['title'] as String?) != null &&
              !(item['title'] as String).contains('[Removed]') &&
              (item['url'] as String?) != null)
          .map((item) =>
              ArticleModel.fromNewsApi(item, categoryTag: categoryTag))
          .toList();

      if (limit != null && rawList.length > limit) {
        return rawList.take(limit).toList();
      }
      return rawList;
    } on SocketException {
      throw const NewsApiException(
        'No internet connection. Please check your network and pull to refresh.',
      );
    } on FormatException {
      throw const NewsApiException('Unexpected response from NewsAPI.');
    }
  }

  /// Home Screen sections: strictly capped at max 2 articles per section.
  Future<Map<String, List<ArticleModel>>> fetchHomeSections() async {
    final results = await Future.wait([
      fetchLatestNews(limit: 6),
      fetchTopHeadlines(limit: AppConfig.maxArticlesPerHomeSection),
      fetchTrendingNews(limit: 4),
      fetchCategoryNews('business', tag: 'Business News', limit: AppConfig.maxArticlesPerHomeSection),
      fetchCategoryNews('sports', tag: 'Sports News', limit: AppConfig.maxArticlesPerHomeSection),
      fetchCategoryNews('entertainment', tag: 'Entertainment News', limit: AppConfig.maxArticlesPerHomeSection),
      fetchCategoryNews('health', tag: 'Health News', limit: AppConfig.maxArticlesPerHomeSection),
      fetchCategoryNews('science', tag: 'Science News', limit: AppConfig.maxArticlesPerHomeSection),
    ]);

    return {
      'Latest News': results[0],
      'Top Headlines': results[1],
      'Trending News': results[2],
      'Business News': results[3],
      'Sports News': results[4],
      'Entertainment News': results[5],
      'Health News': results[6],
      'Science News': results[7],
    };
  }

  Future<List<ArticleModel>> fetchLatestNews({int limit = 20, int page = 1}) {
    final uri = Uri.parse('${AppConfig.newsApiBaseUrl}/everything').replace(
      queryParameters: {
        'q': 'global OR gold OR dollar OR economy',
        'language': 'en',
        'sortBy': 'publishedAt',
        'pageSize': limit.toString(),
        'page': page.toString(),
      },
    );
    return _getArticles(uri, categoryTag: 'Latest News', limit: limit);
  }

  Future<List<ArticleModel>> fetchTopHeadlines({int limit = 20, int page = 1}) {
    final uri = Uri.parse('${AppConfig.newsApiBaseUrl}/top-headlines').replace(
      queryParameters: {
        'language': 'en',
        'pageSize': limit.toString(),
        'page': page.toString(),
      },
    );
    return _getArticles(uri, categoryTag: 'Top Headlines', limit: limit);
  }

  Future<List<ArticleModel>> fetchTrendingNews({int limit = 20, int page = 1}) {
    final uri = Uri.parse('${AppConfig.newsApiBaseUrl}/everything').replace(
      queryParameters: {
        'q': 'breaking OR markets OR technology OR world',
        'language': 'en',
        'sortBy': 'popularity',
        'pageSize': limit.toString(),
        'page': page.toString(),
      },
    );
    return _getArticles(uri, categoryTag: 'Trending', limit: limit);
  }

  Future<List<ArticleModel>> fetchGoldCurrencyNews({int limit = 20, int page = 1}) {
    final uri = Uri.parse('${AppConfig.newsApiBaseUrl}/everything').replace(
      queryParameters: {
        'q': '"gold price" OR "US dollar" OR bullion OR forex',
        'language': 'en',
        'sortBy': 'publishedAt',
        'pageSize': limit.toString(),
        'page': page.toString(),
      },
    );
    return _getArticles(uri, categoryTag: 'Gold Currency', limit: limit);
  }

  Future<List<ArticleModel>> fetchCategoryNews(
    String newsApiCategory, {
    String? tag,
    int limit = 20,
    int page = 1,
  }) {
    final uri = Uri.parse('${AppConfig.newsApiBaseUrl}/top-headlines').replace(
      queryParameters: {
        'category': newsApiCategory,
        'language': 'en',
        'pageSize': limit.toString(),
        'page': page.toString(),
      },
    );
    return _getArticles(
      uri,
      categoryTag: tag ?? newsApiCategory,
      limit: limit,
    );
  }

  Future<List<ArticleModel>> fetchByCategoryKey(
    String categoryKey, {
    int page = 1,
    int pageSize = 15,
  }) {
    switch (categoryKey) {
      case 'Gold Currency':
        return fetchGoldCurrencyNews(limit: pageSize, page: page);
      case 'Trending':
        return fetchTrendingNews(limit: pageSize, page: page);
      case 'Sports':
        return fetchCategoryNews('sports', tag: 'Sports', limit: pageSize, page: page);
      case 'Health':
        return fetchCategoryNews('health', tag: 'Health', limit: pageSize, page: page);
      case 'Science':
        return fetchCategoryNews('science', tag: 'Science', limit: pageSize, page: page);
      case 'Business':
        return fetchCategoryNews('business', tag: 'Business', limit: pageSize, page: page);
      case 'Entertainment':
        return fetchCategoryNews('entertainment', tag: 'Entertainment', limit: pageSize, page: page);
      case 'Top Headlines':
        return fetchTopHeadlines(limit: pageSize, page: page);
      default:
        return fetchLatestNews(limit: pageSize, page: page);
    }
  }

  Future<List<ArticleModel>> searchNews(String query, {int page = 1}) {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return Future.value([]);
    final uri = Uri.parse('${AppConfig.newsApiBaseUrl}/everything').replace(
      queryParameters: {
        'q': trimmed,
        'searchIn': 'title,description',
        'language': 'en',
        'sortBy': 'relevancy',
        'pageSize': '20',
        'page': page.toString(),
      },
    );
    return _getArticles(uri, categoryTag: 'Search');
  }
}
