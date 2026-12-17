import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rentrella/core/enum/weather_status.dart';
import 'package:rentrella/core/network/api_client.dart';
import 'package:rentrella/core/network/api_exception.dart';
import 'package:rentrella/core/network/token_storage.dart';
import 'package:rentrella/feature/home/data/repositories/api_weather_repository.dart';
import 'package:rentrella/feature/inquiry/data/repositories/api_inquiry_repository.dart';
import 'package:rentrella/feature/loss_report/data/repositories/api_loss_report_repository.dart';
import 'package:rentrella/feature/my_page/data/repositories/api_notification_repository.dart';

import '../helpers/fake_http_adapter.dart';

void main() {
  late FakeHttpAdapter adapter;

  setUp(() {
    adapter = FakeHttpAdapter();
    FlutterSecureStorage.setMockInitialValues({});
  });

  client() => createApiClient(
    tokenStorage: MemoryTokenStorage(),
    baseUrl: 'http://test',
    adapter: adapter,
  );

  test('날씨 코드와 기온을 읽는다', () async {
    adapter.on('GET /weather', 200, {'temperature_2m': 5, 'weather_code': 73});

    final weather = await ApiWeatherRepository(dio: client()).fetchWeather();

    expect(weather.status, WeatherStatus.snowy);
    expect(weather.temperature, 5);
  });

  test('문의는 내용만 보낸다', () async {
    adapter.on('POST /inquiry', 200, {'id': 1, 'status': 'pending'});

    await ApiInquiryRepository(dio: client()).submit(content: '도와주세요');

    expect(adapter.bodyOf(adapter.requests.single), {'content': '도와주세요'});
  });

  test('분실 신고는 대여 id와 경위를 보낸다', () async {
    adapter.on('POST /umbrella/loss-reports', 201, {'id': 1});

    await ApiLossReportRepository(
      dio: client(),
    ).submit(rentalId: 7, description: '버스에 두고 내렸어요');

    expect(adapter.bodyOf(adapter.requests.single), {
      'rentalId': 7,
      'description': '버스에 두고 내렸어요',
    });
  });

  test('알림: 모두 읽음 처리 후 읽은 알림을 지운다', () async {
    adapter.on('GET /alarm', 200, [
      {
        'id': 1,
        'type': 'OVERDUE',
        'message': '반납해 주세요.',
        'createdAt': '2026-12-08T10:00:00',
      },
    ]);
    final repository = ApiNotificationRepository(dio: client());

    expect((await repository.fetchNotifications(page: 1)).unread, 1);
    await repository.readAll();
    expect((await repository.fetchNotifications(page: 1)).unread, 0);
    await repository.deleteRead();
    expect((await repository.fetchNotifications(page: 1)).total, 0);
  });

  test('영어 인증 오류는 한국어로 보여준다', () async {
    adapter.on(
      'POST /auth/login',
      401,
      errorBody(401, 'Invalid email or password.'),
    );

    await expectLater(
      guardApi(() => client().post('/auth/login')),
      throwsA(
        isA<ApiException>().having(
          (e) => e.message,
          'message',
          '이메일 또는 비밀번호가 맞지 않아요.',
        ),
      ),
    );
  });
}
