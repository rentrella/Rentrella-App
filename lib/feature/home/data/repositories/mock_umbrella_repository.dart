import 'package:rentrella/core/enum/umbrella_status.dart';
import 'package:rentrella/feature/home/data/models/my_rental_model.dart';
import 'package:rentrella/feature/home/data/models/umbrella_model.dart';
import 'package:rentrella/feature/home/data/repositories/umbrella_repository.dart';

/// 서버 없이 사용하는 목 구현체 — 상태별 우산 1개씩, 메모리에서만 변경된다.
class MockUmbrellaRepository implements UmbrellaRepository {
  final Map<int, UmbrellaModel> _items = {
    for (final (i, status) in UmbrellaStatus.values.indexed)
      i + 1: UmbrellaModel(id: i + 1, status: status, user: '{{user}}'),
  };

  /// 내가 대여 중인 우산의 잠금 상태 (대여하면 잠긴 채로 시작)
  bool _locked = true;

  @override
  Future<List<UmbrellaModel>> fetchUmbrellas(MyRentalModel myRental) async =>
      _items.values.toList();

  @override
  Future<MyRentalModel> fetchMyRental() async {
    final mine = _items.values.where(
      (e) =>
          e.status == UmbrellaStatus.rentingByMe ||
          e.status == UmbrellaStatus.overdueByMe,
    );
    if (mine.isEmpty) return MyRentalModel.none;

    final overdue = mine.first.status == UmbrellaStatus.overdueByMe;
    final rentedAt = DateTime.now().subtract(
      overdue
          ? const Duration(days: 8, hours: 3)
          : const Duration(days: 1, hours: 2),
    );
    return MyRentalModel(
      hasRental: true,
      deviceId: mine.first.id,
      rentalId: mine.first.id,
      status: overdue ? MyRentalStatus.overdue : MyRentalStatus.renting,
      rentedAt: rentedAt,
      dueAt: rentedAt.add(const Duration(days: 7)),
      locked: _locked,
    );
  }

  @override
  Future<UmbrellaModel> borrow(int id) async {
    _locked = true;
    return _items[id] = _items[id]!.copyWith(
      status: UmbrellaStatus.rentingByMe,
    );
  }

  @override
  Future<UmbrellaModel> returnUmbrella(int id) async =>
      _items[id] = _items[id]!.copyWith(status: UmbrellaStatus.ready);

  @override
  Future<MyRentalModel> setLocked(int id, {required bool locked}) {
    _locked = locked;
    return fetchMyRental();
  }
}
