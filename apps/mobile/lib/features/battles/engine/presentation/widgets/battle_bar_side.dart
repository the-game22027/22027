import 'package:flutter/material.dart';
import 'package:the_game/core/design/components/pressable_surface.dart';
import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_bar_avatar.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// One side of the top bar: a player, their score, and whether they are a bot.
class BattleBarSide {
  const BattleBarSide({
    required this.initials,
    required this.name,
    required this.score,
    this.isBot = false,
    this.avatarUrl,
    this.participantId,
  });

  final String initials;
  final String name;
  final int score;
  final bool isBot;
  final String? avatarUrl;

  /// The player this side shows; their points fly to this score (games UX pass §10.1).
  final String? participantId;
}

/// The person zone of one side: avatar (with the bot tag on a bot) and the name under it.
/// Fixed at 64 so a long name ellipsizes instead of pushing the score.
class BattleBarSideView extends StatelessWidget {
  const BattleBarSideView({super.key, required this.side, required this.color});

  final BattleBarSide side;
  final Color color;

  /// Avatar plus the name under it. Both sides use this width, so the scores stay mirrored.
  static const personWidth = 64.0;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: personWidth,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        BattleBarAvatar(
          initials: side.initials,
          avatarUrl: side.avatarUrl,
          isBot: side.isBot,
          color: color,
          columnWidth: personWidth,
        ),
        // Room for a bot's «بوت» tag under the circle, on both sides so the names stay level.
        const SizedBox(height: 11),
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
