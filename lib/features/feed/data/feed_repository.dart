import 'package:appwrite/appwrite.dart' show Query, TablesDB;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/appwrite/appwrite_providers.dart';
import '../../../core/config/app_config.dart';
import '../../channels/domain/channel.dart';
import '../../past/domain/past_day.dart';
import '../../topics/domain/topic.dart';
import '../domain/post.dart';

/// The Home feed views, matching the web app's tabs.
enum FeedTab {
  top('Top'),
  latest('New'),
  show('Show'),
  past('Past'),
  following('Following'),
  mines('Mines');

  const FeedTab(this.label);

  /// Title shown in the tab bar.
  final String label;

  /// Whether this tab requires an authenticated user.
  bool get requiresAuth => this == FeedTab.mines || this == FeedTab.following;

  /// Name used in analytics events.
  String get analyticsName => switch (this) {
    FeedTab.top => 'top',
    FeedTab.latest => 'new',
    FeedTab.show => 'show',
    FeedTab.past => 'past',
    FeedTab.following => 'following',
    FeedTab.mines => 'mines',
  };
}

/// Quality gates the web applies to every public feed (`posts.server.ts`).
const _maxSpamScore = 70;
const _minRelevancyScore = 30;
const _frontPageWindow = Duration(hours: 24);

List<String> get onTopicQueries => [
  Query.lessThan('spamScore', _maxSpamScore),
  Query.greaterThan('relevancyScore', _minRelevancyScore),
  Query.equal('enhanced', true),
];

String _since(Duration window, DateTime? now) =>
    (now ?? DateTime.now()).toUtc().subtract(window).toIso8601String();

/// One list of stories: its filters and order (paging is added per page),
/// mirroring a web `queryPosts` call. Pure so it can be tested.
class PostFeed {
  const PostFeed({
    required this.name,
    required this.queries,
    this.ranked = false,
    this.onTopic = true,
  });

  /// For analytics and keys: `top`, `channel_hot`, `day`, …
  final String name;
  final List<String> queries;

  /// Whether position means something, so rows show a rank.
  final bool ranked;

  /// Whether the quality gates apply (not for someone's own stories).
  final bool onTopic;

  List<String> page({required int limit, required int offset}) => [
    ...queries,
    if (onTopic) ...onTopicQueries,
    Query.limit(limit),
    Query.offset(offset),
    Query.select(Post.listFields),
  ];

  /// Top / New / Show: the last 24 hours. Mines: the user's own stories.
  factory PostFeed.home(FeedTab tab, {String? userId, DateTime? now}) {
    assert(tab != FeedTab.past, 'Past lists days, not stories');
    assert(tab != FeedTab.following, 'Following comes from the app API');
    if (tab == FeedTab.mines) {
      return PostFeed(
        name: 'mines',
        onTopic: false,
        queries: [
          Query.equal('userId', userId ?? ''),
          Query.orderDesc(r'$createdAt'),
        ],
      );
    }
    return PostFeed(
      name: tab.analyticsName,
      ranked: tab != FeedTab.latest,
      queries: [
        Query.greaterThan(r'$createdAt', _since(_frontPageWindow, now)),
        if (tab == FeedTab.show) Query.equal('type', 'show'),
        if (tab == FeedTab.latest)
          Query.orderDesc(r'$createdAt')
        else ...[
          Query.orderDesc('score'),
          Query.orderDesc(r'$createdAt'),
        ],
      ],
    );
  }

  /// Someone's stories, newest first, as on their profile.
  factory PostFeed.person(String userId) => PostFeed(
    name: 'profile',
    onTopic: false,
    queries: [Query.equal('userId', userId), Query.orderDesc(r'$createdAt')],
  );

  /// Stories tagged with the channel, or whose topics match its keywords.
  /// Hot is the week by score, New the month by time.
  factory PostFeed.channel(
    Channel channel, {
    required bool hot,
    DateTime? now,
  }) {
    return PostFeed(
      name: hot ? 'channel_hot' : 'channel_new',
      ranked: hot,
      queries: [
        Query.greaterThan(
          r'$createdAt',
          _since(Duration(days: hot ? 7 : 30), now),
        ),
        channelFilter(channel),
        ...hot
            ? [Query.orderDesc('score'), Query.orderDesc(r'$createdAt')]
            : [Query.orderDesc(r'$createdAt')],
      ],
    );
  }

