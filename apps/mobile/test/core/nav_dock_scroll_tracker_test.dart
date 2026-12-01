import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/core/navigation/nav_dock_scroll_tracker.dart';

void main() {
  late NavDockScrollTracker tracker;

  setUp(() => tracker = NavDockScrollTracker());

  test(
    'scrolling down far enough shrinks the bar, scrolling back up restores it',
    () {
      expect(tracker.follow(pixels: 100, delta: 6), isFalse);
      expect(tracker.follow(pixels: 112, delta: 12), isTrue);
      // A small move back changes nothing yet.
      expect(tracker.follow(pixels: 108, delta: -4), isTrue);
      expect(tracker.follow(pixels: 90, delta: -18), isFalse);
    },
  );

  test('a page near its top always has the full bar', () {
    tracker.follow(pixels: 200, delta: 40);
    expect(tracker.isCompact, isTrue);
    expect(tracker.follow(pixels: 10, delta: -190), isFalse);
  });

  test('a change of direction starts counting again', () {
    tracker.follow(pixels: 100, delta: 10);
    tracker.follow(pixels: 95, delta: -5);
    // The 10 down no longer counts: 12 more is not enough with the back-step in between.
    expect(tracker.follow(pixels: 107, delta: 12), isFalse);
    expect(tracker.follow(pixels: 120, delta: 13), isTrue);
  });

  test('switching tab starts with the full bar', () {
    tracker.follow(pixels: 300, delta: 50);
    tracker.reset();
    expect(tracker.isCompact, isFalse);
  });
}
