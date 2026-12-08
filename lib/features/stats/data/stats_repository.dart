import 'package:appwrite/appwrite.dart' show Query, TablesDB;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/appwrite/appwrite_providers.dart';
import '../../../core/config/app_config.dart';
import '../../feed/data/feed_repository.dart';
import '../domain/today_stats.dart';
import 'insights_repository.dart';

const _pageSize = 500;
const _maxPages = 10;

/// Builds the Today card from the public posts and comments tables.
class StatsRepository {
  StatsRepository(this._tables);

  final TablesDB _tables;

  Future<TodayStats> today({DateTime? clock}) async {
    final now = (clock ?? DateTime.now()).toUtc();
    final midnight = utcMidnight(now);
    const day = Duration(days: 1);

    final results = await Future.wait([
      _todaysPosts(midnight),
      _count(AppConfig.postsTableId, [
        Query.greaterThanEqual(
          r'$createdAt',
          midnight.subtract(day).toIso8601String(),
        ),
        Query.lessThan(r'$createdAt', now.subtract(day).toIso8601String()),
        ...onTopicQueries,
      ]),
      _count(AppConfig.commentsTableId, [
        Query.greaterThanEqual(r'$createdAt', midnight.toIso8601String()),
      ]),
    ]);
    final posts = results[0] as List<Map<String, dynamic>>;

    return TodayStats(
      stories: posts.length,
      yesterday: results[1] as int,
      hours: bucketHours([
        for (final post in posts)
          if (DateTime.tryParse('${post[r'$createdAt']}') case final time?)
            time,
      ], midnight),
      hour: now.hour,
      comments: results[2] as int,
      channels: {
        for (final post in posts)
          if (post['channel'] case final String channel when channel.isNotEmpty)
            channel,
      }.length,
    );
  }

  Future<List<Map<String, dynamic>>> _todaysPosts(DateTime midnight) async {
    final rows = <Map<String, dynamic>>[];
    for (var page = 0; page < _maxPages; page++) {
      final result = await _tables.listRows(
        databaseId: AppConfig.databaseId,
        tableId: AppConfig.postsTableId,
        queries: [
          Query.greaterThanEqual(r'$createdAt', midnight.toIso8601String()),
          ...onTopicQueries,
          Query.limit(_pageSize),
          Query.select([r'$id', r'$createdAt', 'channel']),
          if (rows.isNotEmpty) Query.cursorAfter('${rows.last[r'$id']}'),
        ],
        total: false,
      );
      rows.addAll(result.rows.map((row) => row.data));
      if (result.rows.length < _pageSize) break;
    }
    return rows;
  }

  Future<int> _count(String tableId, List<String> queries) async {
    final result = await _tables.listRows(
      databaseId: AppConfig.databaseId,
      tableId: tableId,
      queries: [
        ...queries,
        Query.limit(1),
        Query.select([r'$id']),
      ],
    );
    return result.total;
  }
}

final statsRepositoryProvider = Provider<StatsRepository>((ref) {
  return StatsRepository(ref.watch(tablesDbProvider));
});

/// From the app API, which also counts votes; read straight from the tables
/// when it fails.
final todayStatsProvider = FutureProvider<TodayStats>((ref) async {
  try {
    final stats = await ref.watch(insightsRepositoryProvider).today();
    if (stats != null) return stats;
  } catch (_) {}
  return ref.watch(statsRepositoryProvider).today();
});
