import 'dart:async';

import 'package:flutter/material.dart';
import 'package:rentrella/core/config/app_policy.dart';

/// 대여 직후 보관함이 자동으로 잠길 때까지 남은 초를 1초마다 알려준다.
///
/// 잠김은 서버와 기기가 처리하고, 앱은 [rentedAt]으로 남은 시간을 짐작해 보여주기만 한다.
/// 남은 시간이 없거나 [rentedAt]을 모르면 [builder]에 null을 넘긴다.
class ClosingCountdown extends StatefulWidget {
  const ClosingCountdown({
    super.key,
    required this.rentedAt,
    required this.builder,
  });

  final DateTime? rentedAt;
  final Widget Function(BuildContext context, int? secondsLeft) builder;

  static int? secondsLeft(DateTime? rentedAt, DateTime now) {
    if (rentedAt == null) return null;
    final left = rentedAt.add(AppPolicy.autoLockDelay).difference(now);
    if (left <= Duration.zero) return null;
    final seconds = (left.inMilliseconds / 1000).ceil();
    return seconds.clamp(1, AppPolicy.autoLockDelay.inSeconds);
  }

  @override
  State<ClosingCountdown> createState() => _ClosingCountdownState();
}

class _ClosingCountdownState extends State<ClosingCountdown> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void didUpdateWidget(ClosingCountdown oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.rentedAt != widget.rentedAt) _start();
  }

  void _start() {
    _timer?.cancel();
    if (ClosingCountdown.secondsLeft(widget.rentedAt, DateTime.now()) == null) {
      return;
    }
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {});
      if (ClosingCountdown.secondsLeft(widget.rentedAt, DateTime.now()) ==
          null) {
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(
    context,
    ClosingCountdown.secondsLeft(widget.rentedAt, DateTime.now()),
  );
}
