import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:refetch/core/network/api_client.dart';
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
}
