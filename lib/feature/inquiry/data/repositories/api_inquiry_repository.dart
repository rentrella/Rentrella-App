import 'package:dio/dio.dart';
import 'package:rentrella/core/network/api_exception.dart';
import 'package:rentrella/feature/inquiry/data/repositories/inquiry_repository.dart';

/// `POST /inquiry`
class ApiInquiryRepository implements InquiryRepository {
  ApiInquiryRepository({required this._dio});

  final Dio _dio;

  @override
  Future<void> submit({required String content}) =>
      guardApi(() => _dio.post('/inquiry', data: {'content': content}));
}
