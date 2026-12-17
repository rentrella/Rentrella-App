import 'package:dio/dio.dart';
import 'package:rentrella/core/network/api_exception.dart';
import 'package:rentrella/feature/loss_report/data/models/loss_report_model.dart';
import 'package:rentrella/feature/loss_report/data/repositories/loss_report_repository.dart';

/// `POST /umbrella/loss-reports`, `GET /umbrella/loss-reports/me` 연동 구현체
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

  @override
  Future<List<LossReportModel>> fetchMine() => guardApi(() async {
    final res = await _dio.get<List<dynamic>>('/umbrella/loss-reports/me');
    return [
      for (final json in res.data!.cast<Map<String, dynamic>>())
        LossReportModel.fromJson(json),
    ]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  });
}
