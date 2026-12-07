import 'package:flutter/material.dart';

import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/world_look.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_command_result.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_bar_of_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_scaffold.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_card.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_round.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_slot.dart';
import 'package:the_game/features/battles/games/forged/presentation/actions/forged_actions.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_bottom_panel.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_card_marks.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_card_view.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_play_body.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_status_strip.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_texts.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_tool_button.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_typing_bar.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_world.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// `ForgedInvestigate` and `ForgedLens`: the card your rival forged for you, nothing marked. Tap
/// the name you doubt and type the real one, call the card clean, or use the lens once a match.
class ForgedInvestigateView extends StatefulWidget {
  const ForgedInvestigateView({
    required this.battle,
    required this.round,
    required this.card,
    required this.rivalName,
    required this.actions,
    super.key,
  });

  final BattleState battle;
  final ForgedRound round;
  final ForgedCard card;
  final String rivalName;
  final ForgedActions actions;

  @override
  State<ForgedInvestigateView> createState() => _ForgedInvestigateViewState();
}

class _ForgedInvestigateViewState extends State<ForgedInvestigateView> {
  String? _selectedSlotId;
  String? _accusedSlotId;
  String? _error;

  Future<void> _accuse(String slotId, String text) async {
    final result = await widget.actions.accuseName(slotId, text);
    if (!mounted) return;
    setState(() {
      if (result is BattleCommandAccepted) {
        _accusedSlotId = slotId;
        _selectedSlotId = null;
        _error = null;
      } else {
        _error = AppLocalizations.of(context).forgedErrorRefused;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final texts = ForgedTexts(l10n);
    final round = widget.round;
    final card = widget.card;
    final rival = widget.rivalName;
    final isDone = round.hasGivenVerdict;
    final isRivalDone = round.doneParticipantIds.any(
      (id) => id != widget.battle.youParticipantId,
    );
    final investigateMs = (widget.battle.publicConfig['investigateMs'] as num?)
        ?.toInt();
    final totalTime = investigateMs == null
        ? null
        : Duration(milliseconds: investigateMs);
    final selected = isDone ? null : _selectedSlotId;
    final marks = ForgedCardMarks(
      selectedSlotId: isDone ? _accusedSlotId : selected,
      focusPart: round.lens,
      onTapSlot: isDone
          ? null
          : (slotId) => setState(() {
              _selectedSlotId = _selectedSlotId == slotId ? null : slotId;
              _error = null;
            }),
    );
    final hasLens = round.lensesLeft > 0 && round.lens == null;
    return BattleScaffold(
      world: ForgedWorld(
        mode: ForgedMode.investigate,
        stampText: l10n.forgedStampUnknown,
        presence: WorldPresence.faint,
      ),
      bar: BattleBarOfState(battle: widget.battle),
      body: ForgedPlayBody(
        top: ForgedStatusStrip(
          phaseLabel: l10n.forgedPhaseInvestigate,
          isForging: false,
          rivalLine: isRivalDone
              ? l10n.forgedRivalChecked(rival)
              : l10n.forgedRivalChecking(rival),
          isRivalDone: isRivalDone,
          deadline: round.investigateDeadlineAt,
        ),
        cardBuilder: (viewportHeight) => ForgedCardView(
          viewportHeight: viewportHeight,
          card: card,
          marks: marks,
          edge: NightMatchColors.rival.withValues(alpha: .40),
          semanticLabel: l10n.forgedCardLabelInvestigate(rival),
        ),
      ),
      answerBar: switch (selected) {
        _ when isDone => ForgedBottomPanel(
          message: l10n.forgedVerdictSent,
          hint: l10n.forgedVerdictSentHint(rival),
          deadline: round.investigateDeadlineAt,
          totalTime: totalTime,
          children: const [],
        ),
        final String slotId => ForgedTypingBar(
          key: ValueKey('accuse-$slotId'),
          prompt: l10n.forgedAccusePrompt(
            card.findNameOfSlot(slotId)?.name ?? '',
          ),
          placeholder: findForgedSlotKind(slotId) == ForgedSlotKind.starter
              ? l10n.forgedAccusePlaceholderStarter
              : l10n.forgedAccusePlaceholder,
          sendLabel: l10n.forgedAccuseSend,
          skipLabel: l10n.forgedPickAnother,
          deadline: round.investigateDeadlineAt,
          totalTime: totalTime,
          error: _error,
          onSubmitted: (text) => _accuse(slotId, text),
          onSkip: () => setState(() {
            _selectedSlotId = null;
            _error = null;
          }),
        ),
        null => ForgedBottomPanel(
          message: l10n.forgedInvestigateIntro(rival),
          hint: l10n.forgedInvestigateIntroHint,
          deadline: round.investigateDeadlineAt,
          totalTime: totalTime,
          notice: switch (round.lens) {
            final part? => texts.lensLine(part),
            null => null,
          },
          children: [
            Row(
              children: [
                Expanded(
                  child: ForgedToolButton(
                    label: l10n.forgedCallClean,
                    color: NightMatchColors.right,
                    edge: NightMatchColors.right.withValues(alpha: .45),
                    isDashed: false,
                    onPressed: widget.actions.callCardClean,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ForgedToolButton(
                    label: hasLens ? l10n.forgedLens : l10n.forgedLensUsed,
                    color: hasLens
                        ? NightMatchColors.accent
                        : NightMatchColors.muted,
                    edge: hasLens
                        ? NightMatchColors.accent.withValues(alpha: .55)
                        : NightMatchColors.faintLine,
                    onPressed: hasLens ? widget.actions.useLens : null,
                  ),
                ),
              ],
            ),
          ],
        ),
      },
    );
  }
}
