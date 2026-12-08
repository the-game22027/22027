import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/core/design/components/match_buttons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/arena/presentation/widgets/battle_hold_players.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_hold.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_view_model.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/server_clock_ticker.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Between rounds (`08` §2.5), over every game: the next round starts when every player taps
/// «نكمل», or when the big clock runs out. Each player shows whether he is ready.
class BattleHoldBar extends ConsumerWidget {
  const BattleHoldBar({required this.battle, required this.hold, super.key});

  final BattleState battle;
  final BattleHold hold;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final isReady = hold.readyParticipantIds.contains(battle.youParticipantId);
    return Container(
      padding: EdgeInsetsDirectional.fromSTEB(
        MatchSpacing.large,
        MatchSpacing.large,
        MatchSpacing.large,
        MatchSpacing.large + MediaQuery.paddingOf(context).bottom,
      ),
      decoration: const BoxDecoration(
        color: NightMatchColors.card,
        border: Border(top: BorderSide(color: NightMatchColors.line)),
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(MatchRadius.sheet),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.battleHoldTitle(hold.nextRoundNo),
                  style: context.matchText.label.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              ServerClockTicker(
                builder: (context, serverNow) {
                  final left = countSecondsLeft(hold.deadlineAt, serverNow);
                  return Text(
                    formatClock(left),
                    style: context.matchText.digits.copyWith(
                      fontSize: 34,
                      height: 1,
                      color: left <= 10
                          ? NightMatchColors.wrong
                          : NightMatchColors.ink,
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: MatchSpacing.small),
          BattleHoldPlayers(battle: battle, hold: hold),
          const SizedBox(height: MatchSpacing.medium),
          AccentButton(
            label: isReady ? l10n.battleHoldWaiting : l10n.battleHoldContinue,
            onPressed: isReady
                ? null
                : () => ref
                      .read(battleSessionProvider.notifier)
                      .continueToNextRound(),
          ),
          const SizedBox(height: MatchSpacing.tiny),
          Text(
            l10n.battleHoldAutoStart,
            textAlign: TextAlign.center,
            style: context.matchText.caption.copyWith(fontSize: 11.5),
          ),
        ],
      ),
    );
  }
}
