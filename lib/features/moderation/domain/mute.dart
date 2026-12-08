import '../../feed/domain/post.dart';
import '../../topics/domain/topic.dart';

/// A site, channel, topic or word hidden from the feeds (the web's `Mute`,
/// kept on refetch.io).
class Mute {
  const Mute({required this.kind, required this.value});

  static Mute? fromJson(Object? json) {
    if (json is! Map) return null;
    final kind = json['kind'], value = json['value'];
    if (kind is! String || value is! String || value.isEmpty) return null;
    return Mute(kind: kind, value: value);
  }

  /// `channel`, `topic`, `domain` or `keyword`.
  final String kind;

  /// Channel id, topic key, domain or lowercase keyword.
  final String value;

  bool same(String kind, String value) =>
      this.kind == kind && this.value == value;
}

/// Someone whose stories and comments this device hides. The app API has no
/// author mutes, so these stay on the device.
class MutedAuthor {
  const MutedAuthor({required this.id, required this.name});

  factory MutedAuthor.fromJson(Map<String, dynamic> json) =>
      MutedAuthor(id: '${json['id']}', name: '${json['name'] ?? ''}');

  final String id;
  final String name;

  Map<String, String> toJson() => {'id': id, 'name': name};
}

/// Everything muted.
class MuteSet {
  const MuteSet({this.mutes = const [], this.authors = const []});

  final List<Mute> mutes;
  final List<MutedAuthor> authors;

  bool get isEmpty => mutes.isEmpty && authors.isEmpty;

  bool isMuted(String kind, String value) =>
      mutes.any((m) => m.same(kind, value));

  bool hidesAuthor(String? userId) =>
      userId != null && authors.any((author) => author.id == userId);

  /// Whether [post] is hidden: by its author, and with [stories] by the
  /// site, channel, topic and word mutes too (the web's `mutedBy`).
  bool hides(Post post, {bool stories = false}) {
    if (hidesAuthor(post.userId)) return true;
    if (!stories) return false;
    for (final mute in mutes) {
      final hit = switch (mute.kind) {
        'channel' => post.channel == mute.value,
        'domain' =>
          post.domain == mute.value || post.domain.endsWith('.${mute.value}'),
        'topic' => post.topics.any((topic) => topicKey(topic) == mute.value),
        'keyword' => keywordMatches(post.title, mute.value),
        _ => false,
      };
      if (hit) return true;
    }
    return false;
  }

  MuteSet copyWith({List<Mute>? mutes, List<MutedAuthor>? authors}) =>
      MuteSet(mutes: mutes ?? this.mutes, authors: authors ?? this.authors);
}

/// Whole words: `rust` matches "Rust 2.0 ships" but not "Trusted types".
/// Edges only count where the keyword starts or ends with a letter or digit,
/// so `c++` still matches "C++26".
bool keywordMatches(String title, String keyword) {
  if (keyword.isEmpty) return false;
  final wordy = RegExp(r'[\p{L}\p{N}]', unicode: true);
  final before = wordy.hasMatch(keyword[0]) ? r'(?<![\p{L}\p{N}])' : '';
  final after = wordy.hasMatch(keyword[keyword.length - 1])
      ? r'(?![\p{L}\p{N}])'
      : '';
  return RegExp(
    '$before${RegExp.escape(keyword)}$after',
    caseSensitive: false,
    unicode: true,
  ).hasMatch(title);
}

/// The reasons a story or comment can be reported (the web's
/// `REPORT_REASONS`).
const reportReasons = [
  (value: 'spam', label: 'Spam or self-promotion'),
  (value: 'offtopic', label: 'Off-topic for Refetch'),
  (value: 'abuse', label: 'Harassment or hate'),
  (value: 'misleading', label: 'Misleading or clickbait'),
  (value: 'other', label: 'Something else'),
];
