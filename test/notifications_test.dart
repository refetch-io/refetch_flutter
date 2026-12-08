import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:refetch/core/network/api_client.dart';
import 'package:refetch/features/notifications/data/notifications_repository.dart';
import 'package:refetch/features/notifications/domain/app_notification.dart';

class _MockApi extends Mock implements ApiClient {}

void main() {
  late _MockApi api;
  late NotificationsRepository repo;

  setUp(() {
    api = _MockApi();
    repo = NotificationsRepository(api);
  });

  test('list pages with a cursor and reads each kind', () async {
    when(
      () => api.get(
        '/api/app/notifications',
        query: {'before': 'n0'},
        auth: true,
      ),
    ).thenAnswer(
      (_) async => {
        'notifications': [
          {
            'id': 'n1',
            'type': 'reply',
            'actor': {'id': 'u2', 'name': 'Priya'},
            'postId': 'p1',
            'postTitle': 'Rust 2.0 ships',
            'commentId': 'c1',
            'preview': 'Agreed,\n  totally',
            'read': false,
            'createdAt': '2026-12-08T01:00:00.000Z',
          },
          {
            'id': 'n2',
            'type': 'follow',
            'actor': {'id': 'u3', 'name': 'Sam'},
            'postId': null,
            'postTitle': null,
            'commentId': null,
            'preview': '',
            'read': true,
            'createdAt': '2026-12-07T01:00:00.000Z',
          },
          {
            'id': 'n3',
            'type': 'milestone',
            'actor': null,
            'postId': 'p2',
            'postTitle': 'My story',
            'commentId': null,
            'preview': '25',
            'read': true,
            'createdAt': '2026-12-06T01:00:00.000Z',
          },
        ],
        'nextCursor': 'n3',
      },
    );

    final page = await repo.list(before: 'n0');

    expect(page.nextCursor, 'n3');
    final [reply, follow, milestone] = page.notifications;
    expect(reply.headline, 'Priya replied to your comment');
    expect(reply.detail, 'Agreed, totally');
    expect(reply.path, '/thread/p1');
    expect(reply.read, isFalse);
    expect(follow.headline, 'Sam started following you');
    expect(follow.detail, isNull);
    expect(follow.path, '/users/u3');
    expect(milestone.headline, 'Your story reached 25 points');
    expect(milestone.detail, 'My story');
    expect(milestone.actorName, isNull);
  });

  test('the last page has no cursor', () {
    final page = NotificationPage.fromJson({
      'notifications': <Object>[],
      'nextCursor': null,
    });
    expect(page.notifications, isEmpty);
    expect(page.nextCursor, isNull);
  });

  test('unread count and mark read', () async {
    when(
      () => api.get('/api/app/notifications/count', auth: true),
    ).thenAnswer((_) async => {'count': 4});
    when(
      () => api.post('/api/app/notifications/read', body: any(named: 'body')),
    ).thenAnswer((_) async => null);

    expect(await repo.unread(), 4);
    await repo.markRead();
    await repo.markRead(['n1']);

    final bodies = verify(
      () => api.post(
        '/api/app/notifications/read',
        body: captureAny(named: 'body'),
      ),
    ).captured;
    expect(bodies, [
      <String, Object>{},
      {
        'ids': ['n1'],
      },
    ]);
  });
}
