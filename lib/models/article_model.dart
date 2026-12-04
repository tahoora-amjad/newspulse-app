class ArticleModel {
  final String title;
  final String description;
  final String content;
  final String url;
  final String imageUrl;
  final String sourceName;
  final String author;
  final DateTime publishedAt;
  final String categoryTag;

  const ArticleModel({
    required this.title,
    required this.description,
    required this.content,
    required this.url,
    required this.imageUrl,
    required this.sourceName,
    required this.author,
    required this.publishedAt,
    this.categoryTag = 'General',
  });

  factory ArticleModel.fromNewsApi(
    Map<String, dynamic> json, {
    String categoryTag = 'General',
  }) {
    final sourceMap = json['source'] as Map<String, dynamic>?;
    final rawPublished = json['publishedAt'] as String?;
    return ArticleModel(
      title: (json['title'] as String?)?.trim() ?? 'Untitled Dispatch',
      description: (json['description'] as String?)?.trim() ?? '',
      content: (json['content'] as String?)?.trim() ?? '',
      url: (json['url'] as String?)?.trim() ?? '',
      imageUrl: (json['urlToImage'] as String?)?.trim() ?? '',
      sourceName: (sourceMap?['name'] as String?)?.trim() ?? 'Newspulse Wire',
      author: (json['author'] as String?)?.trim() ?? 'Editorial Desk',
      publishedAt: rawPublished != null
          ? (DateTime.tryParse(rawPublished) ?? DateTime.now())
          : DateTime.now(),
      categoryTag: categoryTag,
    );
  }
}
