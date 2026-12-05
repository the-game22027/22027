import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:the_game/core/design/components/back_icon_button.dart';
import 'package:the_game/core/routing/app_routes.dart';

/// Top bar of the match details screen: only the back button so the league banner below gets the
/// full width of the screen without truncation.
class MatchDetailsTopBar extends StatelessWidget {
  const MatchDetailsTopBar({super.key});

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: BackIconButton(
      onPressed: () =>
          context.canPop() ? context.pop() : context.go(AppRoutes.home),
    ),
  );
}
