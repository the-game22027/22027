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

  @override
  Widget build(BuildContext context) {
    final avatar = Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: NightMatchColors.raisedHigh,
        shape: BoxShape.circle,
        border: Border.all(color: color.withValues(alpha: 0.6), width: 1.5),
      ),
      child: AvatarPhoto(
        url: side.avatarUrl,
        size: 37,
        fallback: Text(
          side.initials,
          style: context.matchText.caption.copyWith(color: color),
        ),
      ),
    );
    final texts = Column(
      crossAxisAlignment: isMe
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.end,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (side.isBot) ...[
              _BotBadge(label: AppLocalizations.of(context).battleBotBadge),
              const SizedBox(width: 4),
            ],
            Flexible(
              child: Text(
                side.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.matchText.caption.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        Text(
          '${side.score}',
          style: context.matchText.digits.copyWith(fontSize: 24, color: color),
        ),
      ],
    );
    return Row(
      mainAxisAlignment: isMe ? MainAxisAlignment.start : MainAxisAlignment.end,
      children: isMe
          ? [avatar, const SizedBox(width: 10), Flexible(child: texts)]
          : [Flexible(child: texts), const SizedBox(width: 10), avatar],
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

class BattleBarExitButton extends StatelessWidget {
  const BattleBarExitButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: AppLocalizations.of(context).battleExitTooltip,
    child: PressableSurface(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(6),
      child: const SizedBox.square(
        dimension: 20,
        child: AppIcon(
          AppIcons.logOut,
          size: 15,
          color: NightMatchColors.muted,
        ),
      ),
    ),
  );
}
