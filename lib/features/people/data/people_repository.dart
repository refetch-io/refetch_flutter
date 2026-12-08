import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../feed/domain/post.dart';
import '../domain/person.dart';

/// Profiles, follows and verified badges through the app API.
class PeopleRepository {
  PeopleRepository(this._api);

  final ApiClient _api;

  Future<Map<String, Verification>> verified() async =>
      parseVerified(await _api.get('/api/app/verified'));

  /// With [signedIn], also how the viewer relates to them.
  Future<Profile> profile(String userId, {bool signedIn = false}) async =>
      Profile.fromJson(
        await _api.get('/api/app/profiles/$userId', auth: signedIn)
            as Map<String, dynamic>,
      );

  /// [page] counts from 1.
  Future<PeoplePage> followers(String userId, int page) async =>
      PeoplePage.fromJson(
        await _api.get(
          '/api/app/profiles/$userId/followers',
          query: {'page': '$page'},
        ),
      );

  Future<PeoplePage> following(String userId, int page) async =>
      PeoplePage.fromJson(
        await _api.get(
          '/api/app/profiles/$userId/following',
          query: {'page': '$page'},
        ),
      );

  /// People by name; needs 2+ characters.
  Future<List<PersonCard>> search(String term) async {
    final q = term.trim();
    if (q.length < 2) return const [];
    final data = await _api.get('/api/app/people', query: {'q': q}, auth: true);
    return [
      if (data is List)
        for (final person in data)
          if (person is Map<String, dynamic>) PersonCard.fromJson(person),
    ];
  }

  Future<void> follow(String userId) => _api.post('/api/app/follows/$userId');

  Future<void> unfollow(String userId) =>
      _api.delete('/api/app/follows/$userId');

  /// Stories from the channels and people the viewer follows.
  Future<PostPage> followingFeed(int page) async => PostPage.fromJson(
    await _api.get(
      '/api/app/feed/following',
      query: {'page': '$page'},
      auth: true,
    ),
  );
}

final peopleRepositoryProvider = Provider<PeopleRepository>((ref) {
  return PeopleRepository(ref.watch(apiClientProvider));
});

/// Everyone verified, loaded once per session.
final verifiedPeopleProvider = FutureProvider<Map<String, Verification>>((ref) {
  return ref.watch(peopleRepositoryProvider).verified();
});

final profileProvider = FutureProvider.autoDispose.family<Profile, String>((
  ref,
  userId,
) {
  final signedIn = ref.watch(currentUserProvider) != null;
  return ref
      .watch(peopleRepositoryProvider)
      .profile(userId, signedIn: signedIn);
});

/// Follows changed in this session, by user id, over what profiles said.
class FollowController extends Notifier<Map<String, bool>> {
  @override
  Map<String, bool> build() {
    ref.watch(currentUserProvider);
    return const {};
  }

  /// Follows or unfollows at once, rolling back if the server refuses.
  Future<void> setFollowing(String userId, bool following) async {
    final before = state;
    state = {...state, userId: following};
    try {
      final repo = ref.read(peopleRepositoryProvider);
      await (following ? repo.follow(userId) : repo.unfollow(userId));
    } catch (_) {
      state = before;
      rethrow;
    }
  }
}

final followProvider = NotifierProvider<FollowController, Map<String, bool>>(
  FollowController.new,
);
