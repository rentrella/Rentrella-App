import 'package:rentrella/feature/home/data/models/my_rental_model.dart';
import 'package:rentrella/feature/home/data/models/umbrella_model.dart';

/// 우산 목록 조회 및 대여/반납 인터페이스
///
/// 실패 시 [ApiException]을 던진다. 구현체: [ApiUmbrellaRepository], [MockUmbrellaRepository]
abstract interface class UmbrellaRepository {
  /// 전체 칸 목록. [myRental]의 칸은 나의 대여로 표시한다.
  Future<List<UmbrellaModel>> fetchUmbrellas(MyRentalModel myRental);

  /// 내가 대여 중인 우산
  Future<MyRentalModel> fetchMyRental();

  /// 대여 후 변경된 우산을 반환한다.
  Future<UmbrellaModel> borrow(int id);

  /// 반납 후 변경된 우산을 반환한다.
  Future<UmbrellaModel> returnUmbrella(int id);

  /// 대여 중인 우산을 잠그거나([locked] true) 잠금을 푼 뒤, 바뀐 내 대여 현황을 반환한다.
  Future<MyRentalModel> setLocked(int id, {required bool locked});
}
