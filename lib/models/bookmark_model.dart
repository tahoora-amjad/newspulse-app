import 'package:cloud_firestore/cloud_firestore.dart';
import 'article_model.dart';

class BookmarkModel {
  final String id;
  final String userId;
  final String articleTitle;
  final String articleImage;
  final String articleUrl;
  final String articleSource;
  final String articleDescription;
  final DateTime savedAt;

  const BookmarkModel({
    required this.id,
    required this.userId,
    required this.articleTitle,
    required this.articleImage,
    required this.articleUrl,
    required this.articleSource,
    required this.articleDescription,
    required this.savedAt,
  });

  factory BookmarkModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? {};
    final ts = data['savedAt'];
    final DateTime parsedDate = ts is Timestamp ? ts.toDate() : DateTime.now();
    return BookmarkModel(
      id: doc.id,
      userId: (data['userId'] as String?) ?? '',
      articleTitle: (data['articleTitle'] as String?) ?? '',
      articleImage: (data['articleImage'] as String?) ?? '',
      articleUrl: (data['articleUrl'] as String?) ?? '',
      articleSource: (data['articleSource'] as String?) ?? 'Saved Article',
      articleDescription: (data['articleDescription'] as String?) ?? '',
      savedAt: parsedDate,
    );
  }

  ArticleModel toArticleModel() {
    return ArticleModel(
      title: articleTitle,
      description: articleDescription,
      content: articleDescription,
      url: articleUrl,
      imageUrl: articleImage,
      sourceName: articleSource,
      author: articleSource,
      publishedAt: savedAt,
      categoryTag: 'Saved',
    );
  }
}
