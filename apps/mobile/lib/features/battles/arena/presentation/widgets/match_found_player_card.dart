import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/avatar_photo.dart';
import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// One side of the face-off: avatar, name, and either the bot badge or "you're ready".
class MatchFoundPlayerCard extends StatelessWidget {
  const MatchFoundPlayerCard({
    required this.initials,
    required this.displayName,
    required this.color,
    this.avatarUrl,
    this.badge,
    this.readyLabel,
    super.key,
  });

  final String initials;
  final String? avatarUrl;
  final String displayName;
  final Color color;
  final String? badge;
  final String? readyLabel;

  static const avatarSize = 84.0;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.symmetric(
      horizontal: MatchSpacing.small,
      vertical: MatchSpacing.medium,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: _Avatar(
            initials: initials,
            avatarUrl: avatarUrl,
            color: color,
          ),
        ),
        const SizedBox(height: MatchSpacing.small),
        Text(
          displayName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: context.matchText.label.copyWith(fontSize: 17),
        ),
        if (badge != null) ...[
          const SizedBox(height: MatchSpacing.tiny),
          Text(
            badge!,
            textAlign: TextAlign.center,
            style: context.matchText.caption.copyWith(
              color: NightMatchColors.ink,
            ),
          ),
        ],
        if (readyLabel != null) ...[
          const SizedBox(height: MatchSpacing.small),
          _ReadyMark(label: readyLabel!),
        ],
      ],
    ),
  );
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.initials, required this.color, this.avatarUrl});

  final String initials;
  final String? avatarUrl;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: MatchFoundPlayerCard.avatarSize,
    height: MatchFoundPlayerCard.avatarSize,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: NightMatchColors.raisedHigh,
      shape: BoxShape.circle,
      border: Border.all(color: color, width: 3),
    ),
    child: AvatarPhoto(
      url: avatarUrl,
      size: MatchFoundPlayerCard.avatarSize - 6,
      fallback: Text(
        initials,
        style: context.matchText.title.copyWith(color: color),
      ),
    ),
  );
}

class _ReadyMark extends StatelessWidget {
  const _ReadyMark({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const AppIcon(AppIcons.tick, size: 14, color: NightMatchColors.accent),
        const SizedBox(width: MatchSpacing.tiny),
        Text(
          label,
          style: context.matchText.caption.copyWith(
            color: NightMatchColors.accent,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
  );
}
