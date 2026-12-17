import 'package:dio/dio.dart';
import 'package:rentrella/core/network/api_exception.dart';
import 'package:rentrella/feature/inquiry/data/repositories/inquiry_repository.dart';
import 'package:rentrella/feature/inquiry/inquiry_type.dart';

/// `POST /inquiry` — 서버에 문의 유형 필드가 없어 내용 앞에 붙여 보낸다.
class ApiInquiryRepository implements InquiryRepository {
  ApiInquiryRepository({required this._dio});

  final Dio _dio;

  @override
  Future<void> submit({required InquiryType type, required String content}) =>
      guardApi(
        () => _dio.post(
          '/inquiry',
          data: {'content': '[${type.label}] $content'},
        ),
      );
}
