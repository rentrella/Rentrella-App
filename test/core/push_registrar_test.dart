import 'package:flutter_test/flutter_test.dart';
import 'package:rentrella/core/network/api_client.dart';
import 'package:rentrella/core/network/token_storage.dart';
import 'package:rentrella/core/push/push_registrar.dart';

import '../helpers/fake_http_adapter.dart';

class _Source implements PushTokenSource {
  _Source(this.value);

  final String? value;

  @override
  Future<String?> token() async => value;

  @override
  Stream<String> get refreshes => const Stream.empty();
}

void main() {
  late FakeHttpAdapter adapter;

  PushRegistrar registrar(String? token) => PushRegistrar(
    dio: createApiClient(
      tokenStorage: MemoryTokenStorage(
        const AuthTokens(accessToken: 'a', refreshToken: 'r'),
      ),
      baseUrl: 'http://test',
      adapter: adapter,
    ),
    source: _Source(token),
  );

  setUp(() => adapter = FakeHttpAdapter());

  test('토큰을 등록하고 로그아웃 때 해제한다', () async {
    adapter
      ..on('POST /alarm/push-tokens', 204, {})
      ..on('DELETE /alarm/push-tokens', 204, {});
    final push = registrar('fcm');

    await push.register();
    await push.unregister();

    expect(adapter.requests.map((e) => e.method), ['POST', 'DELETE']);
    expect(adapter.bodyOf(adapter.requests.first), {'token': 'fcm'});
    expect(adapter.bodyOf(adapter.requests.last), {'token': 'fcm'});
  });

  test('푸시를 쓸 수 없으면 서버를 부르지 않는다', () async {
    final push = registrar(null);

    await push.register();
    await push.unregister();

    expect(adapter.requests, isEmpty);
  });
}
