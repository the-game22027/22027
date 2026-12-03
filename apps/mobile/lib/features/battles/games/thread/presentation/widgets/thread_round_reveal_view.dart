import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/world_look.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_bar_of_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_players.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_scaffold.dart';
import 'package:the_game/features/battles/games/thread/domain/models/thread_reveal.dart';
import 'package:the_game/features/battles/games/thread/presentation/widgets/thread_reveal_room_tile.dart';
import 'package:the_game/features/battles/games/thread/presentation/widgets/thread_reveal_texts.dart';
import 'package:the_game/features/battles/games/thread/presentation/widgets/thread_world.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// After a thread (`ThreadPlay`, its `reveal` state): who took it, how it ended, and the whole
/// thread with each room's answer. The server starts the next thread; nothing to tap.
class ThreadRoundRevealView extends StatelessWidget {
  const ThreadRoundRevealView({
    required this.battle,
    required this.reveal,
    this.jumpedFromRoom,
    super.key,
  });

  final BattleState battle;
  final ThreadReveal reveal;
  final int? jumpedFromRoom;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final youId = battle.youParticipantId;
    final rival = findRivalPlayer(battle);
    final rivalId = rival?.participantId ?? '';
    final rivalName = rival?.displayName ?? '';
    final youWon = reveal.winnerIds.contains(youId);
    final isDraw = reveal.winnerIds.isEmpty;
    final accent = youWon
        ? NightMatchColors.right
        : isDraw
        ? NightMatchColors.ink
        : NightMatchColors.wrong;
    final myRoom = reveal.findRoomReachedBy(youId);
    return BattleScaffold(
      world: ThreadWorld(
        mode: youWon
            ? ThreadMode.win
            : isDraw
            ? ThreadMode.calm
            : ThreadMode.lose,
        myRoom: myRoom,
        rivalRoom: reveal.findRoomReachedBy(rivalId),
        // Faint, so the doors near the top never cut through the text on top of them.
        presence: WorldPresence.faint,
      ),
      bar: BattleBarOfState(battle: battle),
      body: SingleChildScrollView(
        padding: EdgeInsetsDirectional.fromSTEB(
          MatchSpacing.screenGutter,
          MatchSpacing.small,
          MatchSpacing.screenGutter,
          MatchSpacing.large + MediaQuery.paddingOf(context).bottom,
        ),
        child: Container(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: 14,
            vertical: MatchSpacing.medium,
          ),
          decoration: BoxDecoration(
            color: NightMatchColors.card,
            borderRadius: BorderRadius.circular(MatchRadius.large),
            border: Border.all(
              color: isDraw
                  ? NightMatchColors.line
                  : accent.withValues(alpha: 0.45),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                liveRegion: true,
                child: Text(
                  describeThreadWinner(reveal, youId, rivalName, l10n),
                  style: context.matchText.headline.copyWith(
                    fontSize: 30,
                    height: 1.1,
                    color: accent,
                  ),
                ),
              ),
              const SizedBox(height: MatchSpacing.small),
              Text(
                describeThreadEnding(
                  reveal,
                  youId: youId,
                  rivalId: rivalId,
                  rivalName: rivalName,
                  l10n: l10n,
                ),
                style: context.matchText.caption.copyWith(
                  fontSize: 12.5,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: MatchSpacing.small),
              for (final room in reveal.rooms) ...[
                ThreadRevealRoomTile(
                  room: room,
                  isReachedByYou: myRoom > room.room,
                  trailing: room.room == jumpedFromRoom
                      ? ThreadRoomTag(
                          label: l10n.threadJumpedTag,
                          background: NightMatchColors.accent.withValues(
                            alpha: 0.16,
                          ),
                          color: NightMatchColors.accent,
                        )
                      : null,
                ),
                const SizedBox(height: 5),
              ],
              const SizedBox(height: MatchSpacing.small),
              Container(
                height: 52,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: NightMatchColors.raised,
                  borderRadius: BorderRadius.circular(MatchRadius.medium),
                  border: Border.all(color: NightMatchColors.line),
                ),
                child: Text(
                  l10n.threadNextThreadSoon,
                  style: context.matchText.button,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
