import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:refetch/core/network/api_client.dart';
import 'package:refetch/core/network/api_exception.dart';
import 'package:refetch/features/auth/domain/app_user.dart';
import 'package:refetch/features/auth/presentation/auth_controller.dart';
import 'package:refetch/features/channels/data/joined_channels.dart';

class _MockApi extends Mock implements ApiClient {}

void main() {
  late _MockApi api;
  late ProviderContainer container;

  setUp(() {
    api = _MockApi();
    container = ProviderContainer(
      overrides: [
        apiClientProvider.overrideWithValue(api),
        currentUserProvider.overrideWithValue(
          const AppUser(id: 'u1', name: 'Jane', email: 'j@example.com'),
        ),
      ],
    );
    addTearDown(container.dispose);
  });

  test('reads joined ids, then joins and leaves at once', () async {
    when(
      () => api.get('/api/app/channels/joined', auth: true),
    ).thenAnswer((_) async => ['rust']);
    when(
      () => api.post('/api/app/channels/go/join'),
    ).thenAnswer((_) async => null);
    when(
      () => api.delete('/api/app/channels/rust/join'),
    ).thenAnswer((_) async => null);

    expect(await container.read(joinedChannelsProvider.future), {'rust'});
    final channels = container.read(joinedChannelsProvider.notifier);

    expect(await channels.toggle('go'), isTrue);
    expect(await channels.toggle('rust'), isFalse);
    expect(container.read(joinedChannelsProvider).value, {'go'});
    verify(() => api.post('/api/app/channels/go/join'));
    verify(() => api.delete('/api/app/channels/rust/join'));
  });

  test('rolls back a refused join', () async {
    when(
      () => api.get('/api/app/channels/joined', auth: true),
    ).thenAnswer((_) async => <String>[]);
    when(
      () => api.post('/api/app/channels/go/join'),
    ).thenThrow(const ApiException(429, 'Slow down.'));
    await container.read(joinedChannelsProvider.future);

    await expectLater(
      container.read(joinedChannelsProvider.notifier).toggle('go'),
      throwsA(isA<ApiException>()),
    );
    expect(container.read(joinedChannelsProvider).value, isEmpty);
  });
}
