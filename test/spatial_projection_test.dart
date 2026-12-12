import 'package:flutter_test/flutter_test.dart';
import 'package:gcode_core/gcode_core.dart';

void main() {
  test(
    'projection preserves pure Z and maps common distance to segment fraction',
    () {
      const source = 'G1X3Y4\nZ5';
      final program = SpatialProgramParser().parse(source);
      final projection = SpatialProjection(program, source);
      expect(projection.segments, hasLength(2));
      expect(projection.segments.last.start.x, projection.segments.last.end.x);
      expect(projection.segments.last.start.y, projection.segments.last.end.y);
      expect(projection.segments.last.command.lineNumber, 2);
      expect(projection.progressFor(.75), .75);
      expect(projection.progressFor(1), 1);
      expect(projection.bounds.maxX, 3);
      expect(projection.bounds.maxY, 4);
    },
  );
  test('empty programs project without fabricated motion', () {
    final projection = SpatialProjection(SpatialProgram([]), '');
    expect(projection.segments, isEmpty);
    expect(projection.progressFor(1), 0);
  });
}
