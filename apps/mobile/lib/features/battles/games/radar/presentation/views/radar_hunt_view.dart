import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/world_look.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/answer_bar.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_bar_of_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_scaffold.dart';
import 'package:the_game/features/battles/games/radar/domain/models/radar_round.dart';
import 'package:the_game/features/battles/games/radar/presentation/actions/radar_actions.dart';
import 'package:the_game/features/battles/games/radar/presentation/widgets/radar_guess_slot.dart';
import 'package:the_game/features/battles/games/radar/presentation/widgets/radar_reading_grid.dart';
import 'package:the_game/features/battles/games/radar/presentation/widgets/radar_rival_strip.dart';
import 'package:the_game/features/battles/games/radar/presentation/widgets/radar_scout_row.dart';
import 'package:the_game/features/battles/games/radar/presentation/widgets/radar_world.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// `RadarHunt`: type players until one is the one the rival hid (`08` §22.1). Your readings are
/// in full; the rival's radar is colours only. The clock is the server's.
class RadarHuntView extends StatefulWidget {
  const RadarHuntView({
    required this.battle,
    required this.round,
    required this.rivalName,
    required this.actions,
    super.key,
  });

  final BattleState battle;
  final RadarRound round;
  final String rivalName;
  final RadarActions actions;

  @override
  State<RadarHuntView> createState() => _RadarHuntViewState();
}

class _RadarHuntViewState extends State<RadarHuntView> {
  RadarGuessOutcome? _lastOutcome;

  Future<void> _guess(String text) async {
    final outcome = await widget.actions.guessPlayer(text);
    if (mounted) setState(() => _lastOutcome = outcome);
  }

  String? _noticeOf(AppLocalizations l10n) => switch (_lastOutcome) {
    RadarGuessOutcome.notInRecords => l10n.radarNotInRecords,
    RadarGuessOutcome.unknownPlayer => l10n.radarUnknownPlayer,
    RadarGuessOutcome.alreadyGuessed => l10n.radarAlreadyGuessed,
    _ => null,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final round = widget.round;
    final youId = widget.battle.youParticipantId;
    final rivalId = widget.battle.players
        .where((player) => player.participantId != youId)
        .map((player) => player.participantId)
        .firstOrNull;
    final guessesLeft = round.guessesLeftOf(youId);
    final huntMs = (widget.battle.publicConfig['huntMs'] as num?)?.toInt();
    return BattleScaffold(
      world: const RadarWorld(
        mode: RadarMode.hunt,
        presence: WorldPresence.faint,
      ),
      bar: BattleBarOfState(battle: widget.battle),
      body: SingleChildScrollView(
        padding: const EdgeInsetsDirectional.fromSTEB(
          MatchSpacing.screenGutter,
          MatchSpacing.small,
          MatchSpacing.screenGutter,
          MatchSpacing.large,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.radarHuntTitle,
                  style: context.matchText.headline.copyWith(
                    fontSize: 22,
                    height: 1.2,
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        color: NightMatchColors.rival,
                        shape: BoxShape.circle,
                      ),
                      child: SizedBox.square(dimension: 8),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      l10n.radarHuntRivalHunting(widget.rivalName),
                      style: context.matchText.caption,
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: MatchSpacing.medium),
            RadarRivalStrip(
              rivalName: widget.rivalName,
              guesses: rivalId == null ? const [] : round.guessesOf(rivalId),
              maxGuesses: round.maxGuesses,
            ),
            const SizedBox(height: MatchSpacing.medium),
            RadarReadingGrid(guesses: round.guessesOf(youId), axes: round.axes),
            const SizedBox(height: 6),
            RadarGuessSlot(guessesLeft: guessesLeft, notice: _noticeOf(l10n)),
            const SizedBox(height: MatchSpacing.medium),
            RadarScoutRow(
              scoutsLeft: round.scoutsLeft,
              scout: round.scout,
              onUseScout: guessesLeft > 0
                  ? () => widget.actions.useScout()
                  : null,
            ),
          ],
        ),
      ),
      answerBar: AnswerBar(
        prompt: l10n.radarAnswerPrompt(guessesLeft),
        placeholder: l10n.radarAnswerPlaceholder,
        sendLabel: l10n.radarAnswerSend,
        deadline: round.huntDeadlineAt,
        totalTime: Duration(milliseconds: huntMs ?? 75000),
        isEnabled: guessesLeft > 0,
        onSubmitted: _guess,
      ),
    );
  }
}
