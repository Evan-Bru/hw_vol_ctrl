import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'volume_segment.dart';

/// Monto um controle de volume vertical com blocos "gel" empilhados.
///
/// - Cada bloco tem **altura fixa** ([segmentHeight]).
/// - A **largura cresce de baixo para cima** (formato de cunha/leque),
///   de [minWidthFactor] até 1.0.
/// - Quando arrasto ou toco na vertical, ajusto o volume e acendo os
///   blocos de baixo para cima.
class VolumeControl extends StatefulWidget {
  const VolumeControl({
    super.key,
    required this.volume,
    required this.onVolumeChanged,
    this.segmentCount = 10,
    this.min = 0,
    this.max = 100,
    this.maxWidth = 150,
    this.segmentHeight = 44,
    this.gap = 1,
    this.minWidthFactor = 0.62,
  });

  final double volume;
  final ValueChanged<double> onVolumeChanged;
  final int segmentCount;
  final double min;
  final double max;

  /// Largura do bloco mais largo (topo da cunha).
  final double maxWidth;

  /// Altura fixa de cada bloco.
  final double segmentHeight;

  /// Espaço vertical entre blocos.
  final double gap;

  /// Fator de largura do bloco mais estreito (base da cunha).
  final double minWidthFactor;

  @override
  State<VolumeControl> createState() => _VolumeControlState();
}

class _VolumeControlState extends State<VolumeControl>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late double _displayed = widget.volume;
  bool _dragging = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant VolumeControl oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_dragging && oldWidget.volume != widget.volume) {
      _displayed = widget.volume;
    }
  }

  double get _totalHeight =>
      widget.segmentCount * (widget.segmentHeight + widget.gap);

  double _valueFromLocalY(double localY) {
    final ratio = 1 - (localY / _totalHeight).clamp(0.0, 1.0);
    return widget.min + ratio * (widget.max - widget.min);
  }

  void _commit(double v) {
    setState(() => _displayed = v);
    widget.onVolumeChanged(v);
  }

  @override
  Widget build(BuildContext context) {
    final count = widget.segmentCount;

    return SizedBox(
      width: widget.maxWidth,
      height: _totalHeight,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onVerticalDragStart: (d) {
          _dragging = true;
          _commit(_valueFromLocalY(d.localPosition.dy));
        },
        onVerticalDragUpdate: (d) =>
            _commit(_valueFromLocalY(d.localPosition.dy)),
        onVerticalDragEnd: (_) => _dragging = false,
        onTapDown: (d) => _commit(_valueFromLocalY(d.localPosition.dy)),
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final phase = _controller.value * math.pi * 2;
            final litCount =
                ((_displayed - widget.min) / (widget.max - widget.min) * count)
                    .round()
                    .clamp(0, count);

            // Cunha contínua: eu faço a largura decrescer suavemente do topo
            // (fator 1.0) até a base (fator minWidthFactor). Uso a mesma função
            // em cada fatia, então a base de um bloco == topo do de baixo (sem
            // degraus).
            double widthAt(double tt) => 1 - tt * (1 - widget.minWidthFactor);

            return Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(count, (i) {
                // i = 0 é o topo visual; o índice de valor cresce de baixo p/ cima.
                final valueIndex = count - 1 - i;
                final isOn = valueIndex < litCount;

                final topWidthFactor = widthAt(i / count);
                final bottomWidthFactor = widthAt((i + 1) / count);

                return Padding(
                  padding: EdgeInsets.symmetric(vertical: widget.gap / 2),
                  child: SizedBox(
                    width: widget.maxWidth,
                    height: widget.segmentHeight,
                    child: VolumeSegment(
                      isOn: isOn,
                      phase: phase,
                      seed: valueIndex,
                      topWidthFactor: topWidthFactor,
                      bottomWidthFactor: bottomWidthFactor,
                    ),
                  ),
                );
              }),
            );
          },
        ),
      ),
    );
  }
}
