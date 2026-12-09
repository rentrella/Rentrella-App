import 'package:dio/dio.dart';
import 'package:rentrella/core/network/api_exception.dart';
import 'package:rentrella/feature/my_page/data/models/profile_model.dart';

/// 내 정보 조회 인터페이스
abstract interface class ProfileRepository {
  Future<ProfileModel> fetchProfile();
}

class ApiProfileRepository implements ProfileRepository {
  ApiProfileRepository({required this._dio});

  final Dio _dio;

  @override
  Future<ProfileModel> fetchProfile() => guardApi(() async {
    final res = await _dio.get<Map<String, dynamic>>('/profile');
    return ProfileModel.fromJson(res.data!);
  });
}

class MockProfileRepository implements ProfileRepository {
  @override
  Future<ProfileModel> fetchProfile() async => ProfileModel(
    name: '홍길동',
    email: 's12345@gsm.hs.kr',
    grade: 2,
    classNumber: 1,
    number: 5,
    joinedAt: DateTime(2026, 9, 7),
  );
}