  /// Top is the month by score; New is all time.
  factory PostFeed.topic(Topic topic, {required bool top, DateTime? now}) {
    return PostFeed(
      name: top ? 'topic_top' : 'topic_new',
      ranked: top,
      queries: [
        if (top)
          Query.greaterThan(
            r'$createdAt',
            _since(const Duration(days: 30), now),
          ),
        topicFilter(topic),
        ...top
            ? [Query.orderDesc('score'), Query.orderDesc(r'$createdAt')]
            : [Query.orderDesc(r'$createdAt')],
      ],
    );
  }

  factory PostFeed.domain(String domain, {required bool top}) {
    return PostFeed(
      name: top ? 'domain_top' : 'domain_new',
      ranked: top,
      queries: [
        domainFilter(domain),
        ...top
            ? [
                Query.orderDesc('count'),
                Query.orderDesc('score'),
                Query.orderDesc(r'$createdAt'),
              ]
            : [Query.orderDesc(r'$createdAt')],
      ],
    );
  }

  /// The best stories posted on a UTC day.
  factory PostFeed.day(String day) {
    final range = dayRange(day);
    return PostFeed(
      name: 'day',
      ranked: true,
      queries: [
        Query.greaterThanEqual(r'$createdAt', range.start),
        Query.lessThan(r'$createdAt', range.end),
        Query.orderDesc('count'),
        Query.orderDesc('score'),
        Query.orderDesc(r'$createdAt'),
      ],
    );
  }
}

String channelFilter(Channel channel) {
  final byTag = Query.equal('channel', [channel.id]);
  final keywords = channel.keywords.toSet().toList();
  return keywords.isEmpty
      ? byTag
      : Query.or([byTag, Query.containsAny('topics', keywords)]);
}

String topicFilter(Topic topic) => Query.containsAny(
  'topics',
  {
    ...topicLabelVariants(topic.label),
    ...topicLabelVariants(labelFromKey(topic.key)),
  }.toList(),
);

/// Links on the domain, with or without `www.`, over http or https.
String domainFilter(String domain) => Query.or([
  for (final scheme in ['https://', 'http://'])
    for (final host in [domain, 'www.$domain'])
      Query.startsWith('link', '$scheme$host/'),
]);

/// The queries for one Home feed page. Kept for tests and callers that
/// think in tabs.
List<String> feedQueries(
  FeedTab tab, {
  required int limit,
  required int offset,
  String? userId,
  DateTime? now,
}) => PostFeed.home(
  tab,
  userId: userId,
  now: now,
).page(limit: limit, offset: offset);

/// Reads stories straight from the Appwrite posts table (public-read).
class FeedRepository {
  FeedRepository(this._tables);

  final TablesDB _tables;

  Future<List<Post>> list(
    PostFeed feed, {
    required int limit,
    required int offset,
  }) => _rows(feed.page(limit: limit, offset: offset));

  Future<List<Post>> fetch(
    FeedTab tab, {
    required int limit,
    required int offset,
    String? userId,
  }) async {
    if (tab == FeedTab.mines && userId == null) return const [];
    return list(
      PostFeed.home(tab, userId: userId),
      limit: limit,
      offset: offset,
    );
  }

  /// Title search, newest first (the web's command center).
  Future<List<Post>> search(String term) {
    final query = term.trim();
    if (query.isEmpty) return Future.value(const []);
    return _rows([
      Query.search('title', query),
      Query.equal('enhanced', true),
      Query.lessThan('spamScore', _maxSpamScore),
      Query.orderDesc(r'$createdAt'),
      Query.limit(20),
      Query.select(Post.listFields),
    ]);
  }

  /// How many on-topic stories match [filters], e.g. a channel's week.
  Future<int> count(List<String> filters) async {
    final result = await _tables.listRows(
      databaseId: AppConfig.databaseId,
      tableId: AppConfig.postsTableId,
      queries: [
        ...filters,
        ...onTopicQueries,
        Query.limit(1),
        Query.select([r'$id']),
      ],
    );
    return result.total;
  }

  Future<List<Post>> _rows(List<String> queries) async {
    final result = await _tables.listRows(
      databaseId: AppConfig.databaseId,
      tableId: AppConfig.postsTableId,
      queries: queries,
      total: false,
    );
    return [for (final row in result.rows) Post.fromRow(row.data)];
  }

  /// One story with its summary columns, for the thread screen.
  Future<Post> get(String postId) async {
    final row = await _tables.getRow(
      databaseId: AppConfig.databaseId,
      tableId: AppConfig.postsTableId,
      rowId: postId,
    );
    return Post.fromRow(row.data);
  }
}

final feedRepositoryProvider = Provider<FeedRepository>((ref) {
  return FeedRepository(ref.watch(tablesDbProvider));
});
