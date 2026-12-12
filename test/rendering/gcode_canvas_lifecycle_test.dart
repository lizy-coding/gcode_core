import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gcode_core/gcode_core.dart';

void main() {
  testWidgets('GPU initialization failure reports failure without readiness',
      (tester) async {
    final errors = <Object>[];
    var readyCount = 0;
    final segments = ToolpathBuilder.build(
      GcodeParser().parse('G1 X10').commands,
    );
    Future<void> show(List<ToolpathSegment> path, double progress) async {
      await tester.pumpWidget(MaterialApp(
        home: SizedBox(
          width: 400,
          height: 300,
          child: GcodeCanvas(
            segments: path,
            progress: progress,
            onReady: () => readyCount++,
            onError: errors.add,
          ),
        ),
      ));
      await tester.pump();
      await tester.pump();
    }

    await show(segments, 1);
    expect(errors, hasLength(1));
    expect(readyCount, 0);
    expect(find.textContaining('GPU 绘制不可用'), findsOneWidget);
    await show(segments, .5);
    expect(errors, hasLength(1));
    await show(
        ToolpathBuilder.build(
          GcodeParser().parse('G1 Y10').commands,
        ),
        1);
    expect(errors, hasLength(2));
    expect(readyCount, 0);
    expect(tester.takeException(), isNull);
  });
}
