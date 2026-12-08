import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:refetch/core/network/api_client.dart';
import 'package:refetch/core/network/api_exception.dart';
import 'package:refetch/features/auth/domain/app_user.dart';
import 'package:refetch/features/auth/presentation/auth_controller.dart';
import 'package:refetch/features/feed/domain/post.dart';
import 'package:refetch/features/moderation/data/mutes_repository.dart';
import 'package:refetch/features/moderation/domain/mute.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockApi extends Mock implements ApiClient {}

Post _post({
  String title = 'Hello world',
  String? link,
  String? userId,
  String? channel,
  List<String> topics = const [],
}) => Post.fromRow({
  r'$id': 'p',
  'title': title,
  'link': link,
  'userId': userId,
  'channel': channel,
  'topics': topics,
});

void main() {
  group('MuteSet.hides', () {
    const set = MuteSet(
      mutes: [
        Mute(kind: 'domain', value: 'example.com'),
        Mute(kind: 'channel', value: 'crypto'),
        Mute(kind: 'topic', value: 'web3'),
        Mute(kind: 'keyword', value: 'rust'),
        Mute(kind: 'keyword', value: 'c++'),
      ],
      authors: [MutedAuthor(id: 'u1', name: 'Spammy')],
    );

    test('hides muted authors everywhere', () {
      expect(set.hides(_post(userId: 'u1')), isTrue);
      expect(set.hides(_post(userId: 'u2')), isFalse);
    });

    test('hides sites, channels, topics and words only with stories', () {
      final site = _post(link: 'https://blog.example.com/a');
      expect(set.hides(site), isFalse);
      expect(set.hides(site, stories: true), isTrue);
      expect(set.hides(_post(channel: 'crypto'), stories: true), isTrue);
      expect(set.hides(_post(topics: ['Web3']), stories: true), isTrue);
      expect(
        set.hides(_post(link: 'https://notexample.com/'), stories: true),
        isFalse,
      );
    });

    test('words match whole words, as on the web', () {
      expect(keywordMatches('Rust 2.0 ships', 'rust'), isTrue);
      expect(keywordMatches('Trusted types', 'rust'), isFalse);
      expect(keywordMatches('What C++26 brings', 'c++'), isTrue);
      expect(keywordMatches('Café culture', 'café'), isTrue);
    });
  });

  group('ModerationRepository', () {
    late _MockApi api;
    late ModerationRepository repo;

    setUp(() {
      api = _MockApi();
      repo = ModerationRepository(api);
    });

    test('lists mutes and skips malformed ones', () async {
      when(() => api.get('/api/app/mutes', auth: true)).thenAnswer(
        (_) async => [
          {'kind': 'domain', 'value': 'example.com'},
          {'kind': 'keyword'},
        ],
      );

      final mutes = await repo.mutes();

      expect(mutes.single.same('domain', 'example.com'), isTrue);
    });

    test('mutes and reports send the documented bodies', () async {
      when(
        () => api.post(any(), body: any(named: 'body')),
      ).thenAnswer((_) async => {'kind': 'domain', 'value': 'example.com'});

      final mute = await repo.setMuted('domain', 'www.example.com', true);
      await repo.report(
        resourceType: 'comment',
        resourceId: 'c1',
        reason: 'spam',
      );

      expect(mute.value, 'example.com');
      verify(
        () => api.post(
          '/api/app/mutes',
          body: {'kind': 'domain', 'value': 'www.example.com', 'muted': true},
        ),
      );
      verify(
        () => api.post(
          '/api/app/reports',
          body: {
            'resourceType': 'comment',
            'resourceId': 'c1',
            'reason': 'spam',
          },
        ),
      );
    });
  });

  group('MutesController', () {
    late _MockApi api;

    ProviderContainer container({AppUser? user}) {
      final container = ProviderContainer(
        overrides: [
          apiClientProvider.overrideWithValue(api),
          currentUserProvider.overrideWithValue(user),
        ],
      );
      addTearDown(container.dispose);
      return container;
    }

    setUp(() {
      api = _MockApi();
      SharedPreferences.setMockInitialValues({});
    });

    test('keeps author mutes on the device, signed out', () async {
      final c = container();
      await c.read(mutesProvider.future);

      await c
          .read(mutesProvider.notifier)
          .setAuthorMuted(const MutedAuthor(id: 'u1', name: 'Sam'), true);

      expect(c.read(mutesProvider).value!.hidesAuthor('u1'), isTrue);
      expect((await MutedAuthorStore().read()).single.name, 'Sam');
      verifyNever(() => api.get(any(), auth: any(named: 'auth')));

      await c
          .read(mutesProvider.notifier)
          .setAuthorMuted(const MutedAuthor(id: 'u1', name: 'Sam'), false);
      expect(await MutedAuthorStore().read(), isEmpty);
    });

    test('rolls back a refused mute', () async {
      when(
        () => api.get('/api/app/mutes', auth: true),
      ).thenAnswer((_) async => <Object>[]);
      when(
        () => api.post('/api/app/mutes', body: any(named: 'body')),
      ).thenThrow(const ApiException(400, 'Enter a site like example.com.'));
      final c = container(
        user: const AppUser(id: 'me', name: 'Me', email: 'me@example.com'),
      );
      await c.read(mutesProvider.future);

      await expectLater(
        c.read(mutesProvider.notifier).setMuted('domain', 'x', true),
        throwsA(isA<ApiException>()),
      );
      expect(c.read(mutesProvider).value!.mutes, isEmpty);
    });
  });
}
