import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:refetch/core/format/count.dart';
import 'package:refetch/core/network/api_client.dart';
import 'package:refetch/features/stats/data/insights_repository.dart';
import 'package:refetch/features/stats/domain/insights.dart';

class _MockApi extends Mock implements ApiClient {}

void main() {
  late _MockApi api;
  late InsightsRepository repo;

  setUp(() {
    api = _MockApi();
    repo = InsightsRepository(api);
  });

  test('today reads the Today card with votes', () async {
    when(() => api.get('/api/app/insights/today')).thenAnswer(
      (_) async => {
        'stories': 146,
        'yesterday': 187,
        'hours': [73, 0, 48, 25],
        'hour': 4,
        'comments': 64,
        'votes': 32,
        'channels': 38,
      },
    );

    final today = (await repo.today())!;

    expect(today.stories, 146);
    expect(today.votes, 32);
    expect(today.hours, hasLength(24));
    expect(today.hours.take(4), [73, 0, 48, 25]);
    expect(today.busiest, (hour: 0, count: 73));
    expect(today.change, -22);
  });

  test('today is null when the server has none', () async {
    when(
      () => api.get('/api/app/insights/today'),
    ).thenAnswer((_) async => null);
    expect(await repo.today(), isNull);
  });

  test('online reads the live count, or null without analytics', () async {
    when(
      () => api.get('/api/app/insights/live'),
    ).thenAnswer((_) async => {'online': 3});
    expect(await repo.online(), 3);

    when(
      () => api.get('/api/app/insights/live'),
    ).thenAnswer((_) async => {'online': null});
    expect(await repo.online(), isNull);
  });

  test('visitors passes the range and reads the points', () async {
    when(
      () => api.get('/api/app/insights/visitors', query: {'range': '30d'}),
    ).thenAnswer(
      (_) async => {
        'points': [
          {'label': '2026-11-09', 'visitors': 3955},
          {'label': '2026-11-10', 'visitors': 3950},
        ],
        'total': 7000,
      },
    );

    final series = (await repo.visitors(VisitorRange.month))!;

    expect(series.points, hasLength(2));
    expect(series.points.first.visitors, 3955);
    expect(series.total, 7000);
    expect(
      visitorLabel(series.points.first.label, VisitorRange.month),
      'Nov 9',
    );
  });

  test('community reads the totals and knows the vote cap', () async {
    when(() => api.get('/api/app/stats')).thenAnswer(
      (_) async => {
        'community': {
          'stories': 63721,
          'comments': 46878,
          'votes': 5000,
          'members': 126,
          'channels': 47,
          'follows': 1195,
          'channelJoins': 102,
        },
        'traffic': null,
      },
    );

    final stats = (await repo.community())!;

    expect(stats.stories, 63721);
    expect(stats.channelJoins, 102);
    expect(stats.votesCapped, isTrue);
  });

  test('visitor labels by range', () {
    expect(visitorLabel('2026-12-07T05:00:00.000Z', VisitorRange.day), '05:00');
    expect(visitorLabel('2026-11-01', VisitorRange.year), 'Nov 2026');
    expect(visitorLabel('weird', VisitorRange.day), 'weird');
  });

  test('counts format like the web', () {
    expect(formatCount(63721), '63,721');
    expect(formatCount(126), '126');
    expect(formatCount(1000000), '1,000,000');
    expect(compactCount(425380), '425.4K');
    expect(compactCount(1000), '1K');
    expect(compactCount(1520000), '1.5M');
    expect(compactCount(999), '999');
  });
}
