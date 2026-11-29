import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/screen_header.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/worlds/pitch_world.dart';
import 'package:the_game/core/design/worlds/world_look.dart';
import 'package:the_game/core/design/worlds/world_scaffold.dart';

/// The frame both password screens share: back button, a big title, the fields that scroll,
/// and the main button with its link pinned to the bottom (above the keyboard when it is open).
class PasswordFormLayout extends StatelessWidget {
  const PasswordFormLayout({
    required this.title,
    required this.fields,
    required this.actions,
    super.key,
  });

  final String title;
  final List<Widget> fields;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => Scaffold(
    resizeToAvoidBottomInset: false,
    body: PitchWorld(
      presence: WorldPresence.faint,
      child: KeyboardInsetPadding(
        child: AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const ScreenHeader(title: ''),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: MatchSpacing.screenGutter,
                  ),
                  children: [
                    Text(
                      title,
                      style: context.matchText.headlineLarge.copyWith(
                        fontSize: 36,
                        height: 1.2,
                      ),
                    ),
                    for (final field in fields) ...[
                      const SizedBox(height: MatchSpacing.large),
                      field,
                    ],
                  ],
                ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    MatchSpacing.screenGutter,
                    MatchSpacing.medium,
                    MatchSpacing.screenGutter,
                    MatchSpacing.small,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: actions,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
