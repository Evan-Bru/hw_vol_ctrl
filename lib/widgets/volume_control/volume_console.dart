import 'dart:ui' show ClipOp;

import 'package:flutter/material.dart';

import 'volume_control.dart';

/// Console cromado sci-fi que **envolve** as barras de volume.
///
/// Esta é a versão "com console": a moldura metálica, o cabeçalho, o painel de
/// luzes com a lente vermelha, a divisória e o trilho lateral "NNN VOL" vêm do
/// projeto de referência; o **miolo é o [VolumeControl] do Hot Wheels**, então
/// as barras entram com as cores corretas do HW.
///
/// O widget é autocontido e opcional: para ter só as barras nuas, use o
/// [VolumeControl] direto (versão "sem console"). O volume entra e sai pelos
/// mesmos [volume] / [onVolumeChanged], então o controle real de volume
/// funciona igual nas duas versões.
class VolumeConsole extends StatelessWidget {
  const VolumeConsole({
    super.key,
    required this.volume,
    required this.onVolumeChanged,
    this.min = 0,
    this.max = 100,
    this.segmentCount = 10,
    this.maxWidth = 150,
    this.segmentHeight = 44,
    this.gap = 1,
    this.minWidthFactor = 0.62,
  });

  final double volume;
  final ValueChanged<double> onVolumeChanged;
  final double min;
  final double max;
  final int segmentCount;

  /// Largura da barra mais larga (topo da cunha). Repassado ao [VolumeControl].
  final double maxWidth;
  final double segmentHeight;
  final double gap;
  final double minWidthFactor;

  // Medidas do console (batem com a referência).
  static const double _topAreaHeight = 70;
  static const double _bottomPadding = 22;
  static const double _leftAreaWidth = 104;
  static const double _rightRailWidth = 46;
  static const double _horizontalGap = 14;
  static const double _panelPadding = 18;

  double get _segmentsHeight =>
      segmentCount * segmentHeight + (segmentCount - 1) * gap;

  double get _panelWidth =>
      (_panelPadding * 2) +
      _leftAreaWidth +
      (_horizontalGap * 3) +
      10 +
      maxWidth +
      _rightRailWidth;

  double get _panelHeight =>
      _panelPadding + _topAreaHeight + _segmentsHeight + _bottomPadding;

  /// Retângulo (dentro do painel) ocupado pela coluna de barras. Uso ele para
  /// **recortar** o reflexo de vidro, senão o véu branco passaria por cima das
  /// barras e clarearia a cor delas — quero as barras idênticas à versão nua.
  Rect get _barsRect {
    const left = _panelPadding +
        _leftAreaWidth +
        _horizontalGap +
        10 +
        _horizontalGap;
    const top = _panelPadding + _topAreaHeight;
    return Rect.fromLTWH(left, top, maxWidth, _segmentsHeight);
  }

  @override
  Widget build(BuildContext context) {
    final normalized = ((volume - min) / (max - min)).clamp(0.0, 1.0);

    return SizedBox(
      width: _panelWidth,
      height: _panelHeight,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          boxShadow: const [
            BoxShadow(
              color: Color(0xD0000000),
              blurRadius: 34,
              spreadRadius: 5,
              offset: Offset(0, 18),
            ),
            BoxShadow(
              color: Color(0x223CFF52),
              blurRadius: 30,
              spreadRadius: -6,
            ),
          ],
        ),
        child: CustomPaint(
          painter: _ChromePanelPainter(),
          foregroundPainter: _PanelReflectionPainter(excludeRect: _barsRect),
          child: Padding(
            padding: const EdgeInsets.all(_panelPadding),
            child: Column(
              children: [
                SizedBox(
                  height: _topAreaHeight,
                  child: _TopConsoleHeader(level: normalized),
                ),
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        width: _leftAreaWidth,
                        child: _LeftConsoleDetails(level: normalized),
                      ),
                      const SizedBox(width: _horizontalGap),
                      _ChromeDivider(height: _segmentsHeight),
                      const SizedBox(width: _horizontalGap),
                      // Miolo: as barras do Hot Wheels (cores corretas do HW).
                      SizedBox(
                        width: maxWidth,
                        child: Center(
                          child: VolumeControl(
                            volume: volume,
                            onVolumeChanged: onVolumeChanged,
                            min: min,
                            max: max,
                            segmentCount: segmentCount,
                            maxWidth: maxWidth,
                            segmentHeight: segmentHeight,
                            gap: gap,
                            minWidthFactor: minWidthFactor,
                          ),
                        ),
                      ),
                      const SizedBox(width: _horizontalGap),
                      SizedBox(
                        width: _rightRailWidth,
                        child: _RightConsoleRail(
                          value: volume,
                          normalized: normalized,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Cabeçalho cromado no topo do console, com uma barra clara e um LED.
class _TopConsoleHeader extends StatelessWidget {
  const _TopConsoleHeader({required this.level});

  final double level;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15),
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF0A0D0B),
                  Color(0xFF2D332F),
                  Color(0xFF090B0A),
                  Color(0xFF454A46),
                  Color(0xFF050605),
                ],
                stops: [0.0, 0.25, 0.48, 0.72, 1.0],
              ),
              border: const Border.fromBorderSide(
                BorderSide(color: Color(0xFF7B817D), width: 1.1),
              ),
            ),
          ),
        ),
        Positioned(
          left: 16,
          right: 16,
          top: 9,
          height: 19,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(6),
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFFF4F5F1),
                  Color(0xFF777D78),
                  Color(0xFF111412),
                  Color(0xFFB9BDB9),
                  Color(0xFF111311),
                ],
                stops: [0.0, 0.12, 0.48, 0.78, 1.0],
              ),
              border: const Border.fromBorderSide(
                BorderSide(color: Colors.black, width: 1.5),
              ),
            ),
          ),
        ),
        Positioned(
          right: 20,
          bottom: 10,
          child: _TinyIndicator(on: level > 0.02),
        ),
      ],
    );
  }
}

