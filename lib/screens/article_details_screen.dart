import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/config/app_config.dart';
import '../core/theme/app_theme.dart';
import '../models/article_model.dart';
import '../providers/app_providers.dart';

class ArticleDetailsScreen extends ConsumerWidget {
  final ArticleModel article;

  const ArticleDetailsScreen({super.key, required this.article});

  Future<void> _openOriginalArticle(BuildContext context) async {
    final uri = AppConfig.parseSafeArticleUri(article.url);
    if (uri == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid article URL.')),
      );
      return;
    }
    final launched = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to open browser for this article.')),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookmarks = ref.watch(bookmarksProvider).valueOrNull ?? [];
    final isBookmarked = bookmarks.any((b) => b.articleUrl == article.url);
    final publishedText =
        DateFormat('MMMM d, yyyy · h:mm a').format(article.publishedAt.toLocal());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Article Details'),
        actions: [
          IconButton(
            tooltip: isBookmarked ? 'Remove bookmark' : 'Save bookmark',
            onPressed: () async {
              final user = ref.read(authServiceProvider).currentUser;
              if (user == null) return;
              final saved = await ref
                  .read(firestoreServiceProvider)
                  .toggleBookmark(userId: user.uid, article: article);
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    saved ? 'Saved to Bookmarks' : 'Removed from Bookmarks',
                  ),
                ),
              );
            },
            icon: Icon(
              isBookmarked
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_border_rounded,
              color: isBookmarked ? AppColors.goldBright : AppColors.white,
            ),
          ),
          IconButton(
            tooltip: 'Share article',
            onPressed: () => Share.share('${article.title}\n${article.url}'),
            icon: const Icon(Icons.share_outlined),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (article.imageUrl.isNotEmpty)
              SizedBox(
                height: 240,
                width: double.infinity,
                child: CachedNetworkImage(
                  imageUrl: article.imageUrl,
                  fit: BoxFit.cover,
                  errorWidget: (_, __, ___) => Container(
                    color: AppColors.navyPrimary,
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.article_outlined,
                      size: 48,
                      color: AppColors.white,
                    ),
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${article.sourceName}  ·  ${article.categoryTag}',
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    article.title,
                    style: Theme.of(context).textTheme.displayLarge?.copyWith(
                          fontSize: 26,
                        ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'By ${article.author}  ·  $publishedText',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const Divider(height: 28),
                  if (article.description.isNotEmpty) ...[
                    Text(
                      article.description,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            height: 1.55,
                          ),
                    ),
                    const SizedBox(height: 14),
                  ],
                  Text(
                    article.content.isNotEmpty
                        ? article.content.replaceAll(RegExp(r'\s*\[\+\d+\s+chars\]$'), '')
                        : 'Open the original publisher dispatch below to read the full coverage.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontSize: 15,
                          height: 1.65,
                        ),
                  ),
                  const SizedBox(height: 28),
                  ElevatedButton.icon(
                    onPressed: () => _openOriginalArticle(context),
                    icon: const Icon(Icons.open_in_new_rounded, size: 18),
                    label: const Text('Read Full Original Article'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
