import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hw_vol_ctrl/widgets/volume_control/volume_control.dart';
import 'package:hw_vol_ctrl/widgets/volume_control/volume_segment.dart';

void main() {
  // Envolvo o controle num app mínimo para ter um contexto de renderização.
  Widget wrap(Widget child) => MaterialApp(
        home: Scaffold(body: Center(child: child)),
      );

  // Conto quantos blocos estão acesos no momento.
  int litSegments(WidgetTester tester) => tester
      .widgetList<VolumeSegment>(find.byType(VolumeSegment))
      .where((segment) => segment.isOn)
      .length;

  testWidgets('renderizo um VolumeSegment por bloco', (tester) async {
    await tester.pumpWidget(
      wrap(VolumeControl(
        volume: 50,
        segmentCount: 8,
        onVolumeChanged: (_) {},
      )),
    );

    expect(find.byType(VolumeSegment), findsNWidgets(8));
  });

  testWidgets('acendo todos os blocos com o volume no máximo', (tester) async {
    await tester.pumpWidget(
      wrap(VolumeControl(
        volume: 100,
        segmentCount: 10,
        onVolumeChanged: (_) {},
      )),
    );

    expect(litSegments(tester), 10);
  });

  testWidgets('apago todos os blocos com o volume no mínimo', (tester) async {
    await tester.pumpWidget(
      wrap(VolumeControl(
        volume: 0,
        segmentCount: 10,
        onVolumeChanged: (_) {},
      )),
    );

    expect(litSegments(tester), 0);
  });

  testWidgets('toque no topo aumenta e na base diminui o volume',
      (tester) async {
    double? reported;
    await tester.pumpWidget(
      wrap(VolumeControl(
        volume: 50,
        onVolumeChanged: (value) => reported = value,
      )),
    );

    final rect = tester.getRect(find.byType(VolumeControl));

    // Toco perto do topo: espero um volume alto.
    await tester.tapAt(Offset(rect.center.dx, rect.top + 4));
    expect(reported, isNotNull);
    expect(reported, greaterThan(90));

    // Toco perto da base: espero um volume baixo.
    await tester.tapAt(Offset(rect.center.dx, rect.bottom - 4));
    expect(reported, lessThan(10));
  });

  testWidgets('mantenho o volume entre min e max ao arrastar para fora',
      (tester) async {
    final reported = <double>[];
    await tester.pumpWidget(
      wrap(VolumeControl(
        volume: 50,
        onVolumeChanged: reported.add,
      )),
    );

    final rect = tester.getRect(find.byType(VolumeControl));
    // Arrasto de dentro para muito acima do widget (fora dos limites).
    await tester.dragFrom(
      rect.center,
      Offset(0, -rect.height * 2),
    );

    expect(reported, isNotEmpty);
    expect(reported.every((value) => value >= 0 && value <= 100), isTrue);
  });
}
