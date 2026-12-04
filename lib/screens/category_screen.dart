import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import '../core/theme/app_theme.dart';
import '../core/widgets/error_state_view.dart';
import '../core/widgets/news_card.dart';
import '../core/widgets/shimmer_news_card.dart';
import '../models/article_model.dart';
import '../providers/app_providers.dart';
import 'article_details_screen.dart';
import 'search_results_screen.dart';

class CategoryScreen extends ConsumerStatefulWidget {
  final String initialCategory;
  final bool embedded;
  final VoidCallback? onBack;

  const CategoryScreen({
    super.key,
    this.initialCategory = 'Gold Currency',
    this.embedded = false,
    this.onBack,
  });

  @override
  ConsumerState<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends ConsumerState<CategoryScreen> {
  static const List<String> _categories = [
    'Gold Currency',
    'Trending',
    'Sports',
    'Health',
    'Science',
    'Business',
    'Entertainment',
    'Top Headlines',
  ];

  final ScrollController _scrollController = ScrollController();
  late String _selectedCategory;
  List<ArticleModel> _articles = [];
  int _currentPage = 1;
  bool _initialLoading = true;
  bool _loadingMore = false;
  bool _hasMore = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.initialCategory;
    _scrollController.addListener(_onScroll);
    _loadInitial();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients || _loadingMore || !_hasMore) return;
    final threshold = _scrollController.position.maxScrollExtent - 260;
    if (_scrollController.position.pixels >= threshold) {
      _loadNextPage();
    }
  }

  Future<void> _loadInitial() async {
    setState(() {
      _initialLoading = true;
      _error = null;
      _currentPage = 1;
      _hasMore = true;
    });

    try {
      final items = await ref
          .read(newsApiServiceProvider)
          .fetchByCategoryKey(_selectedCategory, page: 1, pageSize: 15);
      if (!mounted) return;
      setState(() {
        _articles = items;
        _initialLoading = false;
        _hasMore = items.length >= 15;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _initialLoading = false;
      });
    }
  }

  Future<void> _loadNextPage() async {
    setState(() => _loadingMore = true);
    final nextPage = _currentPage + 1;
    try {
      final more = await ref
          .read(newsApiServiceProvider)
          .fetchByCategoryKey(_selectedCategory, page: nextPage, pageSize: 15);
      if (!mounted) return;
      final existingUrls = _articles.map((a) => a.url).toSet();
      final fresh = more.where((a) => !existingUrls.contains(a.url)).toList();
      setState(() {
        _articles = [..._articles, ...fresh];
        _currentPage = nextPage;
        _loadingMore = false;
        _hasMore = more.length >= 15;
      });
    } catch (_) {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  void _switchCategory(String category) {
    if (category == _selectedCategory) return;
    setState(() => _selectedCategory = category);
    _loadInitial();
  }

  @override
  Widget build(BuildContext context) {
    final bookmarks = ref.watch(bookmarksProvider).valueOrNull ?? [];
    final bookmarkedUrls = bookmarks.map((b) => b.articleUrl).toSet();

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        toolbarHeight: 60,
        leading: IconButton(
          tooltip: 'Back',
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () {
            if (widget.onBack != null) {
              widget.onBack!();
            } else {
              Navigator.of(context).maybePop();
            }
          },
        ),
        title: Text(_selectedCategory),
        actions: [
          IconButton(
            tooltip: 'Refresh category',
            onPressed: _loadInitial,
            icon: const Icon(Icons.refresh_rounded),
          ),
          IconButton(
            tooltip: 'Search news',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SearchResultsScreen()),
              );
            },
            icon: const Icon(Icons.search_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 54,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              scrollDirection: Axis.horizontal,
              itemCount: _categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final category = _categories[index];
                final active = category == _selectedCategory;
                return ChoiceChip(
                  label: Text(category),
                  selected: active,
                  selectedColor: AppColors.royalBlue,
                  labelStyle: TextStyle(
                    color: active ? AppColors.white : null,
                    fontWeight: FontWeight.w600,
                  ),
                  onSelected: (_) => _switchCategory(category),
                );
              },
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              color: AppColors.royalBlue,
              onRefresh: _loadInitial,
              child: _buildFeedBody(bookmarkedUrls),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeedBody(Set<String> bookmarkedUrls) {
    if (_initialLoading) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: List.generate(4, (_) => const ShimmerNewsCard()),
      );
    }
    if (_error != null && _articles.isEmpty) {
      return ErrorStateView(
        title: 'Failed to load $_selectedCategory',
        message: _error!,
        onRetry: _loadInitial,
      );
    }
    if (_articles.isEmpty) {
      return ErrorStateView(
        title: 'No $_selectedCategory stories found',
        message: 'Pull down to refresh or choose another category.',
        onRetry: _loadInitial,
      );
    }

    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.all(16),
      itemCount: _articles.length + (_loadingMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == _articles.length) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        final article = _articles[index];
        return NewsCard(
          article: article,
          isBookmarked: bookmarkedUrls.contains(article.url),
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => ArticleDetailsScreen(article: article),
              ),
            );
          },
          onBookmarkTap: () async {
            final user = ref.read(authServiceProvider).currentUser;
            if (user == null) return;
            await ref
                .read(firestoreServiceProvider)
                .toggleBookmark(userId: user.uid, article: article);
          },
          onShareTap: () => Share.share('${article.title}\n${article.url}'),
        );
      },
    );
  }
}
