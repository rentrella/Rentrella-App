import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

/// 대여·반납 뒤 보관함이 열리고 자동으로 닫히는 동안의 단계
enum ClosingPhase {
  /// 해당 없음. 평소 버튼을 보여준다.
  idle,

  /// 요청은 보냈지만 서버가 아직 닫는 시각을 주지 않았다. (기기가 칸을 여는 중)
  opening,

  /// 서버가 알려준 시각까지 남은 초를 센다.
  counting,

  /// 닫는 시각이 지났지만 서버가 아직 닫히는 중이라고 한다.
  closing;

  /// 버튼에 쓸 문구. [short]는 우산 카드처럼 좁은 곳에서 쓴다.
  String label(int? seconds, {bool short = false}) => switch (this) {
    opening => '보관함을 여는 중이에요',
    closing => '보관함을 닫는 중이에요',
    _ => short ? '$seconds초 후 잠겨요' : '$seconds초 후 보관함이 잠겨요',
  };
}

/// 서버가 알려준 칸의 닫힘 정보
class ClosingInfo extends Equatable {
  const ClosingInfo({this.closesAt, this.closing = false, this.openingUntil});

  /// 닫기 명령을 기기에 전달할 시각. 서버가 닫는 중이 아니라고 하면 null
  final DateTime? closesAt;

  /// 서버가 닫히는 중이라고 하는지. 시각이 지나도 기기가 완료를 보고하기 전까지 true
  final bool closing;

  /// 방금 대여·반납을 요청했다면, 서버가 닫는 시각을 줄 때까지 기다려 주는 한도
  final DateTime? openingUntil;

  ClosingPhase phaseAt(DateTime now) {
    final closesAt = this.closesAt;
    if (closesAt != null && closesAt.isAfter(now)) return ClosingPhase.counting;
    if (closing) return ClosingPhase.closing;
    final until = openingUntil;
    if (closesAt == null && until != null && until.isAfter(now)) {
      return ClosingPhase.opening;
    }
    return ClosingPhase.idle;
  }

  /// [ClosingPhase.counting]일 때 남은 초(올림)
  int? secondsLeft(DateTime now) {
    final closesAt = this.closesAt;
    if (closesAt == null) return null;
    final left = closesAt.difference(now);
    if (left <= Duration.zero) return null;
    final seconds = (left.inMilliseconds / 1000).ceil();
    return seconds < 1 ? 1 : seconds;
  }

  @override
  List<Object?> get props => [closesAt, closing, openingUntil];
}

/// 대여·반납 직후 보관함이 자동으로 잠길 때까지의 단계와 남은 초를 1초마다 알려준다.
///
/// 잠김은 서버와 기기가 처리하고, 앱은 서버가 알려준 [info]를 보여주기만 한다.
/// [info]가 null이면 [builder]에 [ClosingPhase.idle]을 넘긴다.
class ClosingCountdown extends StatefulWidget {
  const ClosingCountdown({
    super.key,
    required this.info,
    required this.builder,
  });

  final ClosingInfo? info;
  final Widget Function(
    BuildContext context,
    ClosingPhase phase,
    int? secondsLeft,
  )
  builder;

  /// 남은 초. 닫기까지 시간이 남지 않았으면 null
  static int? secondsLeft(DateTime? closesAt, DateTime now) =>
      ClosingInfo(closesAt: closesAt).secondsLeft(now);

  @override
  State<ClosingCountdown> createState() => _ClosingCountdownState();
}

class _ClosingCountdownState extends State<ClosingCountdown> {
  Timer? _timer;

  ClosingPhase get _phase =>
      widget.info?.phaseAt(DateTime.now()) ?? ClosingPhase.idle;

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void didUpdateWidget(ClosingCountdown oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.info != widget.info) _start();
  }

  // 단계가 바뀌는 순간(여는 중이 끝남, 카운트다운이 0이 됨)을 놓치지 않게
  // 여는 중·카운트 중에만 1초마다 다시 그린다.
  void _start() {
    _timer?.cancel();
    if (!_ticking(_phase)) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {});
      if (!_ticking(_phase)) timer.cancel();
    });
  }

  static bool _ticking(ClosingPhase phase) =>
      phase == ClosingPhase.opening || phase == ClosingPhase.counting;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final info = widget.info;
    return widget.builder(
      context,
      info?.phaseAt(now) ?? ClosingPhase.idle,
      info?.secondsLeft(now),
    );
  }
}
