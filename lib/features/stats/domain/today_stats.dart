/// The "Today" card: on-topic stories since midnight UTC, by hour, and the
/// conversation around them (the web's `getTodayStats`).
class TodayStats {
  const TodayStats({
    required this.stories,
    required this.yesterday,
    required this.hours,
    required this.hour,
    required this.comments,
    required this.channels,
    this.votes,
  });

  /// `GET /api/app/insights/today`.
  factory TodayStats.fromJson(Map<String, dynamic> json) {
    final hours = json['hours'];
    return TodayStats(
      stories: asInt(json['stories']),
      yesterday: asInt(json['yesterday']),
      hours: [
        for (var i = 0; i < 24; i++)
          hours is List && i < hours.length ? asInt(hours[i]) : 0,
      ],
      hour: asInt(json['hour']).clamp(0, 23),
      comments: asInt(json['comments']),
      channels: asInt(json['channels']),
      votes: json['votes'] is num ? asInt(json['votes']) : null,
    );
  }

  final int stories;

  /// Stories by this time yesterday.
  final int yesterday;

  /// 24 counts, one per UTC hour.
  final List<int> hours;

  /// The current UTC hour; later bars are still ahead.
  final int hour;
  final int comments;

  /// Distinct channels stories were tagged with today.
  final int channels;

  /// Votes cast today; only the app API can count them.
  final int? votes;

  /// Change against yesterday by this time, in whole percent; null without
  /// a baseline.
  int? get change => percentChange(stories, yesterday);

  /// The busiest hour so far, or null before the day's first story.
  ({int hour, int count})? get busiest {
    ({int hour, int count})? best;
    for (var i = 0; i <= hour && i < hours.length; i++) {
      if (hours[i] > (best?.count ?? 0)) best = (hour: i, count: hours[i]);
    }
    return best;
  }
}

DateTime utcMidnight(DateTime now) {
  final utc = now.toUtc();
  return DateTime.utc(utc.year, utc.month, utc.day);
}

/// Counts [times] into the 24 hours after [midnight].
List<int> bucketHours(Iterable<DateTime> times, DateTime midnight) {
  final hours = List.filled(24, 0);
  for (final time in times) {
    final hour = time.difference(midnight).inMinutes ~/ 60;
    if (!time.isBefore(midnight) && hour < 24) hours[hour]++;
  }
  return hours;
}

int? percentChange(int current, int previous) {
  if (previous == 0) return null;
  return ((current - previous) / previous * 100).round();
}

int asInt(Object? value) =>
    value is num ? value.toInt() : int.tryParse('$value') ?? 0;
