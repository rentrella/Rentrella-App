import 'dart:async';

import 'package:flutter/material.dart';

/// [builder]를 1초마다 다시 그린다. 지금 시각으로 계산하는 남은 기간 표시에 쓴다.
class TickingBuilder extends StatefulWidget {
  const TickingBuilder({super.key, required this.builder});

  final WidgetBuilder builder;

  @override
  State<TickingBuilder> createState() => _TickingBuilderState();
}

class _TickingBuilderState extends State<TickingBuilder> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context);
}
