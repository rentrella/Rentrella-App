import 'package:dio/dio.dart';
import 'package:rentrella/core/enum/umbrella_status.dart';
import 'package:rentrella/core/network/api_exception.dart';
import 'package:rentrella/feature/home/data/models/my_rental_model.dart';
import 'package:rentrella/feature/home/data/models/umbrella_model.dart';
import 'package:rentrella/feature/home/data/repositories/umbrella_repository.dart';

/// rentrella/backend `/umbrella/*` 연동 구현체
class ApiUmbrellaRepository implements UmbrellaRepository {
  ApiUmbrellaRepository({required this._dio});

  final Dio _dio;

  /// 칸별 상태(`GET /umbrella/slots`)에 내 대여 칸을 겹쳐 보여준다.
  /// 서버는 칸별 대여자 이름을 주지 않는다.
  @override
  Future<List<UmbrellaModel>> fetchUmbrellas(MyRentalModel myRental) =>
      guardApi(() async {
        final res = await _dio.get<List<dynamic>>('/umbrella/slots');
        return [
          for (final slot in res.data!.cast<Map<String, dynamic>>())
            _slot(slot, myRental),
        ];
      });

  static UmbrellaModel _slot(
    Map<String, dynamic> json,
    MyRentalModel myRental,
  ) {
    final id = (json['deviceId'] as num).toInt();
    final rental = json['rentalStatus'];
    final overdue = rental == 'OVERDUE';

    if (id == myRental.deviceId || rental == 'RENTED_BY_ME') {
      return UmbrellaModel(
        id: id,
        status: overdue || (id == myRental.deviceId && myRental.isOverdue)
            ? UmbrellaStatus.overdueByMe
            : UmbrellaStatus.rentingByMe,
      );
    }
    return switch (json['status']) {
      'AVAILABLE' => UmbrellaModel(id: id, status: UmbrellaStatus.ready),
      'RENTED' => UmbrellaModel(
        id: id,
        status: overdue ? UmbrellaStatus.overdue : UmbrellaStatus.rented,
      ),
      _ => UmbrellaModel(
        id: id,
        status: json['lockReason'] == 'BROKEN'
            ? UmbrellaStatus.broken
            : UmbrellaStatus.unavailable,
        message: json['message'] as String?,
      ),
    };
  }

  @override
  Future<MyRentalModel> fetchMyRental() => guardApi(() async {
    final res = await _dio.get<Map<String, dynamic>>('/umbrella/me');
    return MyRentalModel.fromJson(res.data!);
  });

  @override
  Future<UmbrellaModel> borrow(int id) async {
    await _command('/umbrella/Rental', id);
    return UmbrellaModel(id: id, status: UmbrellaStatus.rentingByMe);
  }

  @override
  Future<UmbrellaModel> returnUmbrella(int id) async {
    await _command('/umbrella/return', id);
    return UmbrellaModel(id: id, status: UmbrellaStatus.ready);
  }

  // TODO 서버에 잠금요청·잠금해제 API가 생기면 연결한다.
  @override
  Future<MyRentalModel> setLocked(int id, {required bool locked}) =>
      throw const ApiException('우산 잠금 기능은 아직 준비 중이에요.');

  /// 대여·반납 명령 — 응답 `{status, msg}`의 status가 success가 아니면 실패
  Future<void> _command(String path, int deviceId) => guardApi(() async {
    final res = await _dio.post<Map<String, dynamic>>(
      path,
      data: {'deviceId': deviceId},
    );
    final body = res.data ?? const {};
    if (body['status'] != 'success') {
      throw ApiException(
        body['msg'] as String? ?? '요청을 처리하지 못했어요.',
        statusCode: res.statusCode,
      );
    }
  });
}
