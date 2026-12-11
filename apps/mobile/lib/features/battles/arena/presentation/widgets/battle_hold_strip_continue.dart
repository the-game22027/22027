import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/arena/presentation/widgets/battle_hold_strip_ring.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_hold.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_view_model.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The «نكمل» pill, then a muted «جاهز» once this player has tapped.
/// A thin ring around it is the seconds left.
class BattleHoldContinueButton extends ConsumerWidget {
  const BattleHoldContinueButton({
    required this.battle,
    required this.hold,
    super.key,
  });

  final BattleState battle;
  final BattleHold hold;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final isReady = hold.readyParticipantIds.contains(battle.youParticipantId);
    return BattleHoldCountdown(
      deadlineAt: hold.deadlineAt,
      builder: (context, secondsLeft, fraction) {
        final ringColor = secondsLeft <= 10
            ? NightMatchColors.wrong
            : NightMatchColors.accent;
        return Semantics(
          container: true,
          explicitChildNodes: true,
          child: CustomPaint(
            foregroundPainter: BattleHoldRingPainter(
              fraction: fraction,
              color: ringColor,
            ),
            child: Padding(
              padding: const EdgeInsets.all(MatchSpacing.tiny),
              child: Stack(
                children: [
                  _ContinuePill(
                    label: isReady
                        ? l10n.battleHoldReadyButton
                        : l10n.battleHoldContinue,
                    isReady: isReady,
                    onPressed: isReady
                        ? null
                        : () => ref
                              .read(battleSessionProvider.notifier)
                              .continueToNextRound(),
                  ),
                  Positioned.fill(
                    child: IgnorePointer(
                      child: Semantics(
                        label: l10n.battleHoldTimeLeftLabel(secondsLeft),
                        child: const SizedBox.expand(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ContinuePill extends StatelessWidget {
  const _ContinuePill({
    required this.label,
    required this.isReady,
    required this.onPressed,
  });

  final String label;
  final bool isReady;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final textColor = isReady
        ? NightMatchColors.muted
        : NightMatchColors.onAccent;
    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: label,
      onTap: onPressed,
      child: IgnorePointer(
        ignoring: onPressed == null,
        child: ExcludeSemantics(
          child: GestureDetector(
            onTap: onPressed,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: MatchSizes.touchTarget,
              ),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: isReady
                      ? NightMatchColors.raised
                      : NightMatchColors.accent,
                  borderRadius: BorderRadius.circular(MatchRadius.pill),
                ),
                child: Padding(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: MatchSpacing.medium,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (isReady) ...[
                        AppIcon(AppIcons.tick, size: 16, color: textColor),
                        const SizedBox(width: MatchSpacing.tiny),
                      ],
                      Text(
                        label,
                        maxLines: 1,
                        style: context.matchText.button.copyWith(
                          color: textColor,
                          fontSize: 14,
                          height: 1,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
