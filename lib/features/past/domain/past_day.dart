/// Past front pages (the web's `src/lib/past.ts`): a day runs midnight to
/// midnight UTC and is written `YYYY-MM-DD`.
library;

/// Refetch's first stories; nothing before this day.
const pastStart = '2025-08-01';

String toDay(DateTime time) => time.toUtc().toIso8601String().substring(0, 10);

bool isDay(String day) {
  final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(day);
  if (match == null) return false;
  final parsed = DateTime.utc(
    int.parse(match[1]!),
    int.parse(match[2]!),
    int.parse(match[3]!),
  );
  return toDay(parsed) == day;
}

String shiftDay(String day, int days) =>
    toDay(DateTime.parse('${day}T00:00:00.000Z').add(Duration(days: days)));

/// The day as an ISO range for queries: `[start, end)`.
({String start, String end}) dayRange(String day) {
  final start = DateTime.parse('${day}T00:00:00.000Z');
  return (
    start: start.toIso8601String(),
    end: start.add(const Duration(days: 1)).toIso8601String(),
  );
}

/// The days with a front page, newest first: yesterday back [count] days,
/// stopping at [pastStart].
List<String> recentDays({required int count, DateTime? now}) {
  final days = <String>[];
  var day = shiftDay(toDay(now ?? DateTime.now()), -1);
  while (days.length < count && day.compareTo(pastStart) >= 0) {
    days.add(day);
    day = shiftDay(day, -1);
  }
  return days;
}

const _weekdays = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];
const _months = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

/// "Saturday, October 31, 2026", or without the weekday.
String formatDay(String day, {bool weekday = true}) {
  final date = DateTime.parse('${day}T12:00:00.000Z');
  final text = '${_months[date.month - 1]} ${date.day}, ${date.year}';
  return weekday ? '${_weekdays[date.weekday - 1]}, $text' : text;
}
