import 'package:rentrella/core/network/api_exception.dart';
import 'package:rentrella/feature/home/data/models/my_rental_model.dart';
import 'package:rentrella/feature/home/data/models/umbrella_model.dart';
import 'package:rentrella/feature/home/data/models/weather_model.dart';
import 'package:rentrella/feature/home/data/repositories/umbrella_repository.dart';
import 'package:rentrella/feature/home/data/repositories/weather_repository.dart';

/// 홈을 한 번 그리는 데 필요한 서버 데이터
typedef HomeSnapshot = ({
  WeatherModel? weather,
  MyRentalModel myRental,
  List<UmbrellaModel> umbrellas,
});

/// 날씨는 외부 서비스라 실패해도 우산 목록은 돌려준다.
Future<HomeSnapshot> fetchHomeSnapshot(
  UmbrellaRepository umbrellaRepository,
  WeatherRepository weatherRepository,
) async {
  // 날씨는 우산 조회와 함께 시작한다.
  final weather = () async {
    try {
      return await weatherRepository.fetchWeather();
    } on ApiException {
      return null;
    }
  }();
  final myRental = await umbrellaRepository.fetchMyRental();
  final umbrellas = await umbrellaRepository.fetchUmbrellas(myRental);
  return (weather: await weather, myRental: myRental, umbrellas: umbrellas);
}

/// 홈으로 넘어가기 전(스플래시·로그인)에 홈 데이터를 미리 받아 둔다.
class HomePreloader {
  HomePreloader({
    required this._umbrellaRepository,
    required this._weatherRepository,
  });

  final UmbrellaRepository _umbrellaRepository;
  final WeatherRepository _weatherRepository;

  /// 화면 이동을 붙잡아 두는 최대 시간
  static const maxWait = Duration(seconds: 3);

  HomeSnapshot? _snapshot;
  int _latest = 0;

  /// 실패하거나 [maxWait]를 넘기면 그냥 끝난다. 그때는 홈이 직접 불러온다.
  Future<void> load() {
    // 이전 계정의 값이 남지 않게 먼저 비운다.
    _snapshot = null;
    return _load(++_latest).timeout(maxWait, onTimeout: () {});
  }

  Future<void> _load(int id) async {
    try {
      final result = await fetchHomeSnapshot(
        _umbrellaRepository,
        _weatherRepository,
      );
      if (id == _latest) _snapshot = result;
    } catch (_) {
      // 미리 받기는 실패해도 된다. 에러 안내는 홈의 조회가 한다.
    }
  }

  /// 받아 둔 값을 한 번만 꺼낸다.
  HomeSnapshot? take() {
    final result = _snapshot;
    _snapshot = null;
    return result;
  }
}
