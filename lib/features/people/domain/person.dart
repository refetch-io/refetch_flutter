/// A verified badge: grey for Scout, purple for verified refetchers.
class Verification {
  const Verification({required this.kind, this.org});

  static Verification? fromJson(Object? json) {
    if (json is! Map) return null;
    final kind = json['kind'];
    if (kind != 'bot' && kind != 'refetcher') return null;
    final org = json['org'];
    return Verification(
      kind: kind as String,
      org: org is String && org.isNotEmpty ? org : null,
    );
  }

  /// `'bot'` or `'refetcher'`.
  final String kind;

  /// Channel id of the organization they're with.
  final String? org;

  bool get isBot => kind == 'bot';

  String get label => isBot ? 'Refetch’s scout' : 'Verified refetcher';
}

/// User id → badge (`GET /api/app/verified`).
Map<String, Verification> parseVerified(Object? json) => {
  if (json is Map)
    for (final entry in json.entries)
      '${entry.key}': ?Verification.fromJson(entry.value),
};

/// Someone in a list: search results, followers, following.
class PersonCard {
  const PersonCard({required this.id, required this.name, this.bio = ''});

  factory PersonCard.fromJson(Map<String, dynamic> json) => PersonCard(
    id: '${json['id']}',
    name: _name(json['name']),
    bio: json['bio'] is String ? (json['bio'] as String).trim() : '',
  );

  final String id;
  final String name;
  final String bio;
}

/// A page of followers or following (`PeoplePage`).
class PeoplePage {
  const PeoplePage({required this.people, required this.hasMore});

  factory PeoplePage.fromJson(Object? json) {
    if (json is! Map) return const PeoplePage(people: [], hasMore: false);
    return PeoplePage(
      people: [
        for (final person in json['people'] as List? ?? const [])
          if (person is Map<String, dynamic>) PersonCard.fromJson(person),
      ],
      hasMore: json['hasMore'] == true,
    );
  }

  final List<PersonCard> people;
  final bool hasMore;
}

/// `GET /api/app/profiles/:id`.
class Profile {
  const Profile({
    required this.id,
    required this.name,
    required this.bio,
    required this.isBot,
    required this.karma,
    required this.stories,
    required this.comments,
    required this.followers,
    required this.following,
    this.website,
    this.joinedAt,
    this.verified,
    this.viewer,
  });

  factory Profile.fromJson(Map<String, dynamic> json) {
    final stats = json['stats'] is Map ? json['stats'] as Map : const {};
    final viewer = json['viewer'];
    int count(String key) =>
        stats[key] is num ? (stats[key] as num).toInt() : 0;
    final website = json['website'];
    return Profile(
      id: '${json['id']}',
      name: _name(json['name']),
      bio: json['bio'] is String ? (json['bio'] as String).trim() : '',
      website: website is String && website.isNotEmpty ? website : null,
      joinedAt: DateTime.tryParse('${json['joinedAt'] ?? ''}'),
      isBot: json['isBot'] == true,
      verified: Verification.fromJson(json['verified']),
      karma: count('karma'),
      stories: count('stories'),
      comments: count('comments'),
      followers: count('followers'),
      following: count('following'),
      viewer: viewer is Map
          ? (
              isSelf: viewer['isSelf'] == true,
              following: viewer['following'] == true,
            )
          : null,
    );
  }

  final String id;
  final String name;
  final String bio;
  final String? website;
  final DateTime? joinedAt;
  final bool isBot;
  final Verification? verified;
  final int karma;
  final int stories;
  final int comments;
  final int followers;
  final int following;

  /// How the signed-in viewer relates to them; null when signed out.
  final ({bool isSelf, bool following})? viewer;

  /// Whether a Follow button belongs on the profile.
  bool get followable => !isBot && viewer?.isSelf != true;
}

String _name(Object? name) =>
    name is String && name.trim().isNotEmpty ? name.trim() : 'Anonymous';
