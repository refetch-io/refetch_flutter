import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/network/api_client.dart';
import '../../auth/presentation/auth_controller.dart';
import '../domain/mute.dart';

/// Mutes and reports through the app API (`/api/app/mutes`,
/// `/api/app/reports`).
class ModerationRepository {
  ModerationRepository(this._api);

  final ApiClient _api;

  Future<List<Mute>> mutes() async {
    final data = await _api.get('/api/app/mutes', auth: true);
    return [
      if (data is List)
        for (final item in data) ?Mute.fromJson(item),
    ];
  }

  /// Returns the mute as stored (normalized by the server).
  Future<Mute> setMuted(String kind, String value, bool muted) async {
    final data = await _api.post(
      '/api/app/mutes',
      body: {'kind': kind, 'value': value, 'muted': muted},
    );
    return Mute.fromJson(data) ?? Mute(kind: kind, value: value);
  }

  Future<void> report({
    required String resourceType,
    required String resourceId,
    required String reason,
  }) => _api.post(
    '/api/app/reports',
    body: {
      'resourceType': resourceType,
      'resourceId': resourceId,
      'reason': reason,
    },
  );
}

final moderationRepositoryProvider = Provider<ModerationRepository>((ref) {
  return ModerationRepository(ref.watch(apiClientProvider));
});

/// Muted authors, on this device.
class MutedAuthorStore {
  static const _key = 'muted_authors';

  Future<List<MutedAuthor>> read() async {
    final prefs = await SharedPreferences.getInstance();
    try {
      final list = jsonDecode(prefs.getString(_key) ?? '[]') as List;
      return [
        for (final item in list)
          if (item is Map<String, dynamic>) MutedAuthor.fromJson(item),
      ];
    } catch (_) {
      return const [];
    }
  }

  Future<void> write(List<MutedAuthor> authors) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode([for (final author in authors) author.toJson()]),
    );
  }
}

final mutedAuthorStoreProvider = Provider<MutedAuthorStore>(
  (ref) => MutedAuthorStore(),
);

/// Everything muted: refetch.io's mutes when signed in, and this device's
/// muted authors.
class MutesController extends AsyncNotifier<MuteSet> {
  @override
  Future<MuteSet> build() async {
    final signedIn = ref.watch(currentUserProvider) != null;
    final authors = await ref.read(mutedAuthorStoreProvider).read();
    var mutes = const <Mute>[];
    if (signedIn) {
      try {
        mutes = await ref.read(moderationRepositoryProvider).mutes();
      } catch (_) {
        // Author mutes still apply.
      }
    }
    return MuteSet(mutes: mutes, authors: authors);
  }

  MuteSet get _current => state.value ?? const MuteSet();

  Future<void> setAuthorMuted(MutedAuthor author, bool muted) async {
    final authors = [
      if (muted) author,
      for (final a in _current.authors)
        if (a.id != author.id) a,
    ];
    state = AsyncData(_current.copyWith(authors: authors));
    await ref.read(mutedAuthorStoreProvider).write(authors);
  }

  /// Mutes or unmutes at once, rolling back if the server refuses.
  Future<void> setMuted(String kind, String value, bool muted) async {
    final before = _current;
    List<Mute> without(Mute mute) => [
      for (final m in before.mutes)
        if (!m.same(mute.kind, mute.value)) m,
    ];
    final guess = Mute(kind: kind, value: value);
    state = AsyncData(
      before.copyWith(mutes: [if (muted) guess, ...without(guess)]),
    );
    try {
      final saved = await ref
          .read(moderationRepositoryProvider)
          .setMuted(kind, value, muted);
      state = AsyncData(
        before.copyWith(mutes: [if (muted) saved, ...without(saved)]),
      );
    } catch (_) {
      state = AsyncData(before);
      rethrow;
    }
  }
}

final mutesProvider = AsyncNotifierProvider<MutesController, MuteSet>(
  MutesController.new,
);
