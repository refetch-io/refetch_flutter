import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:refetch/core/network/api_client.dart';
import 'package:refetch/core/network/api_exception.dart';
import 'package:refetch/features/auth/domain/app_user.dart';
import 'package:refetch/features/auth/presentation/auth_controller.dart';
import 'package:refetch/features/feed/domain/post.dart';
import 'package:refetch/features/saves/data/saves_repository.dart';

class _MockApi extends Mock implements ApiClient {}

class _MockSaves extends Mock implements SavesRepository {}

const _user = AppUser(id: 'u1', name: 'Jane', email: 'jane@example.com');

void main() {
  group('SavesRepository', () {
    late _MockApi api;
    late SavesRepository repo;

    setUp(() {
      api = _MockApi();
      repo = SavesRepository(api);
    });

    test('list reads a FeedPage of app API posts', () async {
      when(
        () => api.get('/api/app/saves', query: {'page': '2'}, auth: true),
      ).thenAnswer(
        (_) async => {
          'posts': [
            {
              'id': 'p1',
              'title': 'Hello',
              'description': '',
              'link': 'https://www.example.com/a',
              'domain': 'example.com',
              'type': 'show',
              'userId': 'u9',
              'userName': 'sam',
              'count': 12,
              'countComments': 3,
              'readingTime': 4,
              'createdAt': '2026-12-01T10:00:00.000Z',
              'channel': 'rust',
              'vote': 'up',
            },
          ],
          'page': 2,
          'hasMore': true,
        },
      );

      final page = await repo.list(2);

      expect(page.hasMore, isTrue);
      final post = page.posts.single;
      expect(post.id, 'p1');
      expect(post.domain, 'example.com');
      expect(post.isShow, isTrue);
      expect(post.author, 'sam');
      expect(post.userId, 'u9');
      expect(post.count, 12);
      expect(post.channel, 'rust');
      expect(post.currentVote, 'up');
      expect(post.createdAt, DateTime.utc(2026, 12, 1, 10));
    });

    test('ids, save and unsave hit the right routes', () async {
      when(
        () => api.get('/api/app/saves/ids', auth: true),
      ).thenAnswer((_) async => ['p1', 'p2']);
      when(
        () => api.post('/api/app/saves', body: {'postId': 'p3'}),
      ).thenAnswer((_) async => null);
      when(() => api.delete('/api/app/saves/p1')).thenAnswer((_) async => null);

      expect(await repo.ids(), {'p1', 'p2'});
      await repo.save('p3');
      await repo.unsave('p1');

      verify(() => api.post('/api/app/saves', body: {'postId': 'p3'}));
      verify(() => api.delete('/api/app/saves/p1'));
    });
  });

  group('SavesController', () {
    late _MockSaves repo;

    ProviderContainer container({AppUser? user = _user}) {
      final container = ProviderContainer(
        overrides: [
          savesRepositoryProvider.overrideWithValue(repo),
          currentUserProvider.overrideWithValue(user),
        ],
      );
      addTearDown(container.dispose);
      return container;
    }

    setUp(() => repo = _MockSaves());

    test('is empty and asks nothing when signed out', () async {
      final c = container(user: null);
      expect(await c.read(savesProvider.future), isEmpty);
      verifyNever(() => repo.ids());
    });

    test('toggles optimistically', () async {
      when(() => repo.ids()).thenAnswer((_) async => {'p1'});
      when(() => repo.save('p2')).thenAnswer((_) async {});
      when(() => repo.unsave('p1')).thenAnswer((_) async {});
      final c = container();
      await c.read(savesProvider.future);
      final saves = c.read(savesProvider.notifier);

      final saving = saves.toggle('p2');
      expect(saves.isSaved('p2'), isTrue);
      expect(await saving, isTrue);

      expect(await saves.toggle('p1'), isFalse);
      expect(c.read(savesProvider).value, {'p2'});
    });

    test('rolls back when the server refuses', () async {
      when(() => repo.ids()).thenAnswer((_) async => const {});
      when(
        () => repo.save('p1'),
      ).thenThrow(const ApiException(401, 'Please sign in to continue.'));
      final c = container();
      await c.read(savesProvider.future);

      await expectLater(
        c.read(savesProvider.notifier).toggle('p1'),
        throwsA(isA<ApiException>()),
      );
      expect(c.read(savesProvider).value, isEmpty);
    });
  });

  test('PostPage tolerates a missing body', () {
    final page = PostPage.fromJson(null);
    expect(page.posts, isEmpty);
    expect(page.hasMore, isFalse);
  });
}
