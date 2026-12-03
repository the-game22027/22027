import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/world_look.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_view_model.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/answer_bar.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_bar_of_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_players.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_scaffold.dart';
import 'package:the_game/features/battles/games/high_press/domain/models/high_press_round.dart';
import 'package:the_game/features/battles/games/high_press/domain/models/press_card.dart';
import 'package:the_game/features/battles/games/high_press/presentation/actions/high_press_actions.dart';
import 'package:the_game/features/battles/games/high_press/presentation/widgets/high_press_my_turn_panel.dart';
import 'package:the_game/features/battles/games/high_press/presentation/widgets/high_press_pot_bar.dart';
import 'package:the_game/features/battles/games/high_press/presentation/widgets/high_press_result_view.dart';
import 'package:the_game/features/battles/games/high_press/presentation/widgets/high_press_reveal_reader.dart';
import 'package:the_game/features/battles/games/high_press/presentation/widgets/high_press_stack_section.dart';
import 'package:the_game/features/battles/games/high_press/presentation/widgets/high_press_waiting_and_prove.dart';
import 'package:the_game/features/battles/games/high_press/presentation/widgets/high_press_world.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Live screen of `HIGH_PRESS` (الضغط العالي, `PressPlay.dc.html` & `PressResult.dc.html`).
class HighPressScreen extends ConsumerWidget {
  const HighPressScreen({required this.battle, super.key});

  final BattleState battle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final youId = battle.youParticipantId;
    final rivalName = findRivalPlayer(battle)?.displayName ?? '';
    final current = battle.currentRound;
    if (current is HighPressRound) {
      return _buildLiveRound(context, ref, l10n, current, youId, rivalName);
    }
    final lastEnded = battle.finishedRounds.lastOrNull;
    final revealed = lastEnded == null
        ? null
        : tryReadHighPressReveal(ended: lastEnded, youId: youId);
    if (revealed == null) {
      return BattleScaffold(
        world: const HighPressWorld(mode: HighPressMode.calm),
        bar: BattleBarOfState(battle: battle),
        body: const SizedBox.shrink(),
      );
    }
    return BattleScaffold(
      world: HighPressWorld(
        mode: revealed.didIWin ? HighPressMode.win : HighPressMode.lose,
        depth: revealed.checks.length.clamp(1, 5),
      ),
      bar: BattleBarOfState(battle: battle),
      body: HighPressResultView(
        round: revealed,
        youId: youId,
        rivalName: rivalName,
      ),
    );
  }

  Widget _buildLiveRound(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    HighPressRound round,
    String youId,
    String rivalName,
  ) {
    final actions = ref.read(battleSessionProvider.notifier).highPress;
    final isProving = round.phase == HighPressPhase.proving;
    final isMyTurn = !isProving && round.turnParticipantId == youId;
    final iAmProving = isProving && round.proof?.proverId == youId;
    final maxDepth =
        round.maxDepth ?? (round.pots.isNotEmpty ? round.pots.length : 5);
    final worldMode = isProving
        ? HighPressMode.prove
        : isMyTurn
        ? HighPressMode.myTurn
        : HighPressMode.rivalTurn;
    final (phaseLabel, phaseBg, phaseFg) = isProving
        ? (
            l10n.highPressPhaseProve,
            NightMatchColors.ink,
            NightMatchColors.pitchNight,
          )
        : isMyTurn
        ? (
            l10n.highPressPhaseMyTurn,
            NightMatchColors.accent,
            NightMatchColors.onAccent,
          )
        : (
            l10n.highPressPhaseRivalTurn(rivalName),
            NightMatchColors.rival,
            NightMatchColors.pitchNight,
          );
    final proveWindowMs =
        (battle.publicConfig['proveMs'] as num?)?.toInt() ?? 15000;

    return BattleScaffold(
      world: HighPressWorld(
        mode: worldMode,
        depth: round.depth,
        presence: WorldPresence.faint,
      ),
      bar: BattleBarOfState(battle: battle),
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
            HighPressPotBar(
              phaseLabel: phaseLabel,
              phaseBg: phaseBg,
              phaseFg: phaseFg,
              pots: round.pots.isEmpty ? const [6, 10, 16, 24, 34] : round.pots,
              depth: round.depth,
              deadline: isProving
                  ? round.proveDeadlineAt
                  : round.turnDeadlineAt,
            ),
            const SizedBox(height: 10),
            HighPressStackSection(
              stack: round.stack,
              pots: round.pots.isEmpty ? const [6, 10, 16, 24, 34] : round.pots,
              maxDepth: maxDepth,
              youId: youId,
              rivalName: rivalName,
            ),
            const SizedBox(height: MatchSpacing.medium),
            if (isMyTurn)
              HighPressMyTurnPanel(
                round: round,
                youId: youId,
                rivalName: rivalName,
                maxDepth: maxDepth,
                onStackCard: actions.stack,
                onChallenge: actions.challenge,
                onClaim: actions.claim,
              )
            else if (!isProving)
              HighPressRivalTurnCard(rivalName: rivalName)
            else
              HighPressProvingCard(
                kind: round.proof?.kind ?? PressProofKind.challenge,
                iAmProving: iAmProving,
                rivalName: rivalName,
                pot: round.pot,
              ),
          ],
        ),
      ),
      answerBar: iAmProving
          ? AnswerBar(
              prompt: l10n.highPressProvePrompt,
              placeholder: l10n.highPressProvePlaceholder,
              sendLabel: l10n.highPressProveSend,
              deadline: round.proveDeadlineAt,
              totalTime: Duration(milliseconds: proveWindowMs),
              onSubmitted: actions.prove,
            )
          : null,
    );
  }
}
