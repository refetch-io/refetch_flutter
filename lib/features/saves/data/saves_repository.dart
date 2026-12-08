import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../feed/domain/post.dart';

/// Stories the signed-in person saved for later (`/api/app/saves`).
class SavesRepository {
  SavesRepository(this._api);

  final ApiClient _api;

  /// Most recent first; [page] counts from 1.
  Future<PostPage> list(int page) async => PostPage.fromJson(
    await _api.get('/api/app/saves', query: {'page': '$page'}, auth: true),
  );

  Future<Set<String>> ids() async {
    final data = await _api.get('/api/app/saves/ids', auth: true);
    return {if (data is List) ...data.map((id) => '$id')};
  }

  Future<void> save(String postId) =>
      _api.post('/api/app/saves', body: {'postId': postId});

  Future<void> unsave(String postId) => _api.delete('/api/app/saves/$postId');
}

final savesRepositoryProvider = Provider<SavesRepository>((ref) {
  return SavesRepository(ref.watch(apiClientProvider));
});

/// Ids of the signed-in person's saved stories, for the bookmark states.
class SavesController extends AsyncNotifier<Set<String>> {
  @override
  Future<Set<String>> build() async {
    if (ref.watch(currentUserProvider) == null) return const {};
    return ref.read(savesRepositoryProvider).ids();
  }

  bool isSaved(String postId) => state.value?.contains(postId) ?? false;

  /// Saves or unsaves at once, rolling back if the server refuses. Returns
  /// whether the story is now saved.
  Future<bool> toggle(String postId) async {
    final before = state.value ?? const <String>{};
    final save = !before.contains(postId);
    state = AsyncData(
      save ? {...before, postId} : ({...before}..remove(postId)),
    );
    try {
      final repo = ref.read(savesRepositoryProvider);
      await (save ? repo.save(postId) : repo.unsave(postId));
      return save;
    } catch (_) {
      state = AsyncData(before);
      rethrow;
    }
  }
}

final savesProvider = AsyncNotifierProvider<SavesController, Set<String>>(
  SavesController.new,
);
