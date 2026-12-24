import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rentrella/feature/loss_report/data/models/loss_report_model.dart';
import 'package:rentrella/core/enum/weather_status.dart';
import 'package:rentrella/core/network/api_client.dart';
import 'package:rentrella/core/network/api_exception.dart';
import 'package:rentrella/core/network/token_storage.dart';
import 'package:rentrella/feature/home/data/models/my_rental_model.dart';
import 'package:rentrella/feature/home/data/repositories/api_umbrella_repository.dart';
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

  test('내 문의는 답변과 함께 최신순으로 읽는다', () async {
    adapter.on('GET /inquiry/me', 200, [
      {
        'id': 1,
        'userId': 5,
        'content': '첫 문의',
        'createdAt': '2026-12-01T10:00:00',
        'completed': false,
      },
      {
        'id': 2,
        'userId': 5,
        'content': '두 번째 문의',
        'createdAt': '2026-12-02T10:00:00',
        'completed': true,
        'completedAt': '2026-12-02T12:00:00',
        'answer': '해결했어요.',
        'answeredAt': '2026-12-02T12:00:00',
      },
    ]);

    final items = await ApiInquiryRepository(dio: client()).fetchMine();

    expect(items.map((e) => e.id), [2, 1]);
    expect(items.first.completed, isTrue);
    expect(items.first.answer, '해결했어요.');
    expect(items.last.completed, isFalse);
    expect(items.last.hasAnswer, isFalse);
  });

  test('알림 하나만 읽음 처리한다', () async {
    adapter.on('PATCH /alarm/7/read', 204, null);

    await ApiNotificationRepository(dio: client()).read(7);

    expect(adapter.requests.single.path, '/alarm/7/read');
  });

  test('내 분실 신고는 상태와 메모를 최신순으로 읽는다', () async {
    adapter.on('GET /umbrella/loss-reports/me', 200, [
      {
        'id': 1,
        'deviceId': 3,
        'description': '첫 신고',
        'status': 'RESOLVED',
        'resolutionNote': '찾았어요.',
        'createdAt': '2026-12-01T10:00:00',
        'resolvedAt': '2026-12-02T10:00:00',
        'category': 'UMBRELLA',
      },
      {
        'id': 2,
        'deviceId': 4,
        'description': '두 번째 신고',
        'status': 'IN_PROGRESS',
        'createdAt': '2026-12-03T10:00:00',
        'category': 'KEY',
      },
    ]);

    final items = await ApiLossReportRepository(dio: client()).fetchMine();

    expect(items.map((e) => e.id), [2, 1]);
    expect(items.first.status, LossReportStatus.inProgress);
    expect(items.first.isKey, isTrue);
    expect(items.last.resolutionNote, '찾았어요.');
  });

  test('분실 신고는 대여 id와 분류를 보내고, 필수인 경위는 분류로 채운다', () async {
    adapter.on('POST /umbrella/loss-reports', 201, {'id': 1});

    await ApiLossReportRepository(
      dio: client(),
    ).submit(rentalId: 7, category: LossReportCategory.key);

    expect(adapter.bodyOf(adapter.requests.single), {
      'rentalId': 7,
      'category': 'KEY',
      'description': '열쇠 분실 신고',
    });
  });

  test('내 대여: 상태와 기한, 잠금을 읽는다', () async {
    adapter.on('GET /umbrella/me', 200, {
      'hasRental': true,
      'deviceId': 4,
      'status': 'OVERDUE',
      'rentedAt': '2026-12-01T09:00:00',
      'dueAt': '2026-12-08T09:00:00',
      'locked': false,
      'lockAvailableAt': null,
      'unavailableReason': null,
      'totalCount': 12,
      'availableCount': 9,
    });

    final me = await ApiUmbrellaRepository(dio: client()).fetchMyRental();

    expect(me.status, MyRentalStatus.overdue);
    expect(me.isOverdue, isTrue);
    expect(me.dueAt, DateTime.utc(2026, 12, 8, 9).toLocal());
    expect(me.availableCount, 9);
    expect(me.rentalId, isNull);
  });

  test('알림: 문의 답변 알림은 대상 문의 번호를 읽는다', () async {
    adapter.on('GET /alarm', 200, [
      {
        'id': 9,
        'type': 'INQUIRY_COMPLETED',
        'message': '답변이 달렸어요.',
        'createdAt': '2026-12-08T10:00:00',
        'read': false,
        'inquiryId': 4,
      },
    ]);
    final page = await ApiNotificationRepository(
      dio: client(),
    ).fetchNotifications(page: 1);
    final target = page.items.single.target!;
    expect(target.report, isFalse);
    expect(target.id, 4);
  });

  test('알림: 읽음 여부와 연체 정보를 읽고, 읽음·삭제를 서버에 보낸다', () async {
    adapter
      ..on('GET /alarm', 200, [
        {
          'id': 2,
          'type': 'OVERDUE',
          'message': '반납해 주세요.',
          'createdAt': '2026-12-08T10:00:00',
          'read': false,
          'deviceId': 3,
          'rentedAt': '2026-12-01T09:00:00',
          'dueAt': '2026-12-08T09:00:00',
        },
        {
          'id': 1,
          'type': 'RETURNED',
          'message': '반납했어요.',
          'createdAt': '2026-12-07T10:00:00',
          'read': true,
          'deviceId': 3,
          'rentedAt': '2026-12-01T09:00:00',
          'dueAt': '2026-12-08T09:00:00',
          'returnedAt': '2026-12-07T10:00:00',
        },
      ])
      ..on('PATCH /alarm/read', 204, null)
      ..on('DELETE /alarm/read', 204, null);
    final repository = ApiNotificationRepository(dio: client());

    final page = await repository.fetchNotifications(page: 1);
    expect(page.unread, 1);
    expect(page.items.first.title, '우산 #03');
    expect(page.items.first.date, DateTime.utc(2026, 12, 1, 9).toLocal());
    expect(page.items.first.overdue, isNotNull);
    expect(page.items.last.read, isTrue);

    await repository.readAll();
    await repository.deleteRead();
    expect(adapter.requests.map((e) => '${e.method} ${e.path}'), [
      'GET /alarm',
      'PATCH /alarm/read',
      'DELETE /alarm/read',
    ]);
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
