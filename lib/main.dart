import 'package:flutter/material.dart';

import 'widgets/volume_control/volume_control.dart';
import 'widgets/volume_control/volume_readout.dart';

void main() => runApp(const HwVolCtrlApp());

/// Raiz do app: aplico o tema escuro e abro a tela de demonstração.
class HwVolCtrlApp extends StatelessWidget {
  const HwVolCtrlApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'HW Vol Ctrl',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      home: const DemoScreen(),
    );
  }
}

/// Tela de demonstração: centralizo o [VolumeControl] e guardo o volume atual.
class DemoScreen extends StatefulWidget {
  const DemoScreen({super.key});

  @override
  State<DemoScreen> createState() => _DemoScreenState();
}

class _DemoScreenState extends State<DemoScreen> {
  double _volume = 65;

  /// Ponto **único** de saída do volume: tudo que mexe no volume passa por
  /// aqui. Hoje eu só atualizo a tela (e, com isso, o visor ao lado). É neste
  /// método que você conecta o volume real do dispositivo, sem tocar no
  /// [VolumeControl] nem no visor:
  ///
  ///  - **Windows/desktop**: chame a API de volume do SO (por um `MethodChannel`
  ///    nativo ou um pacote como `volume_controller`) com `value / 100`.
  ///  - **Celular (Android/iOS)**: o mesmo pacote ajusta o volume do aparelho.
  ///  - **Multimídia do carro**: envie `value` pelo seu canal (MethodChannel,
  ///    serial, MQTT...) para o módulo de som.
  ///
  /// Basta trocar o corpo abaixo pela integração desejada.
  void _onVolumeChanged(double value) {
    setState(() => _volume = value);
    // .TODO(integração): encaminhar `value` (0..100) para o destino real.
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF040705),
      body: SafeArea(
        child: Center(
          child: IntrinsicHeight(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                VolumeControl(
                  volume: _volume,
                  onVolumeChanged: _onVolumeChanged,
                ),
                const SizedBox(width: 16),
                // Visor opcional: remova esta linha (e o arquivo
                // volume_readout.dart) para tirar o display sem afetar o resto.
                VolumeReadout(value: _volume),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
