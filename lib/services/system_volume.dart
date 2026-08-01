import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_volume_controller/flutter_volume_controller.dart';

/// Ponte entre o slider (escala 0..100) e o volume real do sistema.
///
/// Uso o pacote `flutter_volume_controller`, que fala com o volume nativo em
/// Android (celular e head unit de multimídia), iOS, Windows, macOS e Linux —
/// ou seja, o mesmo código serve pro celular, pro multimídia e pro PC.
///
/// Em plataformas sem suporte (ex.: web) os métodos viram no-op, então o app
/// continua rodando só com a UI, sem quebrar. É a única classe que conhece o
/// pacote: pra trocar a forma de controlar o volume, mexo só aqui.
class SystemVolume {
  const SystemVolume();

  bool get _supported => !kIsWeb;

  /// Escondo o HUD nativo de volume, pra ele não piscar a cada ajuste.
  Future<void> hideNativeUi() async {
    if (!_supported) return;
    try {
      FlutterVolumeController.updateShowSystemUI(false);
    } catch (_) {
      // Plataforma sem suporte: sigo sem o ajuste.
    }
  }

  /// Leio o volume atual do sistema como 0..100 (ou null se indisponível), pra
  /// abrir o app já refletindo o volume real.
  Future<double?> read() async {
    if (!_supported) return null;
    try {
      final level = await FlutterVolumeController.getVolume();
      return level == null ? null : (level * 100).clamp(0, 100).toDouble();
    } catch (_) {
      return null;
    }
  }

  /// Aplico um valor 0..100 no volume do sistema.
  Future<void> apply(double value0to100) async {
    if (!_supported) return;
    try {
      await FlutterVolumeController.setVolume(
        (value0to100 / 100).clamp(0.0, 1.0),
      );
    } catch (_) {
      // Ignora em plataformas sem suporte.
    }
  }
}
