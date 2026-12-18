import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rentrella/core/widgets/app_toast.dart';
import 'package:rentrella/feature/home/bloc/home_bloc.dart';
import 'package:rentrella/feature/home/data/home_preloader.dart';

/// `/main` 화면들이 함께 쓰는 [HomeBloc]. 화면을 옮겨도 마지막으로 불러온 상태가 남고,
/// 로그인 화면으로 나가면 함께 버려진다. 조회는 각 화면이 [HomeStarted]로 요청한다.
class HomeScope extends StatelessWidget {
  const HomeScope({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => HomeBloc(
        umbrellaRepository: context.read(),
        weatherRepository: context.read(),
        preloaded: context.read<HomePreloader>().take(),
      ),
      // 화면마다 따로 들으면 같은 토스트가 겹쳐 뜨므로 여기서 한 번만 듣는다.
      child: BlocListener<HomeBloc, HomeState>(
        listenWhen: (prev, curr) =>
            (curr.errorMessage != null &&
                prev.errorMessage != curr.errorMessage) ||
            (curr.notice != null && prev.notice != curr.notice),
        listener: (context, state) => state.errorMessage != null
            ? AppToast.show(
                context,
                state.errorMessage!,
                type: AppToastType.error,
              )
            : AppToast.show(context, state.notice!, type: AppToastType.success),
        child: child,
      ),
    );
  }
}
