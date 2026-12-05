import 'package:flutter/material.dart';
import 'package:the_game/core/design/components/pressable_box.dart';
import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/social/domain/models/connected_user.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Bottom Squad summary link card on Discover (`NetworkNext.dc.html`): stacked friend
/// initials, total squad count, and a chevron linking directly to the Squad tab.
class NetworkSquadSummaryCard extends StatelessWidget {
  const NetworkSquadSummaryCard({
    required this.friends,
    required this.onOpenSquad,
    super.key,
  });

  final List<ConnectedUser> friends;
  final VoidCallback onOpenSquad;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final preview = friends.take(3).toList();
    final stackWidth = 32.0 + (preview.length - 1) * 22.0;

    return PressableBox(
      key: const Key('network-squad-summary-card'),
      onTap: onOpenSquad,
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 14,
        vertical: MatchSpacing.medium,
      ),
      decoration: BoxDecoration(
        color: NightMatchColors.card,
        borderRadius: BorderRadius.circular(MatchRadius.large),
        border: Border.all(
          color: NightMatchColors.rival.withValues(alpha: 0.30),
        ),
      ),
      child: Row(
        children: [
          ExcludeSemantics(
            child: SizedBox(
              width: stackWidth,
              height: 32,
              child: Stack(
                children: [
                  for (var i = preview.length - 1; i >= 0; i--)
                    PositionedDirectional(
                      start: i * 22.0,
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: NightMatchColors.raisedHigh,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: NightMatchColors.pitchNight,
                            width: 2,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          _firstLetter(preview[i].user.displayName),
                          style: context.matchText.label.copyWith(fontSize: 11),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(width: MatchSpacing.medium),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.networkSquadSummaryTitle(friends.length),
                  style: context.matchText.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.networkSquadSummarySubtitle,
                  style: context.matchText.caption.copyWith(
                    color: NightMatchColors.right,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: MatchSpacing.small),
          Transform.flip(
            flipX: true,
            child: const AppIcon(
              AppIcons.chevronStart,
              size: 18,
              color: NightMatchColors.muted,
            ),
          ),
        ],
      ),
    );
  }

  String _firstLetter(String displayName) {
    final trimmed = displayName.trim();
    return trimmed.isEmpty ? '؟' : trimmed.characters.first;
  }
}
