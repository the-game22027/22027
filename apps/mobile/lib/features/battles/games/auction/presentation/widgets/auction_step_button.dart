import 'package:flutter/material.dart';

import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// The − and + of the bid stepper (`AuctionBid`), 48 px square.
class AuctionStepButton extends StatelessWidget {
  const AuctionStepButton({
    required this.icon,
    required this.label,
    this.onTap,
    super.key,
  });

  final AppIcons icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    child: Material(
      color: NightMatchColors.raised,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(MatchRadius.small + 2),
        side: const BorderSide(color: NightMatchColors.line),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(MatchRadius.small + 2),
        child: SizedBox.square(
          dimension: 48,
          child: Center(
            child: ExcludeSemantics(
              child: AppIcon(
                icon,
                size: 22,
                color: onTap == null
                    ? NightMatchColors.disabled
                    : NightMatchColors.ink,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
