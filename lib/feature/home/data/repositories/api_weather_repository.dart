import 'package:dio/dio.dart';
import 'package:rentrella/core/enum/weather_status.dart';
import 'package:rentrella/core/network/api_exception.dart';
import 'package:rentrella/feature/home/data/models/weather_model.dart';
import 'package:rentrella/feature/home/data/repositories/weather_repository.dart';

/// `GET /weather` — Open-Meteo의 현재 날씨를 그대로 내려준다.
class ApiWeatherRepository implements WeatherRepository {
  ApiWeatherRepository({required this._dio});

  final Dio _dio;

  @override
  Future<WeatherModel> fetchWeather() => guardApi(() async {
    final res = await _dio.get<Map<String, dynamic>>('/weather');
    return WeatherModel(
      status: statusOf((res.data!['weather_code'] as num).toInt()),
      temperature: (res.data!['temperature_2m'] as num).toDouble(),
      precipitation: (res.data!['precipitation'] as num?)?.toDouble() ?? 0,
    );
  });

  /// WMO 날씨 코드 → 화면의 4가지 날씨
  static WeatherStatus statusOf(int code) => switch (code) {
    0 || 1 => WeatherStatus.sunny,
    >= 71 && <= 77 || 85 || 86 => WeatherStatus.snowy,
    >= 51 && <= 67 || >= 80 && <= 82 || >= 95 => WeatherStatus.rainy,
    _ => WeatherStatus.cloudy,
  };
}
