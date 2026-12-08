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
