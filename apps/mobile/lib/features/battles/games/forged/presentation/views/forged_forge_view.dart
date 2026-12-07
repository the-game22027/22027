import 'package:flutter/material.dart';

import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/world_look.dart';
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
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_score_bar.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_status_strip.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_texts.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_tool_button.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_typing_bar.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_world.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// `ForgedForge` and `ForgedRejected`: the true card going to your rival. Tap a name and type
/// the lie, or send it clean once a match. The server judges the lie (`08` §26.3).
class ForgedForgeView extends StatefulWidget {
  const ForgedForgeView({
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
  State<ForgedForgeView> createState() => _ForgedForgeViewState();
}

class _ForgedForgeViewState extends State<ForgedForgeView> {
  String? _selectedSlotId;
  String? _error;

  /// Tapping the captain's name forges his armband: the armband is the slot, not the starter.
  void _pick(String tapped) {
    final captainTeam = ForgedTeam.values
        .where((team) => findCaptainStarterSlotId(widget.card, team) == tapped)
        .firstOrNull;
    final slotId = captainTeam == null
        ? tapped
        : ForgedCard.captainSlotIdOf(captainTeam);
    setState(() {
      _selectedSlotId = _selectedSlotId == slotId ? null : slotId;
      _error = null;
    });
  }

  Future<void> _forgeScore(int home, int away) async {
    final outcome = await widget.actions.forgeScore(home, away);
    if (!mounted) return;
    final error = ForgedTexts.of(
      context,
    ).forgeError(outcome, widget.card, forgedScoreSlotId);
    setState(() {
      _error = error;
      if (error == null) _selectedSlotId = null;
    });
  }

  Future<void> _forge(String slotId, String text) async {
    final outcome = await widget.actions.forgeName(slotId, text);
    if (!mounted) return;
    final error = ForgedTexts.of(
      context,
    ).forgeError(outcome, widget.card, slotId);
    setState(() {
      _error = error;
      if (error == null) _selectedSlotId = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final texts = ForgedTexts(l10n);
    final round = widget.round;
    final card = widget.card;
    final rival = widget.rivalName;
    final myForge = round.myForge;
    final isRivalDone = round.doneParticipantIds.any(
      (id) => id != widget.battle.youParticipantId,
    );
    final forgeMs = (widget.battle.publicConfig['forgeMs'] as num?)?.toInt();
    final totalTime = forgeMs == null ? null : Duration(milliseconds: forgeMs);
    final selected = myForge == null ? _selectedSlotId : null;
    final marks = ForgedCardMarks(
      selectedSlotId: myForge?.slotId ?? selected,
      shownNames: {
        if (myForge case ForgedMyForge(:final slotId?, :final lie?))
          slotId: lie,
      },
      tappableSlotIds: {
        ...round.forgeableSlotIds,
        for (final team in ForgedTeam.values)
          ?findCaptainStarterSlotId(card, team),
      },
      onTapSlot: myForge == null ? _pick : null,
    );
    final hasClean = round.cleanBluffsLeft > 0;
    return BattleScaffold(
      world: ForgedWorld(
        mode: ForgedMode.forge,
        stampText: l10n.playForgedName,
        presence: WorldPresence.faint,
      ),
      bar: BattleBarOfState(battle: widget.battle),
      body: ForgedPlayBody(
        top: ForgedStatusStrip(
          phaseLabel: l10n.forgedPhaseForge(rival),
          isForging: true,
          rivalLine: isRivalDone
              ? l10n.forgedRivalForged(rival)
              : l10n.forgedRivalForging(rival),
          isRivalDone: isRivalDone,
          deadline: round.forgeDeadlineAt,
        ),
        card: ForgedCardView(
          card: card,
          marks: marks,
          edge: NightMatchColors.accent.withValues(alpha: .40),
          semanticLabel: l10n.forgedCardLabelForge(rival),
        ),
      ),
      answerBar: switch ((myForge, selected)) {
        (final ForgedMyForge forge, _) => ForgedBottomPanel(
          message: l10n.forgedForgeSent(rival),
          hint: texts.describeForge(card, forge.slotId, forge.lie?.name),
          deadline: round.forgeDeadlineAt,
          totalTime: totalTime,
          children: const [],
        ),
        (null, forgedScoreSlotId) => ForgedScoreBar(
          key: const ValueKey('forge-score'),
          prompt: ForgedTexts.of(context).forgePrompt(card, forgedScoreSlotId),
          homeName: card.home.name,
          awayName: card.away.name,
          sendLabel: l10n.forgedForgeSend,
          skipLabel: l10n.forgedPickAnother,
          deadline: round.forgeDeadlineAt,
          totalTime: totalTime,
          error: _error,
          onSubmitted: _forgeScore,
          onSkip: () => setState(() {
            _selectedSlotId = null;
            _error = null;
          }),
        ),
        (null, final String slotId) => ForgedTypingBar(
          key: ValueKey('forge-$slotId'),
          prompt: texts.forgePrompt(card, slotId),
          placeholder: l10n.forgedForgePlaceholder,
          sendLabel: l10n.forgedForgeSend,
          skipLabel: l10n.forgedPickAnother,
          deadline: round.forgeDeadlineAt,
          totalTime: totalTime,
          error: _error,
          onSubmitted: (text) => _forge(slotId, text),
          onSkip: () => setState(() {
            _selectedSlotId = null;
            _error = null;
          }),
        ),
        (null, null) => ForgedBottomPanel(
          message: l10n.forgedForgeIntro(rival),
          hint: l10n.forgedForgeIntroHint,
          deadline: round.forgeDeadlineAt,
          totalTime: totalTime,
          children: [
            ForgedToolButton(
              label: hasClean
                  ? l10n.forgedLeaveClean
                  : l10n.forgedLeaveCleanUsed,
              color: hasClean ? NightMatchColors.ink : NightMatchColors.muted,
              edge: hasClean
                  ? NightMatchColors.chalk.withValues(alpha: .30)
                  : NightMatchColors.faintLine,
              onPressed: hasClean ? widget.actions.sendCardClean : null,
            ),
          ],
        ),
      },
    );
  }
}
