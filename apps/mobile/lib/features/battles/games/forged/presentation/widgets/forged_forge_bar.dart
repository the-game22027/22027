import 'package:flutter/material.dart';

import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_card.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_round.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_slot.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_bench_swap.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_bottom_panel.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_confirm.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_score_bar.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_texts.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_tool_button.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_typing_bar.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The bottom of the forge screen: what you forged once it is sent; the bench to swap from
/// once a starter or a bench player is picked (no typing); the number fields for the score;
/// the field for any other name; and, with nothing picked, the card's intro and «سيبه نضيف».
class ForgedForgeBar extends StatelessWidget {
  const ForgedForgeBar({
    required this.round,
    required this.card,
    required this.rivalName,
    required this.selectedSlotId,
    required this.isStarterPicked,
    required this.isArmbandPicked,
    required this.pendingMessage,
    required this.onConfirm,
    required this.benchPick,
    required this.error,
    required this.totalTime,
    required this.onForgeName,
    required this.onForgeScore,
    required this.onCancel,
    required this.onSendClean,
    super.key,
  });

  final ForgedRound round;
  final ForgedCard card;
  final String rivalName;
  final String? selectedSlotId;
  final bool isStarterPicked;

  /// The captain's armband is picked: it moves to a tapped starter, nothing is typed.
  final bool isArmbandPicked;

  /// A swap or an armband move shown on the card, waiting for «ابعت».
  final String? pendingMessage;
  final VoidCallback onConfirm;
  final ForgedBenchPlayer? benchPick;
  final String? error;
  final Duration? totalTime;
  final void Function(String slotId, String text) onForgeName;
  final void Function(int home, int away) onForgeScore;
  final VoidCallback onCancel;
  final VoidCallback onSendClean;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final texts = ForgedTexts(l10n);
    final deadline = round.forgeDeadlineAt;
    Widget swapPanel(String message) => ForgedBottomPanel(
      message: message,
      hint: '',
      deadline: deadline,
      totalTime: totalTime,
      notice: error,
      children: [
        ForgedToolButton(
          label: l10n.forgedPickAnother,
          color: NightMatchColors.muted,
          edge: NightMatchColors.faintLine,
          onPressed: onCancel,
        ),
      ],
    );
    if (round.myForge case final forge?) {
      return ForgedBottomPanel(
        message: l10n.forgedForgeSent(rivalName),
        hint: texts.describeForge(card, forge.slotId, forge.lie?.name),
        deadline: deadline,
        totalTime: totalTime,
        children: const [],
      );
    }
    if (pendingMessage case final message?) {
      return ForgedBottomPanel(
        message: message,
        hint: l10n.forgedConfirmHint,
        deadline: deadline,
        totalTime: totalTime,
        children: [
          ForgedConfirmRow(
            confirmLabel: l10n.forgedConfirmSend,
            cancelLabel: l10n.forgedConfirmUndo,
            onConfirm: onConfirm,
            onCancel: onCancel,
          ),
        ],
      );
    }
    if (benchPick case final bench?) {
      return swapPanel(l10n.forgedBenchPicked(bench.player.name));
    }
    final slotId = selectedSlotId;
    if (slotId != null && isArmbandPicked) {
      return swapPanel(
        l10n.forgedArmbandPicked(card.findNameOfSlot(slotId)?.name ?? ''),
      );
    }
    if (slotId != null && isStarterPicked) {
      return swapPanel(
        l10n.forgedStarterPicked(card.findNameOfSlot(slotId)?.name ?? ''),
      );
    }
    if (slotId == forgedScoreSlotId) {
      return ForgedScoreBar(
        key: const ValueKey('forge-score'),
        prompt: texts.forgePrompt(card, forgedScoreSlotId),
        homeName: card.home.name,
        awayName: card.away.name,
        sendLabel: l10n.forgedForgeSend,
        skipLabel: l10n.forgedPickAnother,
        deadline: deadline,
        totalTime: totalTime,
        error: error,
        onSubmitted: onForgeScore,
        onSkip: onCancel,
      );
    }
    if (slotId != null) {
      return ForgedTypingBar(
        key: ValueKey('forge-$slotId'),
        prompt: texts.forgePrompt(card, slotId),
        placeholder: l10n.forgedForgePlaceholder,
        sendLabel: l10n.forgedForgeSend,
        skipLabel: l10n.forgedPickAnother,
        deadline: deadline,
        totalTime: totalTime,
        error: error,
        onSubmitted: (text) => onForgeName(slotId, text),
        onSkip: onCancel,
      );
    }
    final hasClean = round.cleanBluffsLeft > 0;
    return ForgedBottomPanel(
      message: l10n.forgedForgeIntro(rivalName),
      hint: l10n.forgedForgeIntroHint,
      deadline: deadline,
      totalTime: totalTime,
      children: [
        ForgedConfirmedTool(
          label: hasClean ? l10n.forgedLeaveClean : l10n.forgedLeaveCleanUsed,
          color: hasClean ? NightMatchColors.ink : NightMatchColors.muted,
          edge: hasClean
              ? NightMatchColors.chalk.withValues(alpha: .30)
              : NightMatchColors.faintLine,
          onConfirmed: hasClean ? onSendClean : null,
        ),
      ],
    );
  }
}
