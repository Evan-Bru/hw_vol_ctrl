import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Desenho um bloco "gel vitrificado" do medidor de volume.
///
/// Cada bloco é um trapézio **sutil** (topo um pouco mais largo que a
/// base) com cantos arredondados e bojo 3D, dando o aspecto de almofada
/// estufada das referências. A base levemente estreita encaixa sobre o
/// topo do bloco de baixo.
///
/// Trabalho com dois estados:
///  - [isOn] = true  -> verde vívido, vitrificado, reflexos nítidos, glow contido
///  - [isOn] = false -> verde-petróleo escuro, translúcido, fosco
///
/// Movo as manchas orgânicas internas com [phase] para dar vida ao bloco.
class VolumeSegment extends StatelessWidget {
  const VolumeSegment({
    super.key,
    required this.isOn,
    required this.phase,
    required this.seed,
    required this.topWidthFactor,
    required this.bottomWidthFactor,
  });

  final bool isOn;
  final double phase;
  final int seed;

  /// Fração da largura total ocupada pelo topo do bloco (0..1).
  final double topWidthFactor;

  /// Fração da largura total ocupada pela base do bloco (0..1).
  final double bottomWidthFactor;

  /// Raio dos cantos arredondados do bloco.
  static const double cornerRadius = 7.0;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      // Sombra projetada por trás: dá a moldura/proteção ao redor e separa os
      // blocos. Quando ligado, ainda acrescento o glow verde.
      painter: _SegmentShadowPainter(
        isOn: isOn,
        topWidthFactor: topWidthFactor,
        bottomWidthFactor: bottomWidthFactor,
      ),
      // Contorno vitrificado por cima: traço escuro grosso (a "proteção") mais
      // uma aresta cromada fina.
      foregroundPainter: _GlassBorderPainter(
        isOn: isOn,
        topWidthFactor: topWidthFactor,
        bottomWidthFactor: bottomWidthFactor,
      ),
      child: ClipPath(
        clipper: _BlockClipper(
          topWidthFactor: topWidthFactor,
          bottomWidthFactor: bottomWidthFactor,
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // 1) Base: gradiente vertical (topo claro -> base escura).
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: isOn
                      ? const [
                          Color(0xFF8CE84C),
                          Color(0xFF23CC33),
                          Color(0xFF067A20),
                        ]
                      : const [
                          Color(0xFF124632),
                          Color(0xFF0B2C20),
                          Color(0xFF05160F),
                        ],
                  stops: const [0.0, 0.5, 1.0],
                ),
              ),
            ),

            // 2) Bojo 3D: brilho radial no centro-alto (a almofada estufa).
            IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0, -0.35),
                    radius: 0.95,
                    colors: [
                      Colors.white.withAlpha(isOn ? 100 : 34),
                      Colors.white.withAlpha(0),
                    ],
                    stops: const [0.0, 1.0],
                  ),
                ),
              ),
            ),

            // 3) Manchas orgânicas internas (animadas), sob o vidro.
            CustomPaint(
              painter: _BlobPainter(isOn: isOn, phase: phase, seed: seed),
            ),

            // 4) Escurecimento nas laterais e base -> volume estufado.
            const IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      Color(0x55000000),
                      Color(0x00000000),
                      Color(0x00000000),
                      Color(0x55000000),
                    ],
                    stops: [0.0, 0.2, 0.8, 1.0],
                  ),
                ),
              ),
            ),

            // 5) Gloss especular nítido no topo (cara de vidro/esmalte).
            IgnorePointer(
              child: Align(
                alignment: Alignment.topCenter,
                child: FractionallySizedBox(
                  heightFactor: 0.42,
                  widthFactor: 1,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.white.withAlpha(isOn ? 190 : 60),
                          Colors.white.withAlpha(0),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // 6) Sombra interna na base (assenta o bloco).
            IgnorePointer(
              child: Align(
                alignment: Alignment.bottomCenter,
                child: FractionallySizedBox(
                  heightFactor: 0.34,
                  widthFactor: 1,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withAlpha(0),
                          Colors.black.withAlpha(isOn ? 90 : 120),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Monto o caminho do bloco: um trapézio centrado definido pelas frações de
/// largura do topo e da base, com cantos arredondados. Como a base de um
/// bloco usa o mesmo fator do topo do bloco de baixo, as arestas encaixam.
Path _blockPath(Size size, double topWidthFactor, double bottomWidthFactor) {
  final w = size.width;
  final h = size.height;

  final tlx = (1 - topWidthFactor) / 2 * w; // topo-esquerda
  final trx = (1 + topWidthFactor) / 2 * w; // topo-direita
  final blx = (1 - bottomWidthFactor) / 2 * w; // base-esquerda
  final brx = (1 + bottomWidthFactor) / 2 * w; // base-direita

  final corners = <Offset>[
    Offset(tlx, 0),
    Offset(trx, 0),
    Offset(brx, h),
    Offset(blx, h),
  ];
  return _roundedPolygon(corners, VolumeSegment.cornerRadius);
}

/// Crio um polígono com cantos arredondados a partir dos vértices.
Path _roundedPolygon(List<Offset> pts, double radius) {
  final path = Path();
  final n = pts.length;
  for (var i = 0; i < n; i++) {
    final curr = pts[i];
    final prev = pts[(i - 1 + n) % n];
    final next = pts[(i + 1) % n];

    final toPrev = prev - curr;
    final toNext = next - curr;
    final lenPrev = toPrev.distance;
    final lenNext = toNext.distance;
    final r = math.min(radius, math.min(lenPrev, lenNext) / 2);

    final p1 = curr + (toPrev / lenPrev) * r;
    final p2 = curr + (toNext / lenNext) * r;

    if (i == 0) {
      path.moveTo(p1.dx, p1.dy);
    } else {
      path.lineTo(p1.dx, p1.dy);
    }
    path.quadraticBezierTo(curr.dx, curr.dy, p2.dx, p2.dy);
  }
  path.close();
  return path;
}

/// Recorto cada bloco no formato definido por [_blockPath].
class _BlockClipper extends CustomClipper<Path> {
  _BlockClipper({
    required this.topWidthFactor,
    required this.bottomWidthFactor,
  });

  final double topWidthFactor;
  final double bottomWidthFactor;

  @override
  Path getClip(Size size) =>
      _blockPath(size, topWidthFactor, bottomWidthFactor);

  @override
  bool shouldReclip(covariant _BlockClipper old) =>
      old.topWidthFactor != topWidthFactor ||
      old.bottomWidthFactor != bottomWidthFactor;
}

/// Desenho a sombra projetada por trás do bloco (a moldura que o "assenta") e,
/// quando ligado, o glow verde por cima dela.
class _SegmentShadowPainter extends CustomPainter {
  _SegmentShadowPainter({
    required this.isOn,
    required this.topWidthFactor,
    required this.bottomWidthFactor,
  });

  final bool isOn;
  final double topWidthFactor;
  final double bottomWidthFactor;

  @override
  void paint(Canvas canvas, Size size) {
    final path = _blockPath(size, topWidthFactor, bottomWidthFactor);

    final shadow = Paint()
      ..color = const Color(0xD0000000)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
    canvas.save();
    canvas.translate(0, 3);
    canvas.drawPath(path, shadow);
    canvas.restore();

    if (isOn) {
      final glow = Paint()
        ..color = const Color(0xFF4CFF38).withAlpha(112)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 11);
      canvas.drawPath(path, glow);
    }
  }

  @override
  bool shouldRepaint(covariant _SegmentShadowPainter old) =>
      old.isOn != isOn ||
      old.topWidthFactor != topWidthFactor ||
      old.bottomWidthFactor != bottomWidthFactor;
}

/// Desenho o contorno de "proteção" ao redor do bloco: um traço escuro grosso
/// que fecha a moldura, mais uma aresta cromada fina por cima, dando o aspecto
/// de vidro emoldurado.
class _GlassBorderPainter extends CustomPainter {
  _GlassBorderPainter({
    required this.isOn,
    required this.topWidthFactor,
    required this.bottomWidthFactor,
  });

  final bool isOn;
  final double topWidthFactor;
  final double bottomWidthFactor;

  @override
  void paint(Canvas canvas, Size size) {
    final path = _blockPath(size, topWidthFactor, bottomWidthFactor);

    final darkOutline = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..color = const Color(0xCC001009);
    canvas.drawPath(path, darkOutline);

    final chromeEdge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: isOn
            ? const [
                Color(0xFFE8FFE2),
                Color(0xFF6EFF54),
                Color(0xFF073E14),
                Color(0xFFA8FF8F),
              ]
            : const [
                Color(0xFF9CB0A8),
                Color(0xFF223D34),
                Color(0xFF020806),
                Color(0xFF5F746B),
              ],
      ).createShader(Offset.zero & size);
    canvas.drawPath(path, chromeEdge);
  }

  @override
  bool shouldRepaint(covariant _GlassBorderPainter old) =>
      old.isOn != isOn ||
      old.topWidthFactor != topWidthFactor ||
      old.bottomWidthFactor != bottomWidthFactor;
}

/// Desenho algumas bolhas escuras borradas que oscilam com a fase,
/// imitando a textura orgânica de dentro dos blocos das referências.
class _BlobPainter extends CustomPainter {
  _BlobPainter({required this.isOn, required this.phase, required this.seed});

  final bool isOn;
  final double phase;
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    final rnd = math.Random(seed * 131 + 17);
    final paint = Paint()
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6)
      ..color = (isOn ? const Color(0xFF06611F) : const Color(0xFF02120B))
          .withAlpha(isOn ? 150 : 110);

    const count = 3;
    for (var i = 0; i < count; i++) {
      final bx = rnd.nextDouble();
      final by = rnd.nextDouble();
      final localPhase = rnd.nextDouble() * math.pi * 2;

      // Uso múltiplos inteiros da fase (1x e 2x) para o movimento fechar o
      // ciclo exatamente onde começou: sem isso, quando o loop reinicia o
      // deslocamento "pula" (o reset que aparecia). Com inteiros, sin/cos
      // voltam ao mesmo valor em phase = 2π e a animação fica contínua.
      final x = (bx + math.sin(phase + localPhase) * 0.14) * size.width;
      final y = (by + math.cos(phase * 2 + localPhase) * 0.20) * size.height;
      final r = size.height * (0.26 + rnd.nextDouble() * 0.22);

      canvas.drawCircle(Offset(x, y), r, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _BlobPainter old) =>
      old.phase != phase || old.isOn != isOn;
}
