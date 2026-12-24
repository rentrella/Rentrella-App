import 'package:equatable/equatable.dart';
import 'package:rentrella/core/enum/weather_status.dart';

class WeatherModel extends Equatable {
  const WeatherModel({
    required this.status,
    required this.temperature,
    this.precipitation = 0,
  });

  final WeatherStatus status;

  /// 섭씨 온도
  final double temperature;

  /// 강수량(mm). 눈은 단위가 서버에서 확정되지 않음
  final double precipitation;

  @override
  List<Object?> get props => [status, temperature, precipitation];
}
