import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/article_model.dart';
import '../models/bookmark_model.dart';
import '../models/market_pulse_model.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../services/news_api_service.dart';
import '../services/realtime_db_service.dart';
import '../services/storage_service.dart';

final firestoreServiceProvider = Provider<FirestoreService>((ref) {
  return FirestoreService();
});

final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService(ref.watch(firestoreServiceProvider));
});

final realtimeDbServiceProvider = Provider<RealtimeDbService>((ref) {
  return RealtimeDbService();
});

final storageServiceProvider = Provider<StorageService>((ref) {
  return StorageService(ref.watch(firestoreServiceProvider));
});

final newsApiServiceProvider = Provider<NewsApiService>((ref) {
  return NewsApiService();
});

final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(authServiceProvider).authStateChanges;
});

final userProfileProvider = StreamProvider<UserModel?>((ref) {
  final user = ref.watch(authStateProvider).valueOrNull;
  if (user == null) return Stream.value(null);
  return ref.watch(firestoreServiceProvider).watchUserProfile(user.uid);
});

final bookmarksProvider = StreamProvider<List<BookmarkModel>>((ref) {
  final user = ref.watch(authStateProvider).valueOrNull;
  if (user == null) return Stream.value([]);
  return ref.watch(firestoreServiceProvider).watchUserBookmarks(user.uid);
});

final liveMarketPulseProvider = StreamProvider<MarketPulseModel>((ref) {
  return ref.watch(realtimeDbServiceProvider).watchLiveMarketPulse();
});

final homeSectionsProvider =
    FutureProvider<Map<String, List<ArticleModel>>>((ref) async {
  return ref.watch(newsApiServiceProvider).fetchHomeSections();
});

final categoryArticlesProvider =
    FutureProvider.family<List<ArticleModel>, String>((ref, categoryKey) async {
  final api = ref.watch(newsApiServiceProvider);
  switch (categoryKey) {
    case 'Gold Currency':
      return api.fetchGoldCurrencyNews();
    case 'Trending':
      return api.fetchTrendingNews();
    case 'Sports':
      return api.fetchCategoryNews('sports', tag: 'Sports');
    case 'Health':
      return api.fetchCategoryNews('health', tag: 'Health');
    case 'Science':
      return api.fetchCategoryNews('science', tag: 'Science');
    case 'Business':
      return api.fetchCategoryNews('business', tag: 'Business');
    case 'Entertainment':
      return api.fetchCategoryNews('entertainment', tag: 'Entertainment');
    case 'Top Headlines':
      return api.fetchTopHeadlines();
    default:
      return api.fetchLatestNews();
  }
});

class ThemeModeNotifier extends Notifier<ThemeMode> {
  static const _prefKey = 'newspulse_theme_mode';

  @override
  ThemeMode build() {
    _loadSaved();
    return ThemeMode.light;
  }

  Future<void> _loadSaved() async {
    final prefs = await SharedPreferences.getInstance();
    final isDark = prefs.getBool(_prefKey) ?? false;
    state = isDark ? ThemeMode.dark : ThemeMode.light;
  }

  Future<void> toggleTheme() async {
    final next = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    state = next;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prefKey, next == ThemeMode.dark);
  }
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(() {
  return ThemeModeNotifier();
});
