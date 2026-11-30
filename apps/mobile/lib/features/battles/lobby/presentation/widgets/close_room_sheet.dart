import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/match_buttons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Asks the host before leaving the lobby: the room closes for everyone in it, who are sent out
/// with a notice (PO, 2026-11-30). Returns true when the host closes it.
Future<bool> askHostToCloseRoom(BuildContext context) async {
  final closes = await showModalBottomSheet<bool>(
    context: context,
    backgroundColor: NightMatchColors.card,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) => const _CloseRoomSheet(),
  );
  return closes ?? false;
}

class _CloseRoomSheet extends StatelessWidget {
  const _CloseRoomSheet();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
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
              l10n.roomCloseAskTitle,
              style: context.matchText.headline.copyWith(fontSize: 28),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 14),
            Text(
              l10n.roomCloseAskBody,
              style: context.matchText.body.copyWith(
                fontSize: 15,
                color: NightMatchColors.muted,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 14),
            AmberButton(
              label: l10n.roomStayButton,
              onPressed: () => Navigator.of(context).pop(false),
            ),
            const SizedBox(height: 14),
            SecondaryButton(
              label: l10n.roomCloseAndLeaveButton,
              onPressed: () => Navigator.of(context).pop(true),
            ),
          ],
        ),
      ),
    );
  }
}
