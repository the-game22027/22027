import 'package:flutter/material.dart';

import 'package:the_game/app/shell/side_menu/side_menu_avatar.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// One number of the card with what it counts; `null` while it loads or cannot be read.
class SideMenuStat {
  const SideMenuStat({
    required this.value,
    required this.label,
    required this.color,
  });

  final String? value;
  final String label;
  final Color color;
}

/// The player's card at the top of the side menu (`SideMenu` artboard): avatar, name, @username,
/// the favourite team when known, and three numbers.
class SideMenuPlayerCard extends StatelessWidget {
  const SideMenuPlayerCard({
    required this.initials,
    required this.displayName,
    required this.username,
    required this.stats,
    this.avatarUrl,
    this.favouriteTeamName,
    this.onAvatarTap,
    super.key,
  });

  final String initials;
  final String? avatarUrl;
  final String displayName;
  final String? username;
  final String? favouriteTeamName;
  final List<SideMenuStat> stats;
  final VoidCallback? onAvatarTap;

  @override
  Widget build(BuildContext context) {
    final text = context.matchText;
    final handle = username?.trim() ?? '';
    return DecoratedBox(
      decoration: BoxDecoration(
        color: NightMatchColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: NightMatchColors.accent.withValues(alpha: 0.28),
        ),
        boxShadow: [
          BoxShadow(
            color: NightMatchColors.studioNight.withValues(alpha: 0.4),
            blurRadius: 28,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.all(MatchSpacing.large),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Semantics(
                  button: onAvatarTap != null,
                  label: AppLocalizations.of(context).sideMenuAccount,
                  child: Material(
                    type: MaterialType.transparency,
                    child: InkWell(
                      key: const Key('side-menu-avatar-button'),
                      customBorder: const CircleBorder(),
                      onTap: onAvatarTap,
                      child: SideMenuAvatar(
                        initials: initials,
                        avatarUrl: avatarUrl,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: MatchSpacing.medium),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.title.copyWith(fontSize: 19),
                      ),
                      if (handle.isNotEmpty)
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text(
                            '@$handle',
                            style: text.caption.copyWith(fontSize: 13),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            if (favouriteTeamName case final team? when team.isNotEmpty) ...[
              const SizedBox(height: MatchSpacing.medium),
              _TeamChip(name: team),
            ],
            const SizedBox(height: MatchSpacing.medium),
            Row(
              children: [
                for (var index = 0; index < stats.length; index++) ...[
                  if (index > 0) const SizedBox(width: MatchSpacing.small),
                  Expanded(child: _StatTile(stat: stats[index])),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TeamChip extends StatelessWidget {
  const _TeamChip({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: NightMatchColors.raised,
      borderRadius: BorderRadius.circular(15),
    ),
    child: Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: MatchSpacing.medium,
        vertical: 6,
      ),
      child: Text(
        AppLocalizations.of(context).signInSupportsTeam(name),
        style: context.matchText.caption.copyWith(
          fontSize: 13,
          color: NightMatchColors.chalk,
        ),
      ),
    ),
  );
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.stat});

  final SideMenuStat stat;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: NightMatchColors.raised,
      borderRadius: BorderRadius.circular(MatchRadius.medium),
    ),
    child: Padding(
      padding: const EdgeInsetsDirectional.symmetric(vertical: 9),
      child: Column(
        children: [
          Text(
            stat.value ?? '–',
            style: context.matchText.digits.copyWith(
              fontSize: 20,
              color: stat.color,
            ),
          ),
          Text(
            stat.label,
            style: context.matchText.caption.copyWith(fontSize: 12),
          ),
        ],
      ),
    ),
  );
}
