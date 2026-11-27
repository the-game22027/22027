import 'dart:ui';

/// How a game world looks in one state: the numbers its painter reads. Each world has its own
/// look class, so a world names exactly the layers it has.
abstract interface class WorldLook<T extends WorldLook<T>> {
  /// The look [progress] of the way from this one to [target] (0 = this, 1 = [target]).
  T blendTowards(T target, double progress);
}

/// How strongly a world shows behind a screen (`docs/design/README.md`, Worlds in Flutter).
enum WorldPresence {
  /// Intro and result screens.
  full(1),

  /// A timed turn: the world fades behind the solid cards.
  faint(0.55);

  const WorldPresence(this.opacity);

  final double opacity;
}

/// [from] blended towards [to]; for the number fields of a look.
double blendNumber(double from, double to, double progress) =>
    lerpDouble(from, to, progress)!;

/// [from] blended towards [to]; for the colour fields of a look.
Color blendColor(Color from, Color to, double progress) =>
    Color.lerp(from, to, progress)!;
