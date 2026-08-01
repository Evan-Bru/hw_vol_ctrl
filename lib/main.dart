import 'package:flutter/material.dart';

import 'services/system_volume.dart';
import 'widgets/volume_control/volume_console.dart';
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

  /// Alterna entre as duas versões: `true` mostra as barras dentro do console
  /// cromado; `false` mostra só as barras nuas + o visor lateral opcional.
  bool _withConsole = true;

  /// Ponte com o volume real do sistema (celular, multimídia ou PC).
  final SystemVolume _systemVolume = const SystemVolume();

  @override
  void initState() {
    super.initState();
    _initSystemVolume();
  }

  /// Ao abrir: escondo o HUD nativo e sincronizo o slider com o volume atual
  /// do aparelho, pra ele já começar mostrando o nível de verdade.
  Future<void> _initSystemVolume() async {
    await _systemVolume.hideNativeUi();
    final current = await _systemVolume.read();
    if (current != null && mounted) {
      setState(() => _volume = current);
    }
  }

  /// Ponto **único** de saída do volume: tudo que mexe no volume passa por
  /// aqui. Atualizo a tela (e o visor ao lado) e aplico no volume real do
  /// sistema via [SystemVolume] — o mesmo caminho vale pra celular, multimídia
  /// (head unit Android) e PC (Windows). Quem faz a ponte com cada plataforma
  /// é o [SystemVolume]; aqui eu não preciso saber onde estou rodando.
  void _onVolumeChanged(double value) {
    setState(() => _volume = value);
    _systemVolume.apply(value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF040705),
      body: SafeArea(
        child: Stack(
          children: [
            Center(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: FittedBox(
                  fit: BoxFit.contain,
                  child: _withConsole ? _buildConsole() : _buildBare(),
                ),
              ),
            ),
            // Botão para alternar entre as duas versões (com/sem console).
            Positioned(
              top: 6,
              right: 6,
              child: IconButton(
                tooltip: _withConsole ? 'Ocultar console' : 'Mostrar console',
                icon: Icon(
                  _withConsole
                      ? Icons.filter_center_focus
                      : Icons.view_in_ar_outlined,
                  color: Colors.white70,
                ),
                onPressed: () =>
                    setState(() => _withConsole = !_withConsole),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Versão COM console: barras do HW dentro da moldura cromada.
  Widget _buildConsole() {
    return VolumeConsole(
      volume: _volume,
      onVolumeChanged: _onVolumeChanged,
    );
  }

  /// Versão SEM console: só as barras + o visor lateral opcional.
  Widget _buildBare() {
    return IntrinsicHeight(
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
    );
  }
}
