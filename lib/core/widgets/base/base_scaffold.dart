import 'package:flutter/material.dart';
import 'package:rentrella/core/theme/color/app_colors.dart';

class BaseScaffold extends StatelessWidget {
  const BaseScaffold({
    super.key,
    required this.body,
    this.appBar,
    this.bottomNavigationBar,
    this.backgroundColor,
    this.resizeForKeyboard = false,
  });

  final Widget body;
  final Widget? appBar;
  final Widget? bottomNavigationBar;
  final Color? backgroundColor;

  /// true면 키보드가 올라올 때 본문 높이를 줄여 입력 칸과 버튼이 키보드 위로 올라오게 한다.
  final bool resizeForKeyboard;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        resizeToAvoidBottomInset: resizeForKeyboard,
        backgroundColor: backgroundColor ?? AppColors.bg_1,
        // 앱바 그림자가 본문 위에 그려지도록 본문을 먼저 그린다.
        body: Column(
          verticalDirection: VerticalDirection.up,
          children: [
            Expanded(child: body),
            ?appBar,
          ],
        ),
        bottomNavigationBar: bottomNavigationBar,
      ),
    );
  }
}
