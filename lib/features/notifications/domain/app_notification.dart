import '../../../core/format/time_ago.dart' as format;

/// One item in the inbox (the web's `AppNotification`).
class AppNotification {
  const AppNotification({
    required this.id,
    required this.type,
    required this.preview,
    required this.read,
    this.actorId,
    this.actorName,
    this.postId,
    this.postTitle,
    this.commentId,
    this.createdAt,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    final actor = json['actor'];
    String? text(String key) =>
        json[key] is String && (json[key] as String).isNotEmpty
        ? json[key] as String
        : null;
    return AppNotification(
      id: '${json['id']}',
      type: '${json['type'] ?? ''}',
      actorId: actor is Map ? '${actor['id']}' : null,
      actorName: actor is Map ? '${actor['name'] ?? ''}' : null,
      postId: text('postId'),
      postTitle: text('postTitle'),
      commentId: text('commentId'),
      preview: '${json['preview'] ?? ''}'
          .replaceAll(RegExp(r'\s+'), ' ')
          .trim(),
      read: json['read'] == true,
      createdAt: DateTime.tryParse('${json['createdAt'] ?? ''}'),
    );
  }

  final String id;

  /// `comment`, `reply`, `mention`, `follow` or `milestone`.
  final String type;
  final String? actorId;
  final String? actorName;
  final String? postId;
  final String? postTitle;
  final String? commentId;

  /// Comment excerpt, or the points reached for a milestone.
  final String preview;
  final bool read;
  final DateTime? createdAt;

  String get timeAgo => createdAt == null ? '' : format.timeAgo(createdAt!);

  /// "Priya replied to your comment", as the web's `notificationAction`.
  String get headline {
    final actor = actorName?.isNotEmpty == true ? actorName! : 'Someone';
    return switch (type) {
      'comment' => '$actor commented on your story',
      'reply' => '$actor replied to your comment',
      'mention' => '$actor mentioned you',
      'follow' => '$actor started following you',
      'milestone' => 'Your story reached $preview points',
      _ => '$actor sent you a notification',
    };
  }

  /// What it's about, under the headline: the comment or the story.
  String? get detail => switch (type) {
    'follow' => null,
    'milestone' => postTitle,
    _ => preview.isNotEmpty ? preview : postTitle,
  };

  /// Where tapping leads: the follower's profile, or the thread.
  String? get path {
    if (type == 'follow' && actorId != null) return '/users/$actorId';
    if (postId != null) return '/thread/$postId';
    return null;
  }
}

/// `GET /api/app/notifications`.
class NotificationPage {
  const NotificationPage({required this.notifications, this.nextCursor});

  factory NotificationPage.fromJson(Object? json) {
    if (json is! Map) return const NotificationPage(notifications: []);
    final cursor = json['nextCursor'];
    return NotificationPage(
      notifications: [
        for (final item in json['notifications'] as List? ?? const [])
          if (item is Map<String, dynamic>) AppNotification.fromJson(item),
      ],
      nextCursor: cursor is String && cursor.isNotEmpty ? cursor : null,
    );
  }

  final List<AppNotification> notifications;

  /// Pass as `before` for older ones; null at the end.
  final String? nextCursor;
}
