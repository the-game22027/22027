import 'package:flutter/material.dart';
import 'package:the_game/core/design/components/avatar_photo.dart';
import 'package:the_game/core/design/components/pressable_surface.dart';
import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// One side of the top bar: a player, their score, and whether they are a bot.
class BattleBarSide {
  const BattleBarSide({
    required this.initials,
    required this.name,
    required this.score,
    this.isBot = false,
    this.avatarUrl,
  });

  final String initials;
  final String name;
  final int score;
  final bool isBot;
  final String? avatarUrl;
}

/// A player in the top bar: the avatar with the name under it, and the score beside the avatar,
/// on the inner side, with the bot badge under a bot's score.
class BattleBarSideView extends StatelessWidget {
  const BattleBarSideView({
    super.key,
    required this.side,
    required this.color,
    required this.isMe,
  });

  final BattleBarSide side;
  final Color color;
  final bool isMe;

  /// The avatar's column; a long name stays crisp on a single line inside the scoreboard.
  static const _personWidth = 64.0;

  @override
  Widget build(BuildContext context) {
    final person = SizedBox(
      width: _personWidth,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: NightMatchColors.raisedHigh,
              shape: BoxShape.circle,
              border: Border.all(
                color: color.withValues(alpha: 0.65),
                width: 1.5,
              ),
            ),
            child: AvatarPhoto(
              url: side.avatarUrl,
              size: 33,
              fallback: Padding(
                padding: const EdgeInsets.all(4),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    side.initials,
                    maxLines: 1,
                    style: context.matchText.caption.copyWith(color: color),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            side.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: context.matchText.caption.copyWith(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
    final score = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '${side.score}',
          style: context.matchText.digits.copyWith(
            fontSize: 26,
            height: 1.05,
            color: color,
          ),
        ),
        if (side.isBot) ...[
          const SizedBox(height: 2),
          _BotBadge(label: AppLocalizations.of(context).battleBotBadge),
        ],
      ],
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: isMe
          ? [person, const SizedBox(width: 8), score]
          : [score, const SizedBox(width: 8), person],
    );
  }
}

class _BotBadge extends StatelessWidget {
  const _BotBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsetsDirectional.symmetric(horizontal: 5, vertical: 1),
    decoration: BoxDecoration(
      color: NightMatchColors.raised,
      borderRadius: BorderRadius.circular(MatchRadius.pill),
      border: Border.all(color: NightMatchColors.rival.withValues(alpha: 0.45)),
    ),
    child: Text(
      label,
      style: context.matchText.caption.copyWith(
        fontSize: 9,
        fontWeight: FontWeight.w600,
        color: NightMatchColors.rival,
      ),
    ),
  );
}

/// The way out: a round button the size of a touch target, with a border and a bright icon so it
/// is seen at once.
class BattleBarExitButton extends StatelessWidget {
  const BattleBarExitButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  static const size = 36.0;

  @override
  Widget build(BuildContext context) {
    final label = AppLocalizations.of(context).battleExitTooltip;
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: Tooltip(
        message: label,
        child: PressableSurface(
          onTap: onPressed,
          isCircle: true,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: NightMatchColors.card,
              shape: BoxShape.circle,
              border: Border.all(color: NightMatchColors.line),
            ),
            child: const SizedBox.square(
              dimension: size,
              child: Center(
                child: AppIcon(
                  AppIcons.logOut,
                  size: 17,
                  color: NightMatchColors.ink,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
