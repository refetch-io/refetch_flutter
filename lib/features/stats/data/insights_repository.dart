import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../domain/insights.dart';
import '../domain/today_stats.dart';

/// Public stats and Appwrite Analytics numbers only the server can read
/// (`/api/app/insights/*`, `/api/app/stats`).
class InsightsRepository {
  InsightsRepository(this._api);

  final ApiClient _api;

  /// Null when the server has no stats for today.
  Future<TodayStats?> today() async {
    final data = await _api.get('/api/app/insights/today');
    return data is Map<String, dynamic> ? TodayStats.fromJson(data) : null;
  }

  /// People on Refetch in the last 5 minutes; null without analytics.
  Future<int?> online() async {
    final data = await _api.get('/api/app/insights/live');
    final online = data is Map ? data['online'] : null;
    return online is num ? online.toInt() : null;
  }

  Future<VisitorSeries?> visitors(VisitorRange range) async {
    final data = await _api.get(
      '/api/app/insights/visitors',
      query: {'range': range.value},
    );
    return data is Map<String, dynamic> ? VisitorSeries.fromJson(data) : null;
  }

  Future<CommunityStats?> community() async {
    final data = await _api.get('/api/app/stats');
    final community = data is Map ? data['community'] : null;
    return community is Map<String, dynamic>
        ? CommunityStats.fromJson(community)
        : null;
  }
}

final insightsRepositoryProvider = Provider<InsightsRepository>((ref) {
  return InsightsRepository(ref.watch(apiClientProvider));
});

/// Refetchers online, refreshed every minute while shown.
final onlineProvider = FutureProvider.autoDispose<int?>((ref) {
  final timer = Timer(const Duration(minutes: 1), ref.invalidateSelf);
  ref.onDispose(timer.cancel);
  return ref.watch(insightsRepositoryProvider).online();
});

final visitorsProvider = FutureProvider.family<VisitorSeries?, VisitorRange>((
  ref,
  range,
) {
  return ref.watch(insightsRepositoryProvider).visitors(range);
});

final communityStatsProvider = FutureProvider<CommunityStats?>((ref) {
  return ref.watch(insightsRepositoryProvider).community();
});
