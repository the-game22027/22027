/// Small facts a screen keeps for as long as its route lives, in the route's [PageStorage]. They
/// outlive a widget that is rebuilt from scratch (the battle host rebuilds the game screen when
/// the «نكمل» hold opens) and leave with the route.
library;

import 'package:flutter/widgets.dart';

/// What [rememberInRoute] kept under [key] on this route, or null.
Object? recallFromRoute(BuildContext context, String key) =>
    PageStorage.maybeOf(context)?.readState(context, identifier: key);

void rememberInRoute(BuildContext context, String key, Object? value) =>
    PageStorage.maybeOf(context)?.writeState(context, value, identifier: key);

/// True the first time [momentKey] (one server event, such as a round's result) shows on this
/// route, false after: its haptic and entrance animation play once, not again each time the
/// screen is rebuilt.
bool claimFirstShowOfMoment(BuildContext context, String momentKey) {
  final key = 'shown:$momentKey';
  if (recallFromRoute(context, key) == true) return false;
  rememberInRoute(context, key, true);
  return true;
}
