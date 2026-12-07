import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/avatar_photo.dart';
import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';

export 'package:the_game/features/battles/games/who_holds/presentation/widgets/meen_card_style.dart';

class MeenCardHeaderRow extends StatelessWidget {
  const MeenCardHeaderRow({
    required this.initials,
    required this.name,
    required this.score,
    required this.seatColor,
    required this.status,
    required this.statusBg,
    required this.statusColor,
    this.avatarUrl,
    super.key,
  });

  final String initials;
  final String? avatarUrl;
  final String name;
  final int score;
  final Color seatColor;
  final String status;
  final Color statusBg;
  final Color statusColor;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        width: 30,
        height: 30,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: NightMatchColors.raisedHigh,
          border: Border.all(color: seatColor, width: 1.5),
        ),
        child: AvatarPhoto(
          url: avatarUrl,
          size: 27,
          fallback: Text(
            initials,
            style: context.matchText.label.copyWith(
              fontSize: 10.5,
              color: seatColor,
            ),
          ),
        ),
      ),
      const SizedBox(width: MatchSpacing.small),
      Flexible(
        child: Text(
          name,
          overflow: TextOverflow.ellipsis,
          style: context.matchText.label.copyWith(fontSize: 13),
        ),
      ),
      const SizedBox(width: MatchSpacing.small),
      Text(
        '$score',
        style: context.matchText.digits.copyWith(
          fontSize: 15,
          color: seatColor,
        ),
      ),
      const Spacer(),
      if (status.isNotEmpty)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
          decoration: BoxDecoration(
            color: statusBg,
            borderRadius: BorderRadius.circular(MatchRadius.pill),
          ),
          child: Text(
            status,
            style: context.matchText.label.copyWith(
              fontSize: 11,
              color: statusColor,
            ),
          ),
        ),
    ],
  );
}

class MeenConditionChip extends StatelessWidget {
  const MeenConditionChip({
    required this.text,
    required this.isHidden,
    super.key,
  });

  final String text;
  final bool isHidden;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
    decoration: BoxDecoration(
      color: isHidden ? Colors.transparent : NightMatchColors.raisedHigh,
      borderRadius: BorderRadius.circular(MatchRadius.pill),
      border: isHidden ? Border.all(color: NightMatchColors.line) : null,
    ),
    child: Text(
      text,
      style: context.matchText.caption.copyWith(
        fontSize: isHidden ? 11.5 : 12,
        color: isHidden ? NightMatchColors.muted : NightMatchColors.ink,
        fontWeight: isHidden ? FontWeight.w400 : FontWeight.w500,
      ),
    ),
  );
}

class MeenPickingPlaceholder extends StatelessWidget {
  const MeenPickingPlaceholder({required this.label, super.key});

  final String label;

  @override
  Widget build(BuildContext context) => Container(
    height: 64,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(MatchRadius.small),
      border: Border.all(color: NightMatchColors.line, width: 1.5),
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const AppIcon(
          AppIcons.gameWhoHolds,
          size: 16,
          color: NightMatchColors.muted,
        ),
        const SizedBox(width: MatchSpacing.small),
        Text(label, style: context.matchText.caption.copyWith(fontSize: 12.5)),
      ],
    ),
  );
}
