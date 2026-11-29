import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/server_clock_ticker.dart';
import 'package:the_game/features/battles/games/lineup/domain/models/lineup_round.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Splits a server `LINEUP` title into the team heading and the match subtitle (`08 §14.4`).
({String heading, String? subtitle}) splitLineupTitle(
  String rawTitle,
  AppLocalizations l10n,
) {
  for (final separator in const [' · ', ' أمام ', ' against ', '، ', ', ']) {
    final index = rawTitle.indexOf(separator);
    if (index > 0) {
      final team = rawTitle.substring(0, index).trim();
      final rest = separator == ' أمام ' || separator == ' against '
          ? rawTitle.substring(index).trim()
          : rawTitle.substring(index + separator.length).trim();
      return (
        heading: l10n.lineupTeamHeading(team),
        subtitle: rest.isEmpty ? null : rest,
      );
    }
  }
  return (heading: rawTitle, subtitle: null);
}

/// Translates a `LINEUP` role code or line (`08 §14.4`) into the player's language.
String translateLineupRole(LineupSlotSpec spec, AppLocalizations l10n) =>
    switch (spec.role?.toUpperCase()) {
      'GK' => l10n.lineupRoleGk,
      'LB' => l10n.lineupRoleLb,
      'CB' => l10n.lineupRoleCb,
      'RB' => l10n.lineupRoleRb,
      'DM' => l10n.lineupRoleDm,
      'CM' => l10n.lineupRoleCm,
      'AM' => l10n.lineupRoleAm,
      'LM' => l10n.lineupRoleLm,
      'RM' => l10n.lineupRoleRm,
      'LW' => l10n.lineupRoleLw,
      'RW' => l10n.lineupRoleRw,
      'SS' => l10n.lineupRoleSs,
      'CF' => l10n.lineupRoleCf,
      _ => switch (spec.line.toUpperCase()) {
        'GK' => l10n.lineupRoleGk,
        'DEF' => l10n.lineupRoleDef,
        'MID' => l10n.lineupRoleMid,
        'FWD' => l10n.lineupRoleFwd,
        _ => spec.line,
      },
    };

/// Formats `1:00` or `0:38` in Western digits as on `LineupPlay.dc.html`.
String formatLineupClock(int seconds) =>
    '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';

/// The top match card of `LineupPlay.dc.html`: team, match line, round timer and hint status.
class LineupMatchHeader extends StatelessWidget {
  const LineupMatchHeader({
    required this.title,
    required this.isDone,
    this.roundDeadlineAt,
    this.hasHintsScheduled = false,
    this.areHintsOut = false,
    super.key,
  });

  final String title;
  final bool isDone;
  final DateTime? roundDeadlineAt;
  final bool hasHintsScheduled;
  final bool areHintsOut;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final parts = splitLineupTitle(title, l10n);
    final hintStatus = isDone
        ? l10n.lineupHintsDone
        : areHintsOut
        ? l10n.lineupHintsOut
        : hasHintsScheduled
        ? l10n.lineupHintsScheduled
        : '';
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: MatchSpacing.medium,
        vertical: MatchSpacing.small,
      ),
      decoration: BoxDecoration(
        color: NightMatchColors.card,
        borderRadius: BorderRadius.circular(MatchRadius.medium),
        border: Border.all(color: NightMatchColors.line),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  parts.heading,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.matchText.label.copyWith(fontSize: 15),
                ),
                if (parts.subtitle != null)
                  Text(
                    parts.subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.matchText.caption.copyWith(fontSize: 11.5),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          ServerClockTicker(
            builder: (context, serverNow) {
              final seconds = isDone || roundDeadlineAt == null
                  ? 0
                  : countSecondsLeft(roundDeadlineAt!, serverNow);
              final isUrgent = !isDone && seconds <= 10;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    formatLineupClock(seconds),
                    style: context.matchText.digits.copyWith(
                      fontSize: 20,
                      color: isUrgent
                          ? NightMatchColors.wrong
                          : NightMatchColors.ink,
                    ),
                  ),
                  if (hintStatus.isNotEmpty)
                    Text(
                      hintStatus,
                      style: context.matchText.caption.copyWith(fontSize: 10.5),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
