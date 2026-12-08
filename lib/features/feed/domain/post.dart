import '../../../core/config/app_config.dart';
import '../../../core/format/time_ago.dart' as format;

/// A story (a submitted link or "show" post), read from the Appwrite posts
/// table. Mirrors `toPost`/`toPostDetail` in the web repo's `db.server.ts`.
class Post {
  const Post({
    required this.id,
    required this.title,
    required this.domain,
    required this.count,
    required this.author,
    required this.countComments,
    this.createdAt,
    this.description,
    this.tldr,
    this.userId,
    this.link,
    this.type,
    this.readingTime,
    this.currentVote,
    this.channel,
    this.topics = const [],
  });

  final String id;
  final String title;

  /// Host of [link] without `www.`, or empty for a post without a link.
  final String domain;
  final int count;
  final String author;
  final int countComments;
  final DateTime? createdAt;
  final String? description;
  final String? tldr;
  final String? userId;
  final String? link;

  /// `'link'` or `'show'`.
  final String? type;
  final int? readingTime;

  /// `'up'`, `'down'`, or `null`; filled in from `/api/app/votes`.
  final String? currentVote;

  /// The channel id the story was tagged with, if any.
  final String? channel;

  /// AI topics, most relevant first.
  final List<String> topics;

  bool get isShow => type == 'show';

  /// "3h ago", or null when the row carried no creation time.
  String? get timeAgo => createdAt == null ? null : format.timeAgo(createdAt!);

  /// The thread on refetch.io, for sharing.
  String get threadUrl => '${AppConfig.apiBaseUrl}/threads/$id';

  /// Columns the feed selects (the web's `POST_LIST_FIELDS`).
  static const listFields = [
    r'$id',
    r'$createdAt',
    'title',
    'description',
    'userId',
    'userName',
    'count',
    'countComments',
    'link',
    'type',
    'readingTime',
    'channel',
    'topics',
  ];

  /// Builds a post from a TablesDB row's data (which includes `$id` and
  /// `$createdAt`).
  factory Post.fromRow(Map<String, dynamic> row, {String? currentVote}) {
    final rawLink = row['link'];
    final link =
        rawLink is String &&
            RegExp(r'^https?://', caseSensitive: false).hasMatch(rawLink)
        ? rawLink
        : null;
    final userName = row['userName'];
    final tldr = row['tldr'];
    final readingTime = row['readingTime'];
    final description = row['description'];
    final channel = row['channel'];
    final topics = row['topics'];
    return Post(
      id: '${row[r'$id']}',
      title: '${row['title'] ?? ''}',
      domain: hostOf(link),
      count: _asInt(row['count']),
      author: userName is String && userName.isNotEmpty
          ? userName
          : 'Anonymous',
      countComments: _asInt(row['countComments']),
      createdAt: DateTime.tryParse('${row[r'$createdAt'] ?? ''}'),
      description: description is String && description.trim().isNotEmpty
          ? description.trim()
          : null,
      tldr: tldr is String && tldr.trim().isNotEmpty ? tldr.trim() : null,
      userId: row['userId'] is String ? row['userId'] as String : null,
      link: link,
      type: row['type'] == 'show' ? 'show' : 'link',
      readingTime: readingTime is num && readingTime > 0
          ? readingTime.toInt()
          : null,
      currentVote: currentVote,
      channel: channel is String && channel.isNotEmpty ? channel : null,
      topics: topics is List ? topics.whereType<String>().toList() : const [],
    );
  }

  /// Builds a post from the app API's `Post` (the web's `types.ts`), as
  /// Saved and Following return.
  factory Post.fromJson(Map<String, dynamic> json) {
    final vote = json['vote'];
    return Post.fromRow({
      ...json,
      r'$id': json['id'],
      r'$createdAt': json['createdAt'],
    }, currentVote: vote == 'up' || vote == 'down' ? vote as String : null);
  }

  Post withVote(String? vote) => Post(
    id: id,
    title: title,
    domain: domain,
    count: count,
    author: author,
    countComments: countComments,
    createdAt: createdAt,
    description: description,
    tldr: tldr,
    userId: userId,
    link: link,
    type: type,
    readingTime: readingTime,
    currentVote: vote,
    channel: channel,
    topics: topics,
  );

  /// `https://www.example.com/a` → `example.com`.
  static String hostOf(String? url) {
    if (url == null) return '';
    final host = Uri.tryParse(url)?.host ?? '';
    return host.startsWith('www.') ? host.substring(4) : host;
  }

  static int _asInt(dynamic value) =>
      value is num ? value.toInt() : int.tryParse('$value') ?? 0;

  @override
  String toString() => 'Post($id, $title)';
}

/// A page of stories from the app API (`FeedPage`).
class PostPage {
  const PostPage({required this.posts, required this.hasMore});

  factory PostPage.fromJson(Object? json) {
    if (json is! Map) return const PostPage(posts: [], hasMore: false);
    return PostPage(
      posts: [
        for (final post in json['posts'] as List? ?? const [])
          if (post is Map<String, dynamic>) Post.fromJson(post),
      ],
      hasMore: json['hasMore'] == true,
    );
  }

  final List<Post> posts;
  final bool hasMore;
}
