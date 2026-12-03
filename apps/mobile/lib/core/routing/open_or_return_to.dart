import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// Opening a screen that two screens open from each other (account and settings) must never
/// stack a second copy: with `push` the player can go account → settings → account → settings
/// for as long as they like, and every round keeps two more screens and their state alive.
extension OpenOrReturnTo on BuildContext {
  /// Goes to [location]. When that screen is already open below the current one, it pops back to
  /// it instead of pushing a copy, so the stack never holds the same screen twice.
  void openOrReturnTo(String location) {
    final router = GoRouter.of(this);
    final stack = router.routerDelegate.currentConfiguration.matches;
    final indexOfOpenScreen = stack.lastIndexWhere(
      (match) => match.matchedLocation == location,
    );
    if (indexOfOpenScreen == -1) {
      router.push(location);
      return;
    }
    final screensAbove = stack.length - 1 - indexOfOpenScreen;
    for (var popped = 0; popped < screensAbove && router.canPop(); popped++) {
      router.pop();
    }
  }
}
