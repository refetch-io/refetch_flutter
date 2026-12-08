import 'dart:ui';

import '../../../core/config/app_config.dart';

/// A channel from the catalog table (the web's `toChannel`).
class Channel {
  const Channel({
    required this.id,
    required this.name,
    required this.category,
    required this.glyph,
    required this.color,
    this.iconUrl,
    this.description = '',
    this.keywords = const [],
    this.sources = const [],
    this.communitySources = const [],
    this.memberCount = 0,
    this.verified = false,
  });

  final String id;
  final String name;

  /// "Languages", "Platforms" or "Topics".
  final String category;
  final String glyph;
  final Color color;
  final String? iconUrl;
  final String description;
  final List<String> keywords;
  final List<String> sources;
  final List<String> communitySources;
  final int memberCount;
  final bool verified;

  static const selectFields = [
    r'$id',
    'name',
    'category',
    'glyph',
    'color',
    'icon',
    'description',
    'keywords',
    'sources',
    'communitySources',
    'memberCount',
    'position',
    'verified',
  ];

  factory Channel.fromRow(Map<String, dynamic> row) {
    final name = '${row['name'] ?? row[r'$id']}';
    final glyph = row['glyph'];
    final category = row['category'];
    final members = row['memberCount'];
    return Channel(
      id: '${row[r'$id']}',
      name: name,
      category: category is String && category.isNotEmpty ? category : 'Other',
      glyph: glyph is String && glyph.isNotEmpty
          ? glyph
          : name.substring(0, name.length < 2 ? name.length : 2),
      color: parseHexColor('${row['color'] ?? ''}') ?? const Color(0xFF4E1CB3),
      iconUrl: iconUrlFor(row['icon']),
      description: '${row['description'] ?? ''}',
      keywords: _strings(row['keywords']),
      sources: _strings(row['sources']),
      communitySources: _strings(row['communitySources']),
      memberCount: members is num && members > 0 ? members.toInt() : 0,
      verified: row['verified'] == true,
    );
  }

  /// Public URL of an icon in the `channel-icons` bucket.
  static String? iconUrlFor(Object? fileId) {
    if (fileId is! String || fileId.isEmpty) return null;
    return '${AppConfig.appwriteEndpoint}/storage/buckets/channel-icons/files/'
        '${Uri.encodeComponent(fileId)}/view?project=${AppConfig.appwriteProjectId}';
  }

  /// "11 members".
  String get memberLabel => memberCount <= 0
      ? 'No members yet'
      : '$memberCount ${memberCount == 1 ? 'member' : 'members'}';

  static List<String> _strings(Object? value) =>
      value is List ? value.whereType<String>().toList() : const [];
}

Color? parseHexColor(String hex) {
  final value = hex.replaceFirst('#', '');
  if (value.length != 6) return null;
  final parsed = int.tryParse(value, radix: 16);
  return parsed == null ? null : Color(0xFF000000 | parsed);
}

/// Readable text on a channel colour.
Color inkFor(Color color) {
  final luma = 0.299 * color.r + 0.587 * color.g + 0.114 * color.b;
  return luma > 0.62 ? const Color(0xFF1D1D1F) : const Color(0xFFFFFFFF);
}

/// The catalog with the lookups rows need.
class ChannelCatalog {
  ChannelCatalog(this.channels)
    : _byId = {for (final c in channels) c.id: c},
      _byKeyword = {
        for (final c in channels.reversed)
          for (final keyword in c.keywords) keyword: c.id,
      };

  final List<Channel> channels;
  final Map<String, Channel> _byId;

  /// First channel in catalog order wins a keyword.
  final Map<String, String> _byKeyword;

  Channel? byId(String? id) => id == null ? null : _byId[id];

  /// The story's own channel when known, else the first topic that names
  /// one (topics are listed most relevant first).
  Channel? forPost({String? channel, List<String> topics = const []}) {
    final own = byId(channel);
    if (own != null) return own;
    for (final topic in topics) {
      final id = _byKeyword[topic];
      if (id != null) return _byId[id];
    }
    return null;
  }

  /// Channels grouped by category, in catalog order.
  List<({String category, List<Channel> channels})> byCategory() {
    final groups = <String, List<Channel>>{};
    for (final c in channels) {
      groups.putIfAbsent(c.category, () => []).add(c);
    }
    return [
      for (final e in groups.entries) (category: e.key, channels: e.value),
    ];
  }

  /// Most members first.
  List<Channel> popular(int count) =>
      ([...channels]..sort((a, b) => b.memberCount.compareTo(a.memberCount)))
          .take(count)
          .toList();
}

/// Case-insensitive match on name, id, category, description and keywords.
bool channelMatches(Channel channel, String query) {
  final term = query.trim().toLowerCase();
  if (term.isEmpty) return true;
  return [
    channel.name,
    channel.id,
    channel.category,
    channel.description,
    ...channel.keywords,
  ].any((text) => text.toLowerCase().contains(term));
}

/// A feed source as people read it (the web's `describeSource`).
class ChannelSource {
  const ChannelSource({
    required this.label,
    required this.href,
    required this.official,
  });

  final String label;
  final String href;
  final bool official;
}

ChannelSource? describeSource(String url, {required bool official}) {
  final parsed = Uri.tryParse(url);
  if (parsed == null || !parsed.hasScheme || parsed.host.isEmpty) return null;
  final domain = parsed.host.replaceFirst(RegExp(r'^www\.'), '');
  final github = RegExp(
    r'^/([^/]+)/([^/]+)/releases\.atom$',
  ).firstMatch(parsed.path);
  if (domain == 'github.com' && github != null) {
    return ChannelSource(
      label: '${github[1]}/${github[2]}',
      href: 'https://github.com/${github[1]}/${github[2]}/releases',
      official: official,
    );
  }
  final devTag = RegExp(r'^/feed/tag/([^/]+)').firstMatch(parsed.path);
  if (domain == 'dev.to' && devTag != null) {
    return ChannelSource(
      label: 'DEV #${devTag[1]}',
      href: 'https://dev.to/t/${devTag[1]}',
      official: official,
    );
  }
  final devUser = RegExp(r'^/feed/([^/]+)').firstMatch(parsed.path);
  if (domain == 'dev.to' && devUser != null) {
    return ChannelSource(
      label: 'DEV @${devUser[1]}',
      href: 'https://dev.to/${devUser[1]}',
      official: official,
    );
  }
  return ChannelSource(label: domain, href: parsed.origin, official: official);
}

/// Official sources first, without repeats.
List<ChannelSource> channelSources(Channel channel) {
  final seen = <String>{};
  return [
    for (final url in channel.sources) describeSource(url, official: true),
    for (final url in channel.communitySources)
      describeSource(url, official: false),
  ].whereType<ChannelSource>().where((s) => seen.add(s.href)).toList();
}
