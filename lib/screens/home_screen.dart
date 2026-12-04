import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import '../core/config/app_config.dart';
import '../core/theme/app_theme.dart';
import '../core/widgets/error_state_view.dart';
import '../core/widgets/news_card.dart';
import '../core/widgets/newspulse_logo.dart';
import '../core/widgets/shimmer_news_card.dart';
import '../models/article_model.dart';
import '../providers/app_providers.dart';
import 'article_details_screen.dart';
import 'bookmarks_screen.dart';
import 'category_screen.dart';
import 'search_results_screen.dart';
import 'user_profile_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _navIndex = 0;
  final List<int> _tabHistory = [];

  void _selectTab(int nextIndex) {
    if (nextIndex == _navIndex) return;
    setState(() {
      _tabHistory.add(_navIndex);
      if (_tabHistory.length > 12) {
        _tabHistory.removeAt(0);
      }
      _navIndex = nextIndex;
    });
  }

  void _handleEmbeddedBack() {
    setState(() {
      if (_tabHistory.isNotEmpty) {
        _navIndex = _tabHistory.removeLast();
      } else {
        _navIndex = 0;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _HomeFeedTab(
        onOpenCategory: (category) {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => CategoryScreen(initialCategory: category),
            ),
          );
        },
      ),
      CategoryScreen(
        initialCategory: 'Gold Currency',
        embedded: true,
        onBack: _handleEmbeddedBack,
      ),
      BookmarksScreen(
        embedded: true,
        onBack: _handleEmbeddedBack,
      ),
      UserProfileScreen(
        embedded: true,
        onBack: _handleEmbeddedBack,
      ),
    ];

    return Scaffold(
      body: IndexedStack(index: _navIndex, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _navIndex,
        onDestinationSelected: _selectTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.newspaper_outlined),
            selectedIcon: Icon(Icons.newspaper_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view_rounded),
            label: 'Categories',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmark_border_rounded),
            selectedIcon: Icon(Icons.bookmark_rounded),
            label: 'Bookmarks',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class _HomeFeedTab extends ConsumerStatefulWidget {
  final ValueChanged<String> onOpenCategory;
  const _HomeFeedTab({required this.onOpenCategory});

  @override
  ConsumerState<_HomeFeedTab> createState() => _HomeFeedTabState();
}

class _HomeFeedTabState extends ConsumerState<_HomeFeedTab> {
  Timer? _autoSyncTimer;
  DateTime _lastUpdated = DateTime.now();

  static const Map<String, String> _sectionToCategoryRoute = {
    'Latest News': 'Top Headlines',
    'Top Headlines': 'Top Headlines',
    'Trending News': 'Trending',
    'Business News': 'Business',
    'Sports News': 'Sports',
    'Entertainment News': 'Entertainment',
    'Health News': 'Health',
    'Science News': 'Science',
  };

  @override
  void initState() {
    super.initState();
    _autoSyncTimer = Timer.periodic(const Duration(minutes: 2), (_) {
      if (!mounted) return;
      ref.invalidate(homeSectionsProvider);
      setState(() => _lastUpdated = DateTime.now());
    });
  }

  @override
  void dispose() {
    _autoSyncTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sectionsAsync = ref.watch(homeSectionsProvider);
    final pulseAsync = ref.watch(liveMarketPulseProvider);
    final bookmarks = ref.watch(bookmarksProvider).valueOrNull ?? [];
    final bookmarkedUrls = bookmarks.map((b) => b.articleUrl).toSet();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final onOpenCategory = widget.onOpenCategory;
    final updatedLabel = DateFormat('HH:mm').format(_lastUpdated);

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 62,
        titleSpacing: 16,
        title: const NewspulseLogo(size: 34, showWordmark: true),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            color: AppColors.white.withValues(alpha: 0.12),
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh live news',
            onPressed: () {
              ref.invalidate(homeSectionsProvider);
            },
            icon: const Icon(Icons.refresh_rounded, size: 22),
          ),
          IconButton(
            tooltip: 'Search news',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SearchResultsScreen()),
              );
            },
            icon: const Icon(Icons.search_rounded, size: 22),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: IconButton(
              tooltip: 'Toggle Light / Dark Mode',
              onPressed: () =>
                  ref.read(themeModeProvider.notifier).toggleTheme(),
              icon: Icon(
                isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                size: 22,
              ),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.royalBlue,
        onRefresh: () async {
          ref.invalidate(homeSectionsProvider);
          await ref.read(homeSectionsProvider.future);
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            // Live Gold & Dollar Pulse synced from Firebase Realtime Database
            pulseAsync.when(
              data: (pulse) => Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.navyPrimary,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Gold & Dollar Live Wire',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                color: AppColors.goldBright,
                              ),
                        ),
                        TextButton(
                          onPressed: () => onOpenCategory('Gold Currency'),
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.white,
                            padding: EdgeInsets.zero,
                            minimumSize: const Size(44, 32),
                          ),
                          child: const Text('Gold Currency >'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _MarketMetric(
                            label: 'XAU / USD',
                            value: pulse.goldUsdPrice,
                            delta: pulse.goldChange,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _MarketMetric(
                            label: 'USD Index',
                            value: pulse.dollarIndex,
                            delta: pulse.dollarChange,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      pulse.breakingHeadline,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.white.withValues(alpha: 0.8),
                          ),
                    ),
                  ],
                ),
              ),
              loading: () => const SizedBox(height: 8),
              error: (_, __) => const SizedBox.shrink(),
            ),
            const SizedBox(height: 14),

            // Quick Category Strip
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: const [
                  'Gold Currency',
                  'Trending',
                  'Sports',
                  'Health',
                  'Science',
                ].map((cat) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ActionChip(
                      label: Text(cat),
                      onPressed: () => onOpenCategory(cat),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),

            // 8 Required Home Sections — Max 2 articles per section
            sectionsAsync.when(
              loading: () => Column(
                children: List.generate(4, (_) => const ShimmerNewsCard()),
              ),
              error: (err, _) => ErrorStateView(
                title: 'Unable to load news feed',
                message: err.toString(),
                onRetry: () => ref.invalidate(homeSectionsProvider),
              ),
              data: (sections) {
                if (sections.isEmpty) {
                  return const ErrorStateView(
                    title: 'No headlines available',
                    message: 'Pull down to refresh the latest dispatches.',
                  );
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: sections.entries.map((entry) {
                    final sectionTitle = entry.key;
                    final isHorizontalLatest = sectionTitle == 'Latest News';
                    final isTrending = sectionTitle == 'Trending News';
                    final cap = isHorizontalLatest
                        ? 6
                        : isTrending
                            ? 4
                            : AppConfig.maxArticlesPerHomeSection;
                    final articles = entry.value.take(cap).toList();

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  sectionTitle,
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineMedium,
                                ),
                                if (isTrending)
                                  Text(
                                    'Updated $updatedLabel · Auto-sync',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall,
                                  ),
                              ],
                            ),
                            TextButton(
                              onPressed: () => onOpenCategory(
                                _sectionToCategoryRoute[sectionTitle] ??
                                    'Top Headlines',
                              ),
                              child: const Text('View all'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        if (articles.isEmpty)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: Text(
                              'No recent stories in $sectionTitle.',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          )
                        else if (isHorizontalLatest)
                          SizedBox(
                            height: 232,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: articles.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(width: 12),
                              itemBuilder: (context, idx) {
                                final article = articles[idx];
                                return SizedBox(
                                  width: 268,
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(18),
                                    child: InkWell(
                                      onTap: () =>
                                          _openDetails(context, article),
                                      child: Stack(
                                        fit: StackFit.expand,
                                        children: [
                                          if (article.imageUrl.isNotEmpty)
                                            Image.network(
                                              article.imageUrl,
                                              fit: BoxFit.cover,
                                              errorBuilder: (_, __, ___) =>
                                                  Container(
                                                color: AppColors.navyPrimary,
                                              ),
                                            )
                                          else
                                            Container(
                                                color: AppColors.navyPrimary),
                                          Container(
                                            decoration: const BoxDecoration(
                                              gradient: LinearGradient(
                                                begin: Alignment.topCenter,
                                                end: Alignment.bottomCenter,
                                                colors: [
                                                  Colors.transparent,
                                                  Color(0xD9071224),
                                                ],
                                              ),
                                            ),
                                          ),
                                          Positioned(
                                            left: 14,
                                            right: 14,
                                            bottom: 14,
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  '${article.sourceName} · ${article.publishedAt }',
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    color: AppColors.goldBright,
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  article.title,
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .titleLarge
                                                      ?.copyWith(
                                                        color: AppColors.white,
                                                        fontSize: 16,
                                                      ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          )
                        else
                          ...articles.map(
                            (article) => NewsCard(
                              article: article,
                              isBookmarked: bookmarkedUrls.contains(article.url),
                              onTap: () => _openDetails(context, article),
                              onBookmarkTap: () =>
                                  _toggleBookmark(context, ref, article),
                              onShareTap: () => Share.share(
                                '${article.title}\n${article.url}',
                              ),
                            ),
                          ),
                        const SizedBox(height: 14),
                      ],
                    );
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _openDetails(BuildContext context, ArticleModel article) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ArticleDetailsScreen(article: article),
      ),
    );
  }

  Future<void> _toggleBookmark(
    BuildContext context,
    WidgetRef ref,
    ArticleModel article,
  ) async {
    final user = ref.read(authServiceProvider).currentUser;
    if (user == null) return;
    final saved = await ref.read(firestoreServiceProvider).toggleBookmark(
          userId: user.uid,
          article: article,
        );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(saved ? 'Saved to Bookmarks' : 'Removed from Bookmarks'),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}

class _MarketMetric extends StatelessWidget {
  final String label;
  final String value;
  final String delta;

  const _MarketMetric({
    required this.label,
    required this.value,
    required this.delta,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.navySurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.darkBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: AppColors.white.withValues(alpha: 0.72),
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            delta,
            style: const TextStyle(
              color: AppColors.goldBright,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
