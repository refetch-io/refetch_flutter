import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../auth/presentation/auth_controller.dart';

/// The channels the signed-in person joined (`/api/app/channels/*`).
class JoinedChannelsRepository {
  JoinedChannelsRepository(this._api);

  final ApiClient _api;

  Future<Set<String>> ids() async {
    final data = await _api.get('/api/app/channels/joined', auth: true);
    return {if (data is List) ...data.map((id) => '$id')};
  }

  Future<void> join(String channelId) =>
      _api.post('/api/app/channels/$channelId/join');

  Future<void> leave(String channelId) =>
      _api.delete('/api/app/channels/$channelId/join');
}

final joinedChannelsRepositoryProvider = Provider<JoinedChannelsRepository>((
  ref,
) {
  return JoinedChannelsRepository(ref.watch(apiClientProvider));
});

class JoinedChannelsController extends AsyncNotifier<Set<String>> {
  @override
  Future<Set<String>> build() async {
    if (ref.watch(currentUserProvider) == null) return const {};
    return ref.read(joinedChannelsRepositoryProvider).ids();
  }

  /// Joins or leaves at once, rolling back if the server refuses. Returns
  /// whether the channel is now joined.
  Future<bool> toggle(String channelId) async {
    final before = state.value ?? const <String>{};
    final join = !before.contains(channelId);
    state = AsyncData(
      join ? {...before, channelId} : ({...before}..remove(channelId)),
    );
    try {
      final repo = ref.read(joinedChannelsRepositoryProvider);
      await (join ? repo.join(channelId) : repo.leave(channelId));
      return join;
    } catch (_) {
      state = AsyncData(before);
      rethrow;
    }
  }
}

final joinedChannelsProvider =
    AsyncNotifierProvider<JoinedChannelsController, Set<String>>(
      JoinedChannelsController.new,
    );
