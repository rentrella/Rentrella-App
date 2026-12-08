import 'package:flutter/material.dart';
import 'package:rentrella/core/theme/color/app_colors.dart';

class BaseScaffold extends StatelessWidget {
  const BaseScaffold({
    super.key,
    required this.body,
    this.appBar,
    this.bottomNavigationBar,
    this.backgroundColor,
  });

  final Widget body;
  final Widget? appBar;
  final Widget? bottomNavigationBar;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        resizeToAvoidBottomInset: false,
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
