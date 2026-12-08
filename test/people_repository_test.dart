import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:refetch/core/network/api_client.dart';
import 'package:refetch/core/network/api_exception.dart';
import 'package:refetch/features/auth/presentation/auth_controller.dart';
import 'package:refetch/features/people/data/people_repository.dart';

class _MockApi extends Mock implements ApiClient {}

void main() {
  late _MockApi api;
  late PeopleRepository repo;

  setUp(() {
    api = _MockApi();
    repo = PeopleRepository(api);
  });

  test('verified maps people to badges and skips unknown kinds', () async {
    when(() => api.get('/api/app/verified')).thenAnswer(
      (_) async => {
        '0': {'kind': 'bot', 'org': null},
        'u1': {'kind': 'refetcher', 'org': 'appwrite'},
        'u2': {'kind': 'mystery'},
      },
    );

    final verified = await repo.verified();

    expect(verified.keys, ['0', 'u1']);
    expect(verified['0']!.isBot, isTrue);
    expect(verified['0']!.label, 'Refetch’s scout');
    expect(verified['u1']!.org, 'appwrite');
    expect(verified['u1']!.label, 'Verified refetcher');
  });

  test('profile reads counts, badge and the viewer', () async {
    when(() => api.get('/api/app/profiles/u1', auth: true)).thenAnswer(
      (_) async => {
        'id': 'u1',
        'name': 'eldad',
        'bio': 'Founder and CEO @ Appwrite',
        'website': 'https://eldadfux.com',
        'joinedAt': '2025-08-08T17:31:19.867+00:00',
        'allowMessages': 'everyone',
        'isBot': false,
        'verified': {'kind': 'refetcher', 'org': 'appwrite'},
        'stats': {
          'karma': 11,
          'stories': 8,
          'comments': 39,
          'followers': 16,
          'following': 11,
        },
        'viewer': {
          'isSelf': false,
          'blocked': false,
          'canMessage': true,
          'following': true,
        },
      },
    );

    final profile = await repo.profile('u1', signedIn: true);

    expect(profile.name, 'eldad');
    expect(profile.website, 'https://eldadfux.com');
    expect(profile.verified!.org, 'appwrite');
    expect(profile.followers, 16);
    expect(profile.following, 11);
    expect(profile.viewer!.following, isTrue);
    expect(profile.followable, isTrue);
    expect(profile.joinedAt!.year, 2025);
  });

  test(
    'a signed-out profile has no viewer; bots and you are not followable',
    () async {
      when(() => api.get('/api/app/profiles/0')).thenAnswer(
        (_) async => {
          'id': '0',
          'name': 'Scout',
          'isBot': true,
          'viewer': null,
        },
      );

      final scout = await repo.profile('0');

      expect(scout.viewer, isNull);
      expect(scout.followable, isFalse);
      expect(scout.bio, '');
      expect(scout.stories, 0);
    },
  );

  test('followers pages people with their bios', () async {
    when(
      () => api.get('/api/app/profiles/u1/followers', query: {'page': '2'}),
    ).thenAnswer(
      (_) async => {
        'people': [
          {'id': 'a', 'name': 'Priya', 'bio': 'Product engineer.'},
          {'id': 'b', 'name': '', 'bio': null},
        ],
        'page': 2,
        'hasMore': false,
      },
    );

    final page = await repo.followers('u1', 2);

    expect(page.hasMore, isFalse);
    expect(page.people.first.bio, 'Product engineer.');
    expect(page.people.last.name, 'Anonymous');
  });

  test('search needs two characters and signs in', () async {
    expect(await repo.search(' a '), isEmpty);
    verifyNever(() => api.get(any(), query: any(named: 'query'), auth: true));

    when(
      () => api.get('/api/app/people', query: {'q': 'pr'}, auth: true),
    ).thenAnswer(
      (_) async => [
        {'id': 'a', 'name': 'Priya'},
      ],
    );
    final people = await repo.search('pr');
    expect(people.single.name, 'Priya');
  });

  test('following feed pages stories', () async {
    when(
      () =>
          api.get('/api/app/feed/following', query: {'page': '1'}, auth: true),
    ).thenAnswer(
      (_) async => {
        'posts': [
          {'id': 'p1', 'title': 'Hi', 'userName': 'sam', 'count': 2},
        ],
        'page': 1,
        'hasMore': false,
        'joined': 3,
      },
    );

    final page = await repo.followingFeed(1);

    expect(page.posts.single.title, 'Hi');
  });

  test('follow and unfollow roll back when the server refuses', () async {
    when(() => api.post('/api/app/follows/u1')).thenAnswer((_) async => null);
    when(
      () => api.delete('/api/app/follows/u2'),
    ).thenThrow(const ApiException(401, 'Please sign in to continue.'));
    final container = ProviderContainer(
      overrides: [
        peopleRepositoryProvider.overrideWithValue(repo),
        currentUserProvider.overrideWithValue(null),
      ],
    );
    addTearDown(container.dispose);
    final follows = container.read(followProvider.notifier);

    await follows.setFollowing('u1', true);
    await expectLater(
      follows.setFollowing('u2', false),
      throwsA(isA<ApiException>()),
    );

    expect(container.read(followProvider), {'u1': true});
  });
}
