import 'package:flutter/material.dart';

/// The skeleton of every battle screen (`docs/design/README.md`): the game's world behind, the
/// top bar, the round in the middle on solid cards, and the answer bar for typed answers.
/// Players learn it once; a game only supplies [world] and [body].
class BattleScaffold extends StatelessWidget {
  const BattleScaffold({
    required this.world,
    required this.bar,
    required this.body,
    this.answerBar,
    super.key,
  });

  /// A `GameWorld`, faint during a timed turn.
  final Widget world;
  final Widget bar;
  final Widget body;
  final Widget? answerBar;

  @override
  Widget build(BuildContext context) => Scaffold(
    resizeToAvoidBottomInset: true,
    body: Stack(
      children: [
        Positioned.fill(child: world),
        Column(
          children: [
            bar,
            Expanded(child: body),
            ?answerBar,
          ],
        ),
      ],
    ),
  );
}
