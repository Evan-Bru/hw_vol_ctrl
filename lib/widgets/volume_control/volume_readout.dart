import 'package:flutter/material.dart';

/// Visor lateral do volume, no estilo "display" do painel de referência.
///
/// É um componente **opcional e independente**: recebe só o [value] atual e o
/// desenha. Para remover, basta apagar este arquivo e a linha que o usa em
/// `main.dart` — o [VolumeControl] continua funcionando sozinho.
///
/// Ele não conhece a origem do volume; quem manda o valor é a tela. Assim o
/// mesmo [value] pode alimentar este visor e, em paralelo, o volume real do
/// sistema (veja o ponto de saída em `main.dart`).
class VolumeReadout extends StatelessWidget {
  const VolumeReadout({
    super.key,
    required this.value,
    this.max = 100,
    this.width = 54,
  });

  /// Valor atual do volume (na mesma escala do [VolumeControl], 0..[max]).
  final double value;

  /// Valor máximo da escala, usado só para saber se está "ligado".
  final double max;

  /// Largura do visor.
  final double width;

  @override
  Widget build(BuildContext context) {
    final on = value > 0;
    final accent =
        on ? const Color(0xFF20D9FF) : const Color(0xFF16313A);

    return Container(
      width: width,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: const Color(0xFF060807),
        border: Border.all(color: const Color(0xFF4A504C)),
      ),
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 5),
      child: Column(
        children: [
          // LED de topo: aceso enquanto houver volume.
          _StatusLed(on: on),
          const SizedBox(height: 22),
          // Corpo do display com o número na vertical.
          Expanded(
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                color: const Color(0xFF010302),
                border: Border.all(color: const Color(0xFF676D69)),
              ),
              child: Center(
                child: RotatedBox(
                  quarterTurns: 3,
                  child: Text(
                    '${value.round().toString().padLeft(3, '0')} VOL',
                    style: TextStyle(
                      fontSize: 11,
                      letterSpacing: 1.8,
                      fontWeight: FontWeight.w600,
                      color: accent,
                      shadows: on
                          ? const [
                              Shadow(color: Color(0xAA00C8FF), blurRadius: 6),
                            ]
                          : null,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// LED redondo simples: aceso (ciano) quando há volume, apagado quando zero.
class _StatusLed extends StatelessWidget {
  const _StatusLed({required this.on});

  final bool on;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 17,
      height: 17,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: on
              ? const [Color(0xFF9BF6FF), Color(0xFF0090B8), Color(0xFF06222A)]
              : const [Color(0xFF20343A), Color(0xFF060B0C)],
        ),
        border: Border.all(color: const Color(0xFF34606B)),
        boxShadow: on
            ? const [
                BoxShadow(color: Color(0x8800C8FF), blurRadius: 8, spreadRadius: 1),
              ]
            : null,
      ),
    );
  }
}
