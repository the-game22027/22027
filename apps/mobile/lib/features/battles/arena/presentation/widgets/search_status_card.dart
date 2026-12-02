import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/solid_card.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/server_clock_ticker.dart';
import 'package:the_game/features/battles/lobby/domain/events/lobby_events.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// How long the search has run, on the server clock, and when a bot comes in (DEC-39). Before
/// the server confirms the ticket, it just says it is looking.
class SearchStatusCard extends StatelessWidget {
  const SearchStatusCard({required this.ticket, super.key});

  final MatchmakingQueued? ticket;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SolidCard(
      isHighlighted: true,
      child: ServerClockTicker(
        builder: (context, serverNow) {
          final queuedAt = ticket?.queuedAt;
          final botAt = ticket?.botFallbackAt;
          final elapsed = queuedAt == null
              ? 0
              : serverNow.difference(queuedAt).inSeconds.clamp(0, 5999);
          final botSecondsLeft = botAt == null
              ? null
              : countSecondsLeft(botAt, serverNow);
          final isBotTime = botSecondsLeft == 0;
          return Semantics(
            liveRegion: true,
            child: Column(
              children: [
                Text(
                  formatClock(elapsed),
                  style: context.matchText.digits.copyWith(
                    fontSize: 36,
                    color: NightMatchColors.accent,
                  ),
                ),
                const SizedBox(height: MatchSpacing.small),
                Text(
                  isBotTime
                      ? l10n.battleSearchingBotNow
                      : l10n.battleSearchingTitle,
                  style: context.matchText.title,
                  textAlign: TextAlign.center,
                ),
                if (botSecondsLeft != null) ...[
                  const SizedBox(height: MatchSpacing.small),
                  Text(
                    isBotTime
                        ? l10n.battleSearchingBotNowHint
                        : l10n.battleSearchingBotSoon(botSecondsLeft),
                    style: context.matchText.caption,
                    textAlign: TextAlign.center,
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}
