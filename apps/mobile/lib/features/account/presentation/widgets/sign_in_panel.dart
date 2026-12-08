import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// The card at the bottom of `SignIn.dc.html` that holds every way in; it reaches the screen's
/// edges and keeps its content above the home indicator.
class SignInPanel extends StatelessWidget {
  const SignInPanel({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      color: NightMatchColors.card,
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(MatchRadius.sheet),
      ),
      border: Border(top: BorderSide(color: NightMatchColors.faintLine)),
    ),
    child: SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: MatchSpacing.large),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          MatchSpacing.screenGutter,
          MatchSpacing.large,
          MatchSpacing.screenGutter,
          0,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      ),
    ),
  );
}
