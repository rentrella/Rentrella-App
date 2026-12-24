import 'dart:async';

import 'package:flutter/material.dart';
import 'package:rentrella/core/config/app_policy.dart';
import 'package:rentrella/core/theme/color/app_colors.dart';
import 'package:rentrella/core/theme/font/app_text_style.dart';

/// 인증번호 남은 시간 (mm:ss). 0이 되면 "만료"로 바뀐다.
/// 다시 받으면 key가 바뀌어 처음부터 센다.
class CodeCountdown extends StatefulWidget {
  const CodeCountdown({super.key});

  @override
  State<CodeCountdown> createState() => _CodeCountdownState();
}

class _CodeCountdownState extends State<CodeCountdown> {
  late int _remaining = AppPolicy.verificationCodeLifetime.inSeconds;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remaining <= 1) timer.cancel();
      setState(() => _remaining -= 1);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final style = AppTextStyle.label.copyWith(color: AppColors.danger);
    if (_remaining <= 0) {
      return Text('만료', semanticsLabel: '인증번호가 만료됐어요', style: style);
    }
    final minutes = (_remaining ~/ 60).toString().padLeft(2, '0');
    final seconds = (_remaining % 60).toString().padLeft(2, '0');
    return Text(
      '$minutes:$seconds',
      semanticsLabel: '남은 시간 $minutes분 $seconds초',
      style: style,
    );
  }
}
