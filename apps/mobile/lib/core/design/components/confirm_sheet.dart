import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/match_buttons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// Asks before something that costs the player (leaving the queue, a room, a battle): a title, a
/// line, the accent way to stay and the quiet way to go. True when the player goes.
Future<bool> askToConfirm(
  BuildContext context, {
  required String title,
  required String body,
  required String stayLabel,
  required String goLabel,
}) async {
  final goes = await showModalBottomSheet<bool>(
    context: context,
    backgroundColor: NightMatchColors.card,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) => SafeArea(
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          MatchSpacing.extraLarge,
          14,
          MatchSpacing.extraLarge,
          MatchSpacing.huge,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: NightMatchColors.line,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              title,
              style: context.matchText.headline.copyWith(fontSize: 28),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 14),
            Text(
              body,
              style: context.matchText.body.copyWith(
                fontSize: 15,
                color: NightMatchColors.muted,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 14),
            AccentButton(
              label: stayLabel,
              onPressed: () => Navigator.of(context).pop(false),
            ),
            const SizedBox(height: 14),
            SecondaryButton(
              label: goLabel,
              onPressed: () => Navigator.of(context).pop(true),
            ),
          ],
        ),
      ),
    ),
  );
  return goes ?? false;
}
