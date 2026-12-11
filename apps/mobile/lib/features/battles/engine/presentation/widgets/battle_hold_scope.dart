import 'package:flutter/widgets.dart';

/// How tall the between-rounds strip is, so a game screen can stay above it.
abstract final class BattleHoldStripMetrics {
  static const height = 64.0;
  static const avatarSize = 28.0;
  static const entrance = Duration(milliseconds: 200);

  /// The strip plus the space under it (the bottom safe area).
  static double reservedBottomHeight(double bottomSafeArea) =>
      height + bottomSafeArea;
}

/// Tells the game screen how much of its bottom the hold strip covers.
///
/// Zero when no hold is showing. [BattleScaffold] reads it and pads its column.
class BattleHoldScope extends InheritedWidget {
  const BattleHoldScope({
    required this.reservedBottomHeight,
    required super.child,
    super.key,
  });

  final double reservedBottomHeight;

  static double reservedBottomHeightOf(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<BattleHoldScope>()
          ?.reservedBottomHeight ??
      0;

  @override
  bool updateShouldNotify(BattleHoldScope oldWidget) =>
      reservedBottomHeight != oldWidget.reservedBottomHeight;
}
