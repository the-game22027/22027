import 'package:flutter/material.dart';
import 'package:the_game/core/design/components/world_icon_button.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Header row on `SquadScreen` (`SquadNext.dc.html`): title, subtitle, and a single
/// button to open Discover.
class SquadHeader extends StatelessWidget {
  const SquadHeader({required this.onOpenDiscover, super.key});

  final VoidCallback onOpenDiscover;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.squadTitle, style: context.matchText.pageTitle),
              const SizedBox(height: 2),
              Text(
                l10n.squadSubtitle,
                style: context.matchText.caption.copyWith(fontSize: 14),
              ),
            ],
          ),
        ),
        const SizedBox(width: MatchSpacing.small),
        WorldIconButton(
          key: const Key('squad-open-discover'),
          icon: AppIcons.userPlus,
          tooltip: l10n.squadAddFromDiscoverTooltip,
          onPressed: onOpenDiscover,
        ),
      ],
    );
  }
}
