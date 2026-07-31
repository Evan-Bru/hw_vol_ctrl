import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hw_vol_ctrl/widgets/volume_control/volume_segment.dart';

void main() {
  Widget wrap(Widget child) => MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(width: 120, height: 46, child: child),
          ),
        ),
      );

  testWidgets('desenho o bloco ligado e desligado sem lançar erro',
      (tester) async {
    for (final isOn in [true, false]) {
      await tester.pumpWidget(
        wrap(VolumeSegment(
          isOn: isOn,
          phase: 0,
          seed: 3,
          topWidthFactor: 1,
          bottomWidthFactor: 0.8,
        )),
      );

      expect(find.byType(VolumeSegment), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });
}
