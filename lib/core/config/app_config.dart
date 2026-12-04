class AppConfig {
  static const String appName = 'Newspulse';
  static const String newsApiBaseUrl = 'https://newsapi.org/v2';

  /// Passed at runtime via:
  /// flutter run --dart-define=NEWS_API_KEY=your_key
  /// or VS Code .vscode/launch.json using --dart-define-from-file=.env.json
  static const String newsApiKey = String.fromEnvironment(
    'NEWS_API_KEY',
    defaultValue: '',
  );

  static bool get hasNewsApiKey =>
      newsApiKey.isNotEmpty &&
      newsApiKey != 'REPLACE_WITH_YOUR_NEWSAPI_ORG_KEY';

  /// Strict Home Screen rule: maximum of TWO news articles per section.
  static const int maxArticlesPerHomeSection = 2;

  /// Validates external publisher URLs before opening in browser.
  static Uri? parseSafeArticleUri(String? rawUrl) {
    if (rawUrl == null || rawUrl.trim().isEmpty) return null;
    final uri = Uri.tryParse(rawUrl.trim());
    if (uri == null) return null;
    if (uri.scheme != 'https' && uri.scheme != 'http') return null;
    return uri;
  }
}
