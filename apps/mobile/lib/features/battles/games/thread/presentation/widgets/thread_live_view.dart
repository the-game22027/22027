import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/world_look.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/answer_bar.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_bar_of_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_players.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_scaffold.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/server_clock_ticker.dart';
import 'package:the_game/features/battles/games/thread/domain/models/thread_round.dart';
import 'package:the_game/features/battles/games/thread/presentation/widgets/thread_feed.dart';
import 'package:the_game/features/battles/games/thread/presentation/widgets/thread_jump_control.dart';
import 'package:the_game/features/battles/games/thread/presentation/widgets/thread_path_row.dart';
import 'package:the_game/features/battles/games/thread/presentation/widgets/thread_race_strip.dart';
import 'package:the_game/features/battles/games/thread/presentation/widgets/thread_rival_line.dart';
import 'package:the_game/features/battles/games/thread/presentation/widgets/thread_room_card.dart';
import 'package:the_game/features/battles/games/thread/presentation/widgets/thread_world.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// A thread being raced (`ThreadPlay`, its open states: opening, room 2, locked, rival ahead,
/// jump). Everything shown is the server's: rooms, questions, lockouts and the clock.
class ThreadLiveView extends StatelessWidget {
  const ThreadLiveView({
    required this.battle,
    required this.round,
    required this.memory,
    required this.feed,
    required this.onAnswer,
    required this.onJump,
    super.key,
  });

  final BattleState battle;
  final ThreadRound round;
  final ThreadRoundMemory memory;

  /// Null before anything happened this thread.
  final ThreadFeed? feed;
  final ValueChanged<String> onAnswer;
  final VoidCallback? onJump;

  @override
  Widget build(BuildContext context) {
    final youId = battle.youParticipantId;
    final rival = findRivalPlayer(battle);
    final rivalId = rival?.participantId ?? '';
    int secondsUntil(DateTime? until, DateTime serverNow) =>
        until == null ? 0 : countSecondsLeft(until, serverNow);
    return ServerClockSelector<(int, int)>(
      select: (serverNow) => (
        secondsUntil(round.yourLockedUntil, serverNow),
        secondsUntil(round.lockedUntilByParticipant[rivalId], serverNow),
      ),
      builder: (context, locks) {
        final (lockLeft, rivalLockLeft) = locks;
        final l10n = AppLocalizations.of(context);
        final myRoom = round.roomsByParticipant[youId] ?? 0;
        final rivalRoom = round.roomsByParticipant[rivalId] ?? 0;
        final room = round.yourRoom;
        final isLocked = lockLeft > 0;
        final isJumping = room?.isJumping ?? false;
        final ladder = readLockoutSeconds(battle.publicConfig);
        final roundMs = battle.publicConfig['roundMs'];
        final target = battle.publicConfig['targetScore'];
        final shownFeed =
            feed ?? ThreadFeed(l10n.threadFeedStart, ThreadFeedTone.muted);
        final mode = isLocked
            ? ThreadMode.wrong
            : isJumping
            ? ThreadMode.jump
            : shownFeed.tone == ThreadFeedTone.right
            ? ThreadMode.right
            : ThreadMode.play;
        final answerRoom = (room?.room ?? myRoom) + (isJumping ? 2 : 1);
        return BattleScaffold(
          world: ThreadWorld(
            mode: mode,
            myRoom: myRoom,
            rivalRoom: rivalRoom,
            presence: WorldPresence.faint,
          ),
          bar: BattleBarOfState(
            battle: battle,
            roundLabel: target is num
                ? l10n.threadRoundLabel(round.roundNo, target.toInt())
                : null,
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsetsDirectional.fromSTEB(
              MatchSpacing.screenGutter,
              MatchSpacing.tiny,
              MatchSpacing.screenGutter,
              MatchSpacing.medium,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ThreadRaceStrip(
                  roomCount: round.roomCount,
                  myRoom: myRoom,
                  rivalRoom: rivalRoom,
                  rivalName: rival?.displayName ?? '',
                  deadline: round.roundDeadlineAt,
                ),
                const SizedBox(height: MatchSpacing.small),
                ThreadPathRow(
                  passedRooms: myRoom.clamp(0, round.roomCount),
                  typedByRoom: memory.typedByRoom,
                  jumpedFromRoom: round.yourJumpedFromRoom,
                ),
                const SizedBox(height: MatchSpacing.small),
                if (room != null) ...[
                  ThreadRoomCard(
                    room: room,
                    roomCount: round.roomCount,
                    lockSecondsLeft: lockLeft,
                    nextLockSeconds: findLockoutSeconds(
                      ladder,
                      memory.wrongAnswers,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ThreadJumpControl(
                    hasJumpLeft: round.jumpsLeft > 0,
                    isJumping: isJumping,
                    isLastRoom: room.room >= round.roomCount - 1,
                    onJump: isLocked ? null : onJump,
                  ),
                  const SizedBox(height: 10),
                ],
                ThreadRivalLine(
                  rivalName: rival?.displayName ?? '',
                  rivalRoom: rivalRoom,
                  roomCount: round.roomCount,
                  lockSecondsLeft: rivalLockLeft,
                  wrongAnswers: round.wrongAnswersByParticipant[rivalId] ?? 0,
                ),
                const SizedBox(height: MatchSpacing.small),
                ThreadFeedLine(feed: shownFeed),
              ],
            ),
          ),
          answerBar: room == null
              ? null
              : AnswerBar(
                  prompt: isLocked
                      ? l10n.threadBarPromptLocked
                      : isJumping
                      ? l10n.threadBarPromptJump(answerRoom)
                      : l10n.threadBarPrompt(answerRoom),
                  placeholder: l10n.threadBarPlaceholder,
                  sendLabel: isLocked
                      ? l10n.threadBarLocked
                      : l10n.threadBarSend,
                  isEnabled: !isLocked,
                  accent: isLocked
                      ? NightMatchColors.wrong
                      : NightMatchColors.accent,
                  deadline: round.roundDeadlineAt,
                  totalTime: roundMs is num
                      ? Duration(milliseconds: roundMs.toInt())
                      : null,
                  onSubmitted: onAnswer,
                ),
        );
      },
    );
  }
}
