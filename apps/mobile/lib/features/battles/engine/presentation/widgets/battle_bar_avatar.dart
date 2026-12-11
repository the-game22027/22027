import 'package:flutter/material.dart';
import 'package:the_game/core/design/components/avatar_photo.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The round face of one player. A bot wears the «بوت» tag on the bottom of the circle,
/// so the tag never sits under the score and never changes that zone's height.
class BattleBarAvatar extends StatelessWidget {
  const BattleBarAvatar({
    super.key,
    required this.initials,
    required this.avatarUrl,
    required this.isBot,
    required this.color,
    required this.columnWidth,
  });

  final String initials;
  final String? avatarUrl;
  final bool isBot;
  final Color color;

  /// The person column this face sits in. The bot tag may use the whole column, not the circle.
  final double columnWidth;

  static const _size = 36.0;

  @override
  Widget build(BuildContext context) {
    final overhang = (columnWidth - _size) / 2;
    return SizedBox(
      width: _size,
      height: _size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: _AvatarFace(
              initials: initials,
              avatarUrl: avatarUrl,
              color: color,
            ),
          ),
          if (isBot)
            Positioned(
              left: -overhang,
              right: -overhang,
              bottom: 0,
              child: FractionalTranslation(
                translation: const Offset(0, 0.45),
                child: Center(
                  child: _BotBadge(
                    label: AppLocalizations.of(context).battleBotBadge,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _AvatarFace extends StatelessWidget {
  const _AvatarFace({
    required this.initials,
    required this.avatarUrl,
    required this.color,
  });

  final String initials;
  final String? avatarUrl;
  final Color color;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: NightMatchColors.raisedHigh,
      shape: BoxShape.circle,
      border: Border.all(color: color.withValues(alpha: 0.65), width: 1.5),
    ),
    child: Center(
      child: AvatarPhoto(
        url: avatarUrl,
        size: 33,
        fallback: Padding(
          padding: const EdgeInsets.all(4),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              initials,
              maxLines: 1,
              style: context.matchText.caption.copyWith(color: color),
            ),
          ),
        ),
      ),
    ),
  );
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
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: context.matchText.caption.copyWith(
        fontSize: 9,
        fontWeight: FontWeight.w600,
        color: NightMatchColors.rival,
      ),
    ),
  );
}
