import 'package:flutter/widgets.dart';

/// Whether the phone asks for less motion (`MediaQuery.disableAnimations`). Every feedback widget
/// then shows its end state at once: no pop, shake, ring, fade or count (`games-ux-pass.md` §2).
bool isReducedMotionOn(BuildContext context) =>
    MediaQuery.maybeDisableAnimationsOf(context) ?? false;

/// [duration], or none at all when the phone asks for less motion.
Duration findMotionDuration(BuildContext context, Duration duration) =>
    isReducedMotionOn(context) ? Duration.zero : duration;
