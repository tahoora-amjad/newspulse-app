import 'package:firebase_database/firebase_database.dart';
import '../models/market_pulse_model.dart';

class RealtimeDbService {
  final FirebaseDatabase _rtdb = FirebaseDatabase.instance;

  Stream<MarketPulseModel> watchLiveMarketPulse() {
    return _rtdb.ref('live_pulse/gold_usd').onValue.map((event) {
      final value = event.snapshot.value;
      if (value is Map) {
        return MarketPulseModel.fromRealtimeMap(value);
      }
      return MarketPulseModel.fromRealtimeMap(null);
    });
  }

  Future<void> syncUserBookmarkCount({
    required String userId,
    required int bookmarkCount,
  }) async {
    await _rtdb.ref('user_sync/$userId').update({
      'bookmarkCount': bookmarkCount,
      'lastSyncedAt': ServerValue.timestamp,
    });
  }

  Stream<int> watchUserBookmarkCount(String userId) {
    return _rtdb.ref('user_sync/$userId/bookmarkCount').onValue.map((event) {
      final raw = event.snapshot.value;
      if (raw is int) return raw;
      return int.tryParse(raw?.toString() ?? '0') ?? 0;
    });
  }
}
