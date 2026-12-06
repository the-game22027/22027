import 'package:flutter/animation.dart';

/// The motion tokens of the game words (`design/motion/README.md`): every arrival and release
/// snaps, the peak winds up first, and one landing per loop settles with a spring.
abstract final class KineticMotion {
  static const snap = Cubic(0.2, 0, 0, 1);
  static const windUp = Cubic(0.6, 0, 0.9, 0.4);
  static const settle = ElasticOutCurve(0.35);
}

/// Where [t] sits between [start] and [end], from 0 to 1, held at both ends.
double findProgressBetween(double t, double start, double end) =>
    ((t - start) / (end - start)).clamp(0.0, 1.0);

/// 0 outside [start]..[end], rising to 1 and falling back inside it: the envelope of a shake or
/// a blink, so it fades in and out instead of switching.
double findEnvelopeBetween(double t, double start, double end) {
  final progress = findProgressBetween(t, start, end);
  if (progress == 0 || progress == 1) return 0;
  return progress < 0.5 ? progress * 2 : (1 - progress) * 2;
}
