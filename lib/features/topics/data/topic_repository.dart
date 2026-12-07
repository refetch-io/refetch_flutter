import 'package:appwrite/appwrite.dart' show Query, TablesDB;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/appwrite/appwrite_providers.dart';
import '../../../core/config/app_config.dart';
import '../../past/domain/past_day.dart';
import '../domain/topic.dart';

/// Reads `topics` and `daily_topics` (both public-read).
class TopicRepository {
  TopicRepository(this._tables);

  final TablesDB _tables;

  /// Today's ranking, or yesterday's before the first run of the day.
  Future<List<Topic>> trending({int limit = 8, DateTime? now}) async {
    final today = toDay(now ?? DateTime.now());
    for (final date in [today, shiftDay(today, -1)]) {
      final result = await _tables.listRows(
        databaseId: AppConfig.databaseId,
        tableId: 'daily_topics',
        queries: [
          Query.equal('date', date),
          Query.orderAsc('rank'),
          Query.limit(limit),
          Query.select(['topicKey', 'topicLabel', 'articleCount']),
        ],
        total: false,
      );
      if (result.rows.isNotEmpty) {
        return [for (final row in result.rows) Topic.fromRow(row.data)];
      }
    }
    return const [];
  }

  /// The topic for a key, or a best guess for one the stats haven't seen.
  Future<Topic> get(String key) async {
    final result = await _tables.listRows(
      databaseId: AppConfig.databaseId,
      tableId: 'topics',
      queries: [
        Query.equal('topicKey', key),
        Query.limit(1),
        Query.select(['topicKey', 'topicLabel', 'articleCount']),
      ],
      total: false,
    );
    if (result.rows.isNotEmpty) return Topic.fromRow(result.rows.first.data);
    return Topic(
      key: key,
      label: topicDisplayLabel(labelFromKey(key)),
      articleCount: 0,
    );
  }
}

final topicRepositoryProvider = Provider<TopicRepository>((ref) {
  return TopicRepository(ref.watch(tablesDbProvider));
});

final trendingTopicsProvider = FutureProvider<List<Topic>>((ref) {
  return ref.watch(topicRepositoryProvider).trending();
});

final topicProvider = FutureProvider.family<Topic, String>((ref, key) {
  return ref.watch(topicRepositoryProvider).get(key);
});
