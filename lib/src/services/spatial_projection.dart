import '../core/gcode_bounds.dart';
import '../models/toolpath_segment.dart';
import '../models/machine_position.dart';
import '../models/gcode_command.dart';
import '../models/spatial_program.dart';

/// An XY rendering adapter over an already interpreted XYZ program.
/// Keeps pure-Z segments as degenerate XY segments so playback stays aligned.
class SpatialProjection {
  SpatialProjection(this.program, String source) {
    final lines = source.split('\n');
    var extent = GcodeBounds.zero;
    segments = List.unmodifiable(
      program.segments.map((s) {
        extent = extent.expand(s.start.x, s.start.y).expand(s.end.x, s.end.y);
        return ToolpathSegment(
          start: MachinePosition(
            x: s.start.x,
            y: s.start.y,
            feedRate: s.feed ?? 0,
          ),
          end: MachinePosition(x: s.end.x, y: s.end.y, feedRate: s.feed ?? 0),
          type: s.rapid ? GcodeSegmentType.rapid : GcodeSegmentType.linear,
          command: GcodeCommand(
            lineNumber: s.sourceLine,
            rawLine: lines[s.sourceLine - 1],
            code: s.rapid ? 'G0' : 'G1',
            params: {'X': s.end.x, 'Y': s.end.y},
          ),
        );
      }),
    );
    bounds = extent;
  }
  final SpatialProgram program;
  late final List<ToolpathSegment> segments;
  late final GcodeBounds bounds;
  double progressFor(double commonProgress) {
    if (segments.isEmpty) return 0;
    final position = program.positionAt(commonProgress);
    return ((position.segmentIndex + position.fraction) / segments.length)
        .clamp(0.0, 1.0);
  }
}
