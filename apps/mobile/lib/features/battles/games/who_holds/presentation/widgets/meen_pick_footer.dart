import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/match_buttons.dart';
import 'package:the_game/core/design/components/pill.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/answer_timer_line.dart';
import 'package:the_game/features/battles/games/who_holds/domain/models/who_holds_models.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Bottom panel for `MeenPick` `choose` and `ready` states (`MeenPick.dc.html`).
class MeenPickFooter extends StatelessWidget {
  const MeenPickFooter({
    required this.hint,
    required this.buttonLabel,
    this.deadline,
    this.totalTime,
    this.onConfirm,
    super.key,
  });

  final String hint;
  final String buttonLabel;
  final DateTime? deadline;
  final Duration? totalTime;
  final VoidCallback? onConfirm;

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsetsDirectional.fromSTEB(
      MatchSpacing.extraLarge,
      14,
      MatchSpacing.extraLarge,
      MatchSpacing.large + MediaQuery.paddingOf(context).bottom,
    ),
    decoration: const BoxDecoration(
      color: NightMatchColors.card,
      border: Border(top: BorderSide(color: NightMatchColors.line)),
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (deadline != null)
          AnswerTimerLine(
            prompt: hint,
            deadline: deadline!,
            totalTime: totalTime,
            accent: NightMatchColors.yellowCard,
          )
        else
          Text(hint, style: context.matchText.caption.copyWith(fontSize: 13)),
        const SizedBox(height: MatchSpacing.medium),
        if (onConfirm != null)
          AccentButton(label: buttonLabel, onPressed: onConfirm)
        else
          SecondaryButton(label: buttonLabel, onPressed: null),
      ],
    ),
  );
}

/// Selectable condition option button with the server's «الأوسع» badge (`MeenPick.dc.html`).
class MeenShowOptionButton extends StatelessWidget {
  const MeenShowOptionButton({
    required this.condition,
    required this.isSelected,
    required this.isBroader,
    required this.onTap,
    super.key,
  });

  final WhoHoldsCondition condition;
  final bool isSelected;
  final bool isBroader;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Material(
      color: isSelected
          ? NightMatchColors.yellowCard.withValues(alpha: 0.08)
          : NightMatchColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(MatchRadius.medium),
        side: BorderSide(
          color: isSelected
              ? NightMatchColors.yellowCard
              : NightMatchColors.faintLine,
          width: isSelected ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(MatchRadius.medium),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.whoHoldsChooseOption(condition.label),
                      style: context.matchText.label.copyWith(fontSize: 15),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isBroader
                          ? l10n.whoHoldsChooseBroaderSub
                          : l10n.whoHoldsChooseNarrowSub,
                      style: context.matchText.caption.copyWith(fontSize: 11.5),
                    ),
                  ],
                ),
              ),
              if (isBroader)
                Pill(
                  label: l10n.whoHoldsChooseBroaderBadge,
                  color: NightMatchColors.ink,
                  background: NightMatchColors.raisedHigh,
                  compact: true,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One rival seat status row shown while you are ready and waiting (`MeenPick.dc.html`).
class MeenSeatStatusRow extends StatelessWidget {
  const MeenSeatStatusRow({
    required this.name,
    required this.isReady,
    super.key,
  });

  final String name;
  final bool isReady;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      constraints: const BoxConstraints(minHeight: 48),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: NightMatchColors.card,
        borderRadius: BorderRadius.circular(MatchRadius.medium),
        border: Border.all(color: NightMatchColors.faintLine),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              name,
              style: context.matchText.label.copyWith(
                color: NightMatchColors.rival,
              ),
            ),
          ),
          Text(
            isReady ? l10n.whoHoldsSeatReady : l10n.whoHoldsSeatPicking,
            style: context.matchText.label.copyWith(
              fontSize: 12,
              color: isReady ? NightMatchColors.right : NightMatchColors.muted,
            ),
          ),
        ],
      ),
    );
  }
}
