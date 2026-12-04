class MarketPulseModel {
  final String goldUsdPrice;
  final String goldChange;
  final String dollarIndex;
  final String dollarChange;
  final String breakingHeadline;
  final int updatedEpochMs;

  const MarketPulseModel({
    required this.goldUsdPrice,
    required this.goldChange,
    required this.dollarIndex,
    required this.dollarChange,
    required this.breakingHeadline,
    required this.updatedEpochMs,
  });

  factory MarketPulseModel.fromRealtimeMap(Map<dynamic, dynamic>? raw) {
    if (raw == null) {
      return const MarketPulseModel(
        goldUsdPrice: '--',
        goldChange: '--',
        dollarIndex: '--',
        dollarChange: '--',
        breakingHeadline: 'Syncing live market pulse from Firebase Realtime Database...',
        updatedEpochMs: 0,
      );
    }
    return MarketPulseModel(
      goldUsdPrice: (raw['goldUsdPrice'] ?? '--').toString(),
      goldChange: (raw['goldChange'] ?? '--').toString(),
      dollarIndex: (raw['dollarIndex'] ?? '--').toString(),
      dollarChange: (raw['dollarChange'] ?? '--').toString(),
      breakingHeadline: (raw['breakingHeadline'] ??
              'Live Gold & USD market wire connected')
          .toString(),
      updatedEpochMs: int.tryParse((raw['updatedAt'] ?? '0').toString()) ?? 0,
    );
  }
}
