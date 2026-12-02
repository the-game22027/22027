import 'package:flutter/material.dart';

import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The jump in `ThreadPlay`: an accent button while you have it and are not in the last room,
/// otherwise a note saying why not (in use, used, or the last room).
class ThreadJumpControl extends StatelessWidget {
  const ThreadJumpControl({
    required this.hasJumpLeft,
    required this.isJumping,
    required this.isLastRoom,
    required this.onJump,
    super.key,
  });

  final bool hasJumpLeft;
  final bool isJumping;
  final bool isLastRoom;

  /// Null while a jump is being sent.
  final VoidCallback? onJump;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final canJump = hasJumpLeft && !isJumping && !isLastRoom;
    if (canJump) {
      return Material(
        color: NightMatchColors.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(MatchRadius.medium),
          side: const BorderSide(color: NightMatchColors.accent, width: 1.5),
        ),
        child: InkWell(
          onTap: onJump,
          borderRadius: BorderRadius.circular(MatchRadius.medium),
          child: _JumpRow(
            iconColor: NightMatchColors.accent,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.threadJumpButton,
                  style: context.matchText.label.copyWith(
                    fontSize: 15,
                    color: NightMatchColors.accent,
                  ),
                ),
                Text(
                  l10n.threadJumpButtonDetail,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.matchText.caption.copyWith(fontSize: 11),
                ),
              ],
            ),
          ),
        ),
      );
    }
    final note = isJumping
        ? l10n.threadJumpActive
        : isLastRoom && hasJumpLeft
        ? l10n.threadJumpLastRoom
        : l10n.threadJumpUsed;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: NightMatchColors.card,
        borderRadius: BorderRadius.circular(MatchRadius.medium),
        border: Border.all(
          color: isJumping
              ? NightMatchColors.accent.withValues(alpha: 0.55)
              : NightMatchColors.faintLine,
          width: isJumping ? 1.5 : 1,
        ),
      ),
      child: _JumpRow(
        iconColor: isJumping
            ? NightMatchColors.accent
            : NightMatchColors.disabled,
        child: Text(
          note,
          style: context.matchText.caption.copyWith(
            fontSize: 13,
            color: isJumping ? NightMatchColors.accent : NightMatchColors.muted,
          ),
        ),
      ),
    );
  }
}

class _JumpRow extends StatelessWidget {
  const _JumpRow({required this.iconColor, required this.child});

  final Color iconColor;
  final Widget child;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 52,
    child: Padding(
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 14),
      child: Row(
        children: [
          AppIcon(AppIcons.arcArrow, size: 22, color: iconColor),
          const SizedBox(width: 10),
          Expanded(child: child),
        ],
      ),
    ),
  );
}
