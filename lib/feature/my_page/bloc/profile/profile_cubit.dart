import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rentrella/core/network/api_exception.dart';
import 'package:rentrella/feature/my_page/data/models/profile_model.dart';
import 'package:rentrella/feature/my_page/data/repositories/profile_repository.dart';

/// 내 정보. 마지막으로 받은 값을 들고 있고 [load]로 새로 받는다. 아직 없으면 null.
class ProfileCubit extends Cubit<ProfileModel?> {
  ProfileCubit({required this._profileRepository}) : super(null);

  final ProfileRepository _profileRepository;

  Future<void> load() async {
    try {
      final profile = await _profileRepository.fetchProfile();
      if (!isClosed) emit(profile);
    } on ApiException {
      // 실패하면 가진 값을 그대로 둔다.
    }
  }
}
