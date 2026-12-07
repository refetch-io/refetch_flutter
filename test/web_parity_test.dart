import 'dart:convert';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:refetch/features/channels/domain/channel.dart';
import 'package:refetch/features/feed/data/feed_repository.dart';
import 'package:refetch/features/feed/domain/post.dart';
import 'package:refetch/features/past/domain/past_day.dart';
import 'package:refetch/features/stats/domain/today_stats.dart';
import 'package:refetch/features/topics/domain/topic.dart';

List<Map<String, dynamic>> _decode(List<String> queries) => [
  for (final q in queries) jsonDecode(q) as Map<String, dynamic>,
];

Channel _channel(String id, List<String> keywords, {int members = 0}) =>
    Channel(
      id: id,
      name: id,
      category: 'Topics',
      glyph: id.substring(0, 2),
      color: const Color(0xFF4E1CB3),
      keywords: keywords,
      memberCount: members,
    );

void main() {
  group('channels', () {
    final catalog = ChannelCatalog([
      _channel('ai', ['AI', 'Machine Learning'], members: 3),
      _channel('python', ['Python', 'AI'], members: 9),
    ]);

    test('a known channel id wins over topics', () {
      expect(catalog.forPost(channel: 'python', topics: ['AI'])?.id, 'python');
    });

    test('otherwise the first topic naming a channel, first channel first', () {
      expect(catalog.forPost(topics: ['Rust', 'AI'])?.id, 'ai');
      expect(
        catalog.forPost(channel: 'gone', topics: ['Python'])?.id,
        'python',
      );
      expect(catalog.forPost(topics: ['Rust']), isNull);
    });

    test('popular sorts by members', () {
      expect(catalog.popular(1).single.id, 'python');
    });

    test('rows parse with fallbacks', () {
      final channel = Channel.fromRow({
        r'$id': 'go',
        'name': 'Go',
        'color': '#00ADD8',
        'icon': 'go-1',
        'memberCount': -2,
      });
      expect(channel.category, 'Other');
      expect(channel.glyph, 'Go');
      expect(channel.color, const Color(0xFF00ADD8));
      expect(channel.memberLabel, 'No members yet');
      expect(channel.iconUrl, contains('/buckets/channel-icons/files/go-1/'));
    });

    test('sources read like the web', () {
      expect(
        describeSource(
          'https://github.com/appwrite/appwrite/releases.atom',
          official: true,
        )?.label,
        'appwrite/appwrite',
      );
      expect(
        describeSource('https://dev.to/feed/tag/rust', official: false)?.label,
        'DEV #rust',
      );
      expect(
        describeSource(
          'https://www.appwrite.io/blog/rss.xml',
          official: true,
        )?.label,
        'appwrite.io',
      );
    });

    test('the channel feed matches its tag or its keywords', () {
      final qs = _decode(
        PostFeed.channel(
          _channel('ai', ['AI']),
          hot: true,
          now: DateTime.utc(2026, 12, 8),
        ).page(limit: 25, offset: 0),
      );
      final or = qs.firstWhere((q) => q['method'] == 'or');
      expect(jsonEncode(or), contains('"containsAny"'));
      expect(qs.firstWhere((q) => q['method'] == 'greaterThan')['values'], [
        '2026-12-01T00:00:00.000Z',
      ]);
    });
  });

  group('topics', () {
    test('keys normalise like topic-stats', () {
      expect(topicKey('  Machine Learning! '), 'machine-learning');
      expect(topicKey('C++ / Rust'), 'c-rust');
    });

    test('label variants cover common casings', () {
      expect(
        topicLabelVariants('machine learning'),
        containsAll([
          'machine learning',
          'Machine Learning',
          'MACHINE LEARNING',
        ]),
      );
      expect(topicLabelVariants('  '), isEmpty);
    });
  });

  group('past days', () {
    test('a day is its UTC range', () {
      expect(dayRange('2026-12-06'), (
        start: '2026-12-06T00:00:00.000Z',
        end: '2026-12-07T00:00:00.000Z',
      ));
      expect(isDay('2026-02-30'), isFalse);
      expect(formatDay('2026-10-31'), 'Saturday, October 31, 2026');
    });

    test('recent days start yesterday and stop at the first day', () {
      final days = recentDays(count: 3, now: DateTime.utc(2025, 8, 3, 9));
      expect(days, ['2025-08-02', '2025-08-01']);
    });

    test('the day feed is ordered by votes, then score', () {
      final qs = _decode(PostFeed.day('2026-12-06').page(limit: 25, offset: 0));
      expect(
        qs.where((q) => q['method'] == 'orderDesc').map((q) => q['attribute']),
        ['count', 'score', r'$createdAt'],
      );
    });
  });

  test('the domain feed matches http, https and www links', () {
    final or = _decode([domainFilter('dev.to')]).single;
    final prefixes = [
      for (final q in or['values'] as List) (q as Map)['values'].single,
    ];
    expect(prefixes, [
      'https://dev.to/',
      'https://www.dev.to/',
      'http://dev.to/',
      'http://www.dev.to/',
    ]);
  });

  group('today', () {
    final midnight = DateTime.utc(2026, 12, 7);

    test('stories fall into UTC hours', () {
      final hours = bucketHours([
        DateTime.utc(2026, 12, 7, 0, 5),
        DateTime.utc(2026, 12, 7, 0, 59),
        DateTime.utc(2026, 12, 7, 13),
        DateTime.utc(2026, 12, 6, 23, 59),
        DateTime.utc(2026, 12, 8, 0, 1),
      ], midnight);
      expect(hours[0], 2);
      expect(hours[13], 1);
      expect(hours.reduce((a, b) => a + b), 3);
    });

    test('change is whole percent against yesterday by now', () {
      expect(percentChange(235, 226), 4);
      expect(percentChange(50, 100), -50);
      expect(percentChange(3, 0), isNull);
    });
  });

  test('posts read their channel and topics', () {
    final post = Post.fromRow({
      r'$id': 'p1',
      'title': 't',
      'channel': '',
      'topics': ['AI', 3],
    });
    expect(post.channel, isNull);
    expect(post.topics, ['AI']);
  });

  test('busiest hour looks only at hours so far', () {
    final hours = List.filled(24, 0)
      ..[2] = 5
      ..[3] = 7
      ..[20] = 50;
    TodayStats at(int hour) => TodayStats(
      stories: 12,
      yesterday: 0,
      hours: hours,
      hour: hour,
      comments: 0,
      channels: 0,
    );
    expect(at(3).busiest, (hour: 3, count: 7));
    expect(at(2).busiest, (hour: 2, count: 5));
    expect(at(1).busiest, isNull);
  });
}