/// Painel esquerdo com dois indicadores e a lente vermelha.
class _LeftConsoleDetails extends StatelessWidget {
  const _LeftConsoleDetails({required this.level});

  final double level;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF606662),
            Color(0xFF141816),
            Color(0xFF383D39),
            Color(0xFF070908),
          ],
          stops: [0.0, 0.25, 0.68, 1.0],
        ),
        border: const Border.fromBorderSide(
          BorderSide(color: Color(0xFFB7BCB8), width: 1.2),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(15, 42, 15, 24),
        child: Column(
          children: [
            _TinyIndicator(on: level > 0.34),
            const SizedBox(height: 22),
            _TinyIndicator(on: level > 0.67),
            const Spacer(),
            _RedLens(active: level > 0.01),
          ],
        ),
      ),
    );
  }
}

/// LED retangular verde que acende conforme o nível.
class _TinyIndicator extends StatelessWidget {
  const _TinyIndicator({required this.on});

  final bool on;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      width: 54,
      height: 18,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: on
              ? const [
                  Color(0xFF80FF9D),
                  Color(0xFF00A86F),
                  Color(0xFF003D2A),
                ]
              : const [
                  Color(0xFF19392E),
                  Color(0xFF07140F),
                  Color(0xFF020504),
                ],
        ),
        border: Border.all(
          color: on ? const Color(0xFF51FF9B) : const Color(0xFF486057),
          width: 1,
        ),
        boxShadow: on
            ? const [
                BoxShadow(
                  color: Color(0x663CFF8A),
                  blurRadius: 9,
                  spreadRadius: 1,
                ),
              ]
            : null,
      ),
      child: Align(
        alignment: Alignment.topCenter,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
          height: 3,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(3),
            color: Colors.white.withAlpha(on ? 120 : 25),
          ),
        ),
      ),
    );
  }
}

/// Lente redonda (estilo botão/olho) que fica vermelha quando ativa.
class _RedLens extends StatelessWidget {
  const _RedLens({required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      width: 80,
      height: 80,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            Color(0xFFF5F5F1),
            Color(0xFF5A5F5B),
            Color(0xFF070807),
          ],
          stops: [0.70, 0.79, 1.0],
        ),
        boxShadow: [
          BoxShadow(color: Color(0xCC000000), blurRadius: 12, spreadRadius: 2),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(9),
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              center: const Alignment(0, 0.36),
              radius: 0.78,
              colors: active
                  ? const [
                      Color(0xFFFF5A3D),
                      Color(0xFFD20E08),
                      Color(0xFF320100),
                      Color(0xFF050000),
                    ]
                  : const [
                      Color(0xFF3F0906),
                      Color(0xFF180202),
                      Color(0xFF030000),
                    ],
              stops: active
                  ? const [0.0, 0.28, 0.62, 1.0]
                  : const [0.0, 0.48, 1.0],
            ),
            boxShadow: active
                ? const [
                    BoxShadow(color: Color(0x88FF1800), blurRadius: 16),
                  ]
                : null,
          ),
        ),
      ),
    );
  }
}

