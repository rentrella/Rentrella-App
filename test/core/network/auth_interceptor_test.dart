import 'package:flutter_test/flutter_test.dart';
import 'package:rentrella/core/network/api_client.dart';
import 'package:rentrella/core/network/api_exception.dart';
import 'package:rentrella/core/network/token_storage.dart';
import 'package:rentrella/feature/auth/core/data/repositories/api_auth_repository.dart';
import 'package:rentrella/feature/home/data/repositories/api_umbrella_repository.dart';

import '../../helpers/fake_http_adapter.dart';

void main() {
  const oldTokens = AuthTokens(accessToken: 'old', refreshToken: 'refresh');
  const reissued = {
    'tokenType': 'Bearer',
    'accessToken': 'new',
    'refreshToken': 'refresh2',
    'expiresIn': 3600,
  };

  late FakeHttpAdapter adapter;
  late MemoryTokenStorage storage;
  late int expiredCount;
  late ApiUmbrellaRepository repository;

  setUp(() {
    adapter = FakeHttpAdapter();
    storage = MemoryTokenStorage(oldTokens);
    expiredCount = 0;
    repository = ApiUmbrellaRepository(
      dio: createApiClient(
        tokenStorage: storage,
        baseUrl: 'http://test',
        adapter: adapter,
        onSessionExpired: () => expiredCount++,
      ),
    );
  });

  test('저장된 access token을 Authorization 헤더로 보낸다', () async {
    adapter.on('GET /umbrella/me', 200, {'hasRental': false, 'deviceId': null});

    await repository.fetchMyRental();

    expect(adapter.requests.single.headers['Authorization'], 'Bearer old');
  });

  test('401이면 /auth/reissue로 재발급 후 새 토큰으로 재시도한다', () async {
    adapter
      ..on(
        'GET /umbrella/me',
        401,
        errorBody(401, 'Authentication is required.'),
      )
      ..on('GET /umbrella/me', 200, {'hasRental': true, 'deviceId': 3})
      ..on('POST /auth/reissue', 200, reissued);

    expect((await repository.fetchMyRental()).deviceId, 3);

    final reissue = adapter.requests[1];
    expect(reissue.path, '/auth/reissue');
    expect(adapter.bodyOf(reissue), {'refreshToken': 'refresh'});
    expect(adapter.requests[2].headers['Authorization'], 'Bearer new');
    expect(
      await storage.read(),
      const AuthTokens(accessToken: 'new', refreshToken: 'refresh2'),
    );
    expect(expiredCount, 0);
  });

  test('재발급도 실패하면 토큰을 지우고 세션 만료를 알린다', () async {
    adapter
      ..on(
        'GET /umbrella/me',
        401,
        errorBody(401, 'Authentication is required.'),
      )
      ..on('POST /auth/reissue', 401, errorBody(401, 'Invalid refresh token.'));

    await expectLater(
      repository.fetchMyRental(),
      throwsA(
        isA<ApiException>()
            .having((e) => e.statusCode, 'statusCode', 401)
            .having((e) => e.message, 'message', 'Authentication is required.'),
      ),
    );
    expect(await storage.read(), isNull);
    expect(expiredCount, 1);
  });

  group('회원 탈퇴(DELETE /auth/account)', () {
    late ApiAuthRepository auth;

    setUp(() {
      auth = ApiAuthRepository(
        dio: createApiClient(
          tokenStorage: storage,
          baseUrl: 'http://test',
          adapter: adapter,
          onSessionExpired: () => expiredCount++,
        ),
        tokenStorage: storage,
      );
    });

    test('/auth/* 이지만 access token을 붙이고 비밀번호를 보낸다', () async {
      adapter.on('DELETE /auth/account', 204);

      await auth.withdraw(password: 'pw1234');

      final request = adapter.requests.single;
      expect(request.headers['Authorization'], 'Bearer old');
      expect(adapter.bodyOf(request), {'password': 'pw1234'});
      expect(await storage.read(), isNull);
    });

    test('비밀번호가 틀린 401은 로그아웃시키지 않고 메시지만 던진다', () async {
      adapter.on(
        'DELETE /auth/account',
        401,
        errorBody(401, 'Invalid password.'),
      );

      await expectLater(
        auth.withdraw(password: 'wrong'),
        throwsA(
          isA<ApiException>().having(
            (e) => e.message,
            'message',
            '비밀번호가 맞지 않아요.',
          ),
        ),
      );
      expect(adapter.requests, hasLength(1));
      expect(await storage.read(), oldTokens);
      expect(expiredCount, 0);
    });

    test('대여·연체 중 409는 한국어 안내를 던지고 토큰을 남긴다', () async {
      adapter.on(
        'DELETE /auth/account',
        409,
        errorBody(409, 'Return your umbrella before withdrawing.'),
      );

      await expectLater(
        auth.withdraw(password: 'pw1234'),
        throwsA(
          isA<ApiException>().having(
            (e) => e.message,
            'message',
            contains('먼저 반납'),
          ),
        ),
      );
      expect(await storage.read(), oldTokens);
    });
  });
}
