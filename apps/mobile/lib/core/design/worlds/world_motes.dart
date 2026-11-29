import 'dart:math' as math;
import 'dart:ui';

/// Small lights drifting upward and twinkling, for a world painter. [loop] runs 0 to 1; every mote
/// goes up a whole number of screens and sways a whole number of times in one loop, so the last
/// frame meets the first. The motes are the same every frame ([seed] fixes them).
void paintWorldMotes(
  Canvas canvas,
  Size size, {
  required double loop,
  required Color color,
  required int count,
  int seed = 7,
  double brightness = 0.5,
}) {
  final random = math.Random(seed);
  final paint = Paint();
  for (var index = 0; index < count; index++) {
    final startX = random.nextDouble();
    final startY = random.nextDouble();
    final laps = 1 + random.nextInt(2);
    final swayTimes = 1 + random.nextInt(3);
    final twinkleTimes = 2 + random.nextInt(3);
    final phase = random.nextDouble() * math.pi * 2;
    final radius = 0.8 + random.nextDouble() * 1.4;
    final y = (startY - loop * laps) % 1;
    final x = startX + 0.025 * math.sin(math.pi * 2 * loop * swayTimes + phase);
    final twinkle =
        0.35 +
        0.65 *
            (0.5 + 0.5 * math.sin(math.pi * 2 * loop * twinkleTimes + phase));
    final nearEdge = math.sin(math.pi * y);
    paint.color = color.withValues(alpha: brightness * twinkle * nearEdge);
    canvas.drawCircle(Offset(x * size.width, y * size.height), radius, paint);
  }
}