/// Barra cromada fina que separa o painel esquerdo das barras.
class _ChromeDivider extends StatelessWidget {
  const _ChromeDivider({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 10,
      height: height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          gradient: const LinearGradient(
            colors: [
              Color(0xFF080A09),
              Color(0xFFD7DAD6),
              Color(0xFF5B615D),
              Color(0xFFF2F3EF),
              Color(0xFF090B0A),
            ],
            stops: [0.0, 0.18, 0.48, 0.72, 1.0],
          ),
        ),
      ),
    );
  }
}

/// Trilho direito com o visor "NNN VOL" e dois botões.
class _RightConsoleRail extends StatelessWidget {
  const _RightConsoleRail({required this.value, required this.normalized});

  final double value;
  final double normalized;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: const Color(0xFF060807),
        border: Border.all(color: const Color(0xFF4A504C)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(5),
        child: Column(
          children: [
            const SizedBox(height: 56),
            Container(
              width: 17,
              height: 17,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: normalized > 0
                      ? const [
                          Color(0xFFFFFF66),
                          Color(0xFF779600),
                          Color(0xFF111700),
                        ]
                      : const [Color(0xFF343820), Color(0xFF0A0B06)],
                ),
                border: Border.all(color: const Color(0xFF747B34)),
              ),
            ),
            const SizedBox(height: 30),
            Container(
              height: 68,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(5),
                color: const Color(0xFF010302),
                border: Border.all(color: const Color(0xFF676D69)),
              ),
              child: Center(
                child: RotatedBox(
                  quarterTurns: 3,
                  child: Text(
                    '${value.round().toString().padLeft(3, '0')} VOL',
                    style: TextStyle(
                      fontSize: 10,
                      letterSpacing: 1.6,
                      color: normalized > 0
                          ? const Color(0xFF20D9FF)
                          : const Color(0xFF16313A),
                      shadows: normalized > 0
                          ? const [
                              Shadow(color: Color(0xAA00C8FF), blurRadius: 6),
                            ]
                          : null,
                    ),
                  ),
                ),
              ),
            ),
            const Spacer(),
            Container(
              width: 31,
              height: 31,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const RadialGradient(
                  center: Alignment(-0.3, -0.4),
                  colors: [
                    Color(0xFF59605C),
                    Color(0xFF171A18),
                    Color(0xFF020302),
                  ],
                  stops: [0.0, 0.48, 1.0],
                ),
                border: Border.all(color: const Color(0xFF929894)),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

/// Pinta o corpo metálico do painel (gradiente cromado + aresta interna).
class _ChromePanelPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(28));

    final base = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF030504),
          Color(0xFF565D58),
          Color(0xFF111512),
          Color(0xFF767D78),
          Color(0xFF090B0A),
        ],
        stops: [0.0, 0.17, 0.42, 0.70, 1.0],
      ).createShader(rect);
    canvas.drawRRect(rrect, base);

    final innerRect = rect.deflate(4);
    final inner = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFFECEEEA),
          Color(0xFF5B615D),
          Color(0xFF111412),
          Color(0xFFBDC1BD),
        ],
      ).createShader(rect);
    canvas.drawRRect(
      RRect.fromRectAndRadius(innerRect, const Radius.circular(25)),
      inner,
    );
  }

  @override
  bool shouldRepaint(covariant _ChromePanelPainter oldDelegate) => false;
}

/// Pinta os reflexos de vidro por cima do painel (brilho diagonal + faixa).
///
/// [excludeRect] é a área das barras: recorto-a do reflexo para o véu branco
/// não clarear a cor das barras (elas devem ficar iguais à versão sem console).
class _PanelReflectionPainter extends CustomPainter {
  _PanelReflectionPainter({this.excludeRect});

  final Rect? excludeRect;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.clipRRect(
      RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(28)),
    );
    if (excludeRect != null) {
      canvas.clipRect(excludeRect!, clipOp: ClipOp.difference);
    }

    final broadReflection = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withAlpha(0),
          Colors.white.withAlpha(44),
          Colors.white.withAlpha(5),
          Colors.white.withAlpha(0),
        ],
        stops: const [0.15, 0.38, 0.54, 0.74],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, broadReflection);

    final mirroredBand = Paint()
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          Colors.white.withAlpha(0),
          Colors.white.withAlpha(18),
          Colors.white.withAlpha(58),
          Colors.white.withAlpha(18),
          Colors.white.withAlpha(0),
        ],
        stops: const [0.0, 0.30, 0.5, 0.70, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Offset.zero & size, mirroredBand);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _PanelReflectionPainter oldDelegate) =>
      oldDelegate.excludeRect != excludeRect;
}
