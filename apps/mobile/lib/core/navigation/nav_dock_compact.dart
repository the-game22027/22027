import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Whether the floating nav bar is shrunk to its icons because the page is scrolled down. The
/// shell sets it; a page that sits above the bar (the leaderboard's "my rank") reads it to follow
/// the bar down.
class NavDockCompactController extends Notifier<bool> {
  @override
  bool build() => false;

  void change({required bool isCompact}) {
    if (state != isCompact) state = isCompact;
  }
}

final navDockCompactProvider = NotifierProvider<NavDockCompactController, bool>(
  NavDockCompactController.new,
);
