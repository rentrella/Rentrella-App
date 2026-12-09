import 'package:dio/dio.dart';
import 'package:rentrella/core/network/api_exception.dart';
import 'package:rentrella/feature/loss_report/data/repositories/loss_report_repository.dart';

/// `POST /umbrella/loss-reports` (서버 명세서에는 아직 없고 백엔드 코드에만 있다)
class ApiLossReportRepository implements LossReportRepository {
  ApiLossReportRepository({required this._dio});

  final Dio _dio;

  @override
  Future<void> submit({required int rentalId, required String description}) =>
      guardApi(
        () => _dio.post(
          '/umbrella/loss-reports',
          data: {'rentalId': rentalId, 'description': description},
        ),
      );
}
