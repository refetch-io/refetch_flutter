import 'today_stats.dart' show asInt;

/// The Visitors card's ranges, as on the web's activity widget.
enum VisitorRange {
  day('24h', '24H', 'Last 24 hours'),
  month('30d', '30D', 'Last 30 days'),
  year('1y', '1Y', 'Last 12 months');

  const VisitorRange(this.value, this.label, this.caption);

  /// The API's `range` value.
  final String value;
  final String label;
  final String caption;
}

class VisitorPoint {
  const VisitorPoint({required this.label, required this.visitors});

  /// An hour (ISO time), a day (`2026-11-09`) or a month (`2026-11-01`).
  final String label;
  final int visitors;
}

/// `GET /api/app/insights/visitors`.
class VisitorSeries {
  const VisitorSeries({required this.points, required this.total});

  factory VisitorSeries.fromJson(Map<String, dynamic> json) {
    final points = [
      for (final point in json['points'] as List? ?? const [])
        if (point is Map)
          VisitorPoint(
            label: '${point['label'] ?? ''}',
            visitors: asInt(point['visitors']),
          ),
    ];
    return VisitorSeries(
      points: points,
      total: json['total'] is num
          ? asInt(json['total'])
          : points.fold(0, (sum, p) => sum + p.visitors),
    );
  }

  final List<VisitorPoint> points;
  final int total;
}

/// All-time totals from `GET /api/app/stats` (its `community` half).
class CommunityStats {
  const CommunityStats({
    required this.stories,
    required this.comments,
    required this.votes,
    required this.members,
    required this.channels,
    required this.follows,
    required this.channelJoins,
  });

  factory CommunityStats.fromJson(Map<String, dynamic> json) => CommunityStats(
    stories: asInt(json['stories']),
    comments: asInt(json['comments']),
    votes: asInt(json['votes']),
    members: asInt(json['members']),
    channels: asInt(json['channels']),
    follows: asInt(json['follows']),
    channelJoins: asInt(json['channelJoins']),
  );

  /// Appwrite counts at most this many rows, so [votes] stops here.
  static const countCap = 5000;

  final int stories;
  final int comments;
  final int votes;
  final int members;
  final int channels;
  final int follows;
  final int channelJoins;

  bool get votesCapped => votes >= countCap;
}

/// `14:00` for an hour, `Nov 9` for a day, `Nov 2026` for a month.
String visitorLabel(String label, VisitorRange range) {
  final parsed = DateTime.tryParse(label);
  if (parsed == null) return label;
  // Days and months carry no zone; they are UTC dates.
  final time = parsed.isUtc
      ? parsed
      : DateTime.utc(parsed.year, parsed.month, parsed.day, parsed.hour);
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  return switch (range) {
    VisitorRange.day => '${time.hour.toString().padLeft(2, '0')}:00',
    VisitorRange.month => '${months[time.month - 1]} ${time.day}',
    VisitorRange.year => '${months[time.month - 1]} ${time.year}',
  };
}
