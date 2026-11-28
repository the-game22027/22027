import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/world_look.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/answer_bar.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_bar_of_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_players.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_scaffold.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/server_clock_ticker.dart';
import 'package:the_game/features/battles/games/lineup/domain/events/lineup_events.dart';
import 'package:the_game/features/battles/games/lineup/domain/models/lineup_round.dart';
import 'package:the_game/features/battles/games/lineup/presentation/widgets/dressing_room_world.dart';
import 'package:the_game/features/battles/games/lineup/presentation/widgets/lineup_event_feed.dart';
import 'package:the_game/features/battles/games/lineup/presentation/widgets/lineup_feed_bar.dart';
import 'package:the_game/features/battles/games/lineup/presentation/widgets/lineup_match_header.dart';
import 'package:the_game/features/battles/games/lineup/presentation/widgets/lineup_pitch_card.dart';
import 'package:the_game/features/battles/games/lineup/presentation/widgets/lineup_pitch_slot_node.dart';
import 'package:the_game/features/battles/games/lineup/presentation/widgets/lineup_shown_and_feed.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Live open-round body & answer bar for `LineupScreen` (`LineupPlay.dc.html`).
class LineupLiveRoundView extends StatelessWidget {
  const LineupLiveRoundView({
    required this.battle,
    required this.round,
    required this.scoring,
    required this.wrongAccusations,
    required this.onSubmitted,
    this.latestEvent,
    this.rejectionFeed,
    super.key,
  });

  final BattleState battle;
  final LineupRound round;
  final LineupScoringConfig scoring;
  final Map<String, int> wrongAccusations;
  final ValueChanged<String> onSubmitted;
  final LineupEvent? latestEvent;
  final LineupFeedEntry? rejectionFeed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final youId = battle.youParticipantId;
    final rival = findRivalPlayer(battle);
    final rivalName = rival?.displayName ?? '';
    return ServerClockTicker(
      builder: (context, serverNow) {
        final isLocked =
            round.yourLockedUntil != null &&
            serverNow.isBefore(round.yourLockedUntil!);
        final mineCount = round.slots.where((s) => s.placedBy == youId).length;
        final rivalCount = round.slots
            .where((s) => s.placedBy != null && s.placedBy != youId)
            .length;
        final eventFeed = latestEvent == null
            ? null
            : describeLineupEventFeed(
                event: latestEvent!,
                youId: youId,
                rivalName: rivalName,
                scoring: scoring,
                l10n: l10n,
              );
        final feed =
            rejectionFeed ??
            eventFeed ??
            describeRoundStateFeed(
              round: round,
              youId: youId,
              rivalName: rivalName,
              isLockedOut: isLocked,
              scoring: scoring,
              l10n: l10n,
            );
        final worldMode = isLocked
            ? DressingRoomMode.wrong
            : round.fake != null
            ? DressingRoomMode.unmasked
            : DressingRoomMode.play;
        final mePts = computeLiveRoundPoints(
          round: round,
          participantId: youId,
          scoring: scoring,
          wrongAccusationsCount: wrongAccusations[youId] ?? 0,
        );
        final rivalPts = rival == null
            ? 0
            : computeLiveRoundPoints(
                round: round,
                participantId: rival.participantId,
                scoring: scoring,
                wrongAccusationsCount:
                    wrongAccusations[rival.participantId] ?? 0,
              );
        return BattleScaffold(
          world: DressingRoomWorld(
            mode: worldMode,
            mine: mineCount,
            rival: rivalCount,
            presence: WorldPresence.faint,
          ),
          bar: BattleBarOfState(battle: battle),
          body: SingleChildScrollView(
            padding: const EdgeInsetsDirectional.fromSTEB(
              MatchSpacing.screenGutter,
              MatchSpacing.small,
              MatchSpacing.screenGutter,
              MatchSpacing.small,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LineupMatchHeader(
                  title: round.title,
                  isDone: false,
                  roundDeadlineAt: round.roundDeadlineAt,
                  hasHintsScheduled: round.hintsAt != null,
                  areHintsOut: round.letters.isNotEmpty,
                ),
                const SizedBox(height: MatchSpacing.small),
                LineupPitchCard(
                  slots: [
                    for (final slot in round.slots)
                      LineupPitchSlotData(
                        line: slot.spec.line,
                        isCaptain: slot.spec.isCaptain,
                        owner: switch (slot.placedBy) {
                          final id? when id == youId => LineupSlotOwner.me,
                          final _? => LineupSlotOwner.rival,
                          null when slot.placed != null =>
                            LineupSlotOwner.shown,
                          null => LineupSlotOwner.none,
                        },
                        label:
                            slot.placed?.name ??
                            translateLineupRole(slot.spec, l10n),
                        hintLetter: round.letters[slot.spec.slot],
                      ),
                  ],
                ),
                const SizedBox(height: MatchSpacing.small),
                LineupShownAndFeed(
                  shown: round.shown,
                  unmaskedFake: round.fake,
                  hasUsedYourAccusation: round.hasUsedYourAccusation,
                  accuseRightPoints: scoring.accuseRight,
                  accuseWrongPenalty: scoring.accuseWrongPenalty,
                  feed: feed,
                  roundMePoints: mePts,
                  roundRivalPoints: rivalPts,
                ),
              ],
            ),
          ),
          answerBar: AnswerBar(
            prompt: isLocked
                ? l10n.lineupLockedPrompt
                : l10n.lineupAnswerPrompt,
            placeholder: l10n.lineupAnswerPlaceholder,
            sendLabel: isLocked
                ? l10n.lineupLockedButton
                : l10n.lineupSendButton,
            isEnabled: !isLocked,
            accent: isLocked ? NightMatchColors.wrong : NightMatchColors.amber,
            deadline: isLocked ? round.yourLockedUntil : round.roundDeadlineAt,
            totalTime: Duration(
              milliseconds: isLocked ? scoring.lockoutMs : scoring.roundMs,
            ),
            onSubmitted: onSubmitted,
          ),
        );
      },
    );
  }
}
