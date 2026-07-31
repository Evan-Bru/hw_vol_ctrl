import 'package:flutter_test/flutter_test.dart';
import 'package:hw_vol_ctrl/main.dart';
import 'package:hw_vol_ctrl/widgets/volume_control/volume_control.dart';

void main() {
  testWidgets('o app sobe e mostra o controle de volume', (tester) async {
    await tester.pumpWidget(const HwVolCtrlApp());

    // Confiro que a tela de demonstração renderiza o VolumeControl.
    expect(find.byType(DemoScreen), findsOneWidget);
    expect(find.byType(VolumeControl), findsOneWidget);
  });
}
