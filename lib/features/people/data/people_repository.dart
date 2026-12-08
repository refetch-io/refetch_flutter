import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../domain/person.dart';

/// Profiles, follows and verified badges through the app API.
class PeopleRepository {
  PeopleRepository(this._api);

  final ApiClient _api;

  Future<Map<String, Verification>> verified() async =>
      parseVerified(await _api.get('/api/app/verified'));
}

final peopleRepositoryProvider = Provider<PeopleRepository>((ref) {
  return PeopleRepository(ref.watch(apiClientProvider));
});

/// Everyone verified, loaded once per session.
final verifiedPeopleProvider = FutureProvider<Map<String, Verification>>((ref) {
  return ref.watch(peopleRepositoryProvider).verified();
});
