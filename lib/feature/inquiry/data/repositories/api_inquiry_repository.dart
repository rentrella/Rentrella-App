import 'package:dio/dio.dart';
import 'package:rentrella/core/network/api_exception.dart';
import 'package:rentrella/feature/inquiry/data/models/inquiry_model.dart';
import 'package:rentrella/feature/inquiry/data/repositories/inquiry_repository.dart';

/// `POST /inquiry`, `GET /inquiry/me`
class ApiInquiryRepository implements InquiryRepository {
  ApiInquiryRepository({required this._dio});

  final Dio _dio;

  @override
  Future<void> submit({required String content}) =>
      guardApi(() => _dio.post('/inquiry', data: {'content': content}));

  @override
  Future<List<InquiryModel>> fetchMine() => guardApi(() async {
    final res = await _dio.get<List<dynamic>>('/inquiry/me');
    final items = [
      for (final json in res.data!.cast<Map<String, dynamic>>())
        InquiryModel.fromJson(json),
    ];
    return items..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  });
}
