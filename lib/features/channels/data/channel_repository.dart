import 'package:appwrite/appwrite.dart' show Query, TablesDB;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/appwrite/appwrite_providers.dart';
import '../../../core/config/app_config.dart';
import '../../feed/data/feed_repository.dart';
import '../domain/channel.dart';

/// Reads the channel catalog (public-read `channels` table).
class ChannelRepository {
  ChannelRepository(this._tables);

  final TablesDB _tables;

  Future<ChannelCatalog> catalog() async {
    final result = await _tables.listRows(
      databaseId: AppConfig.databaseId,
      tableId: 'channels',
      queries: [
        Query.orderAsc('position'),
        Query.limit(100),
        Query.select(Channel.selectFields),
      ],
      total: false,
    );
    return ChannelCatalog([
      for (final row in result.rows) Channel.fromRow(row.data),
    ]);
  }
}

final channelRepositoryProvider = Provider<ChannelRepository>((ref) {
  return ChannelRepository(ref.watch(tablesDbProvider));
});

/// The catalog, loaded once and kept for the session; rows read tags from it.
final channelCatalogProvider = FutureProvider<ChannelCatalog>((ref) {
  return ref.watch(channelRepositoryProvider).catalog();
});

/// Stories in the channel over the last week.
final channelWeekCountProvider = FutureProvider.family<int, Channel>((
  ref,
  channel,
) {
  final since = DateTime.now()
      .toUtc()
      .subtract(const Duration(days: 7))
      .toIso8601String();
  return ref.watch(feedRepositoryProvider).count([
    channelFilter(channel),
    Query.greaterThan(r'$createdAt', since),
  ]);
});
