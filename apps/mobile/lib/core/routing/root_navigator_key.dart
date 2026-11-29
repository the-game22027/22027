import 'package:flutter/widgets.dart';

/// The key of the app's root navigator. A route that sets it as its `parentNavigatorKey` opens as
/// a whole new screen over the tabs, without the top bar and the nav bar, instead of changing
/// the state of the tab it was opened from (PO, 2026-11-29).
final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');
