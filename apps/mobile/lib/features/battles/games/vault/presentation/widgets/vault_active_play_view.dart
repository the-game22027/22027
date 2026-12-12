import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/components/pill.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_bar_of_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_players.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_scaffold.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/feedback/pop_in.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/server_clock_ticker.dart';
import 'package:the_game/features/battles/games/vault/domain/models/vault_round.dart';
import 'package:the_game/features/battles/games/vault/presentation/widgets/vault_code_plate.dart';
import 'package:the_game/features/battles/games/vault/presentation/widgets/vault_keypad.dart';
import 'package:the_game/features/battles/games/vault/presentation/widgets/vault_lock_switch.dart';
import 'package:the_game/features/battles/games/vault/presentation/widgets/vault_lockout_panel.dart';
import 'package:the_game/features/battles/games/vault/presentation/widgets/vault_questions_list.dart';
import 'package:the_game/features/battles/games/vault/presentation/widgets/vault_world.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Live playing scaffold for an active [VaultRound] driven by the server clock.
class VaultActivePlayView extends StatelessWidget {
  const VaultActivePlayView({
    required this.battle,
    required this.round,
    required this.slots,
    required this.activeSlot,
    required this.isSubmitting,
    required this.onSelectSlot,
    required this.onDigit,
    required this.onBackspace,
    required this.onNextSlot,
    required this.onSubmit,
    super.key,
  });

  final BattleState battle;
  final VaultRound round;
  final List<String> slots;
  final int activeSlot;
  final bool isSubmitting;
  final ValueChanged<int> onSelectSlot;
  final ValueChanged<String> onDigit;
  final VoidCallback onBackspace;
  final VoidCallback onNextSlot;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final leakedByPos = {
      for (final leak in round.leakedAnswers) leak.position: leak.answer,
    };
    final leakedSet = leakedByPos.keys.toSet();
    final rival = findRivalPlayer(battle);
    final yourTries = round.triesByParticipant[battle.youParticipantId] ?? 0;
    final rivalTries = rival == null
        ? 0
        : round.triesByParticipant[rival.participantId] ?? 0;
    final canSubmit =
        slots.length == round.slotCount &&
        slots.every((s) => int.tryParse(s) != null);

    return ServerClockSelector<(int, int, int?)>(
      select: (serverNow) => (
        round.yourLockedUntil == null
            ? 0
            : countSecondsLeft(round.yourLockedUntil!, serverNow),
        countSecondsLeft(round.roundDeadlineAt, serverNow),
        round.nextLeakAt == null
            ? null
            : countSecondsLeft(round.nextLeakAt!, serverNow),
      ),
      builder: (context, seconds) {
        final (lockedLeft, roundLeft, leakLeft) = seconds;
        final isLocked = lockedLeft > 0;
        final roundClock = formatClock(roundLeft);
        final leakLine = leakLeft == null
            ? l10n.vaultAllLeaksShown
            : round.leakedAnswers.isEmpty
            ? l10n.vaultNextLeakIn(formatClock(leakLeft))
            : l10n.vaultMoreLeakIn(formatClock(leakLeft));

        return BattleScaffold(
          world: VaultWorld(mode: isLocked ? VaultMode.locked : VaultMode.play),
          bar: BattleBarOfState(battle: battle),
          body: ListView(
            padding: EdgeInsetsDirectional.fromSTEB(
              MatchSpacing.extraLarge,
              round.leakedAnswers.isNotEmpty
                  ? MatchSpacing.extraLarge
                  : MatchSpacing.medium,
              MatchSpacing.extraLarge,
              MatchSpacing.large + MediaQuery.paddingOf(context).bottom,
            ),
            children: [
              VaultCodePlate(
                values: slots,
                leakedPositions: leakedSet,
                activeSlot: activeSlot,
                isLocked: isLocked,
                roundClock: roundClock,
                leakLine: leakLine,
                latestLeakedPosition: round.leakedAnswers.isEmpty
                    ? null
                    : round.leakedAnswers.last.position,
                wrongCodeSignal: round.yourLockedUntil,
                onSelectSlot: onSelectSlot,
              ),
              const SizedBox(height: MatchSpacing.medium),
              VaultQuestionsList(
                questions: round.questions,
                leakedByPosition: leakedByPos,
                activeSlot: activeSlot,
                isLocked: isLocked,
                onSelectSlot: onSelectSlot,
              ),
              const SizedBox(height: MatchSpacing.medium),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.vaultYourWrongTries(yourTries),
                    style: context.matchText.caption,
                  ),
                  if (rival != null && rivalTries > 0)
                    // Pops again with each of the rival's wrong tries.
                    PopIn(
                      key: ValueKey(rivalTries),
                      child: Pill(
                        label: l10n.vaultRivalTries(
                          rival.displayName,
                          rivalTries,
                        ),
                        color: NightMatchColors.rival,
                        dotColor: NightMatchColors.rival,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: MatchSpacing.medium),
              VaultLockSwitch(
                isLocked: isLocked,
                lockoutPanel: VaultLockoutPanel(secondsLeft: lockedLeft),
                keypad: VaultKeypad(
                  slotCount: round.slotCount,
                  canSubmit: canSubmit,
                  isSubmitting: isSubmitting,
                  onDigit: onDigit,
                  onBackspace: onBackspace,
                  onNextSlot: onNextSlot,
                  onSubmit: onSubmit,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
