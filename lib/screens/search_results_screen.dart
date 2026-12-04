import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import '../core/widgets/error_state_view.dart';
import '../core/widgets/news_card.dart';
import '../core/widgets/shimmer_news_card.dart';
import '../models/article_model.dart';
import '../providers/app_providers.dart';
import 'article_details_screen.dart';

class SearchResultsScreen extends ConsumerStatefulWidget {
  const SearchResultsScreen({super.key});

  @override
  ConsumerState<SearchResultsScreen> createState() =>
      _SearchResultsScreenState();
}

class _SearchResultsScreenState extends ConsumerState<SearchResultsScreen> {
  final _searchCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  Timer? _debounce;
  bool _loading = false;
  bool _loadingMore = false;
  bool _hasMore = true;
  int _page = 1;
  String? _error;
  List<ArticleModel> _results = [];
  String _activeQuery = '';

  @override
  void initState() {
    super.initState();
    _scrollCtrl.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollCtrl.hasClients || _loading || _loadingMore || !_hasMore) {
      return;
    }
    if (_scrollCtrl.position.extentAfter < 320 && _activeQuery.isNotEmpty) {
      _loadMoreSearch();
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scrollCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 450), () {
      _executeSearch(value);
    });
  }

  Future<void> _executeSearch(String query) async {
    final trimmed = query.trim();
    setState(() {
      _activeQuery = trimmed;
      _error = null;
      _page = 1;
      _hasMore = true;
    });
    if (trimmed.isEmpty) {
      setState(() {
        _results = [];
        _loading = false;
      });
      return;
    }

    setState(() => _loading = true);
    try {
      final items =
          await ref.read(newsApiServiceProvider).searchNews(trimmed, page: 1);
      if (!mounted) return;
      setState(() {
        _results = items;
        _hasMore = items.length >= 15;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _loadMoreSearch() async {
    if (_loadingMore || !_hasMore || _activeQuery.isEmpty) return;
    setState(() => _loadingMore = true);
    final nextPage = _page + 1;
    try {
      final more = await ref
          .read(newsApiServiceProvider)
          .searchNews(_activeQuery, page: nextPage);
      if (!mounted) return;
      final seen = _results.map((e) => e.url).toSet();
      final fresh = more.where((a) => !seen.contains(a.url)).toList();
      setState(() {
        _results = [..._results, ...fresh];
        _page = nextPage;
        _hasMore = fresh.isNotEmpty;
        _loadingMore = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadingMore = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bookmarks = ref.watch(bookmarksProvider).valueOrNull ?? [];
    final bookmarkedUrls = bookmarks.map((b) => b.articleUrl).toSet();

    return Scaffold(
      appBar: AppBar(title: const Text('Search Results')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              controller: _searchCtrl,
              autofocus: true,
              textInputAction: TextInputAction.search,
              onChanged: _onQueryChanged,
              onSubmitted: _executeSearch,
              decoration: InputDecoration(
                hintText: 'Search gold, dollar, tech, sports...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searchCtrl.text.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          _searchCtrl.clear();
                          _executeSearch('');
                        },
                        icon: const Icon(Icons.close_rounded),
                      )
                    : null,
              ),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: ['Gold', 'US Dollar', 'Sports', 'Health', 'Science']
                  .map(
                    (topic) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ActionChip(
                        label: Text(topic),
                        onPressed: () {
                          _searchCtrl.text = topic;
                          _executeSearch(topic);
                        },
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: _buildBody(bookmarkedUrls),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(Set<String> bookmarkedUrls) {
    if (_loading) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: List.generate(4, (_) => const ShimmerNewsCard()),
      );
    }
    if (_error != null) {
      return ErrorStateView(
        title: 'Search could not complete',
        message: _error!,
        onRetry: () => _executeSearch(_activeQuery),
      );
    }
    if (_activeQuery.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'Enter a keyword or select a topic above to search live NewsAPI stories.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      );
    }
    if (_results.isEmpty) {
      return ErrorStateView(
        title: 'No matching articles',
        message: 'No news articles matched "$_activeQuery". Try another keyword.',
      );
    }

    return ListView.builder(
      controller: _scrollCtrl,
      padding: const EdgeInsets.all(16),
      itemCount: _results.length + (_loadingMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index >= _results.length) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        final article = _results[index];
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
