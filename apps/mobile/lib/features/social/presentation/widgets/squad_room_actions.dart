import 'package:flutter/material.dart';
import 'package:the_game/core/design/components/match_buttons.dart';
import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Room CTA row ("اعمل أوضة لـ N" + "معاك كود؟") and helper line (`SquadNext.dc.html`).
class SquadRoomActions extends StatelessWidget {
  const SquadRoomActions({
    required this.playerCount,
    required this.onCreateRoom,
    required this.onJoinWithCode,
    super.key,
  });

  final int playerCount;
  final VoidCallback onCreateRoom;
  final VoidCallback onJoinWithCode;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final createLabel = playerCount > 1
        ? l10n.squadCreateRoomForCountButton(playerCount)
        : l10n.squadCreateRoomButton;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              flex: 14,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(MatchRadius.medium),
                  boxShadow: [
                    BoxShadow(
                      color: NightMatchColors.accent.withValues(alpha: 0.22),
                      blurRadius: 24,
                    ),
                  ],
                ),
                child: AccentButton(
                  key: const Key('squad-create-room'),
                  label: createLabel,
                  onPressed: onCreateRoom,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 10,
              child: SecondaryButton(
                key: const Key('squad-join-code'),
                label: l10n.playHaveCodeButton,
                onPressed: onJoinWithCode,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          l10n.squadRoomInviteHelper,
          textAlign: TextAlign.center,
          style: context.matchText.caption,
        ),
      ],
    );
  }
}

/// "دوريات الشلة" section on `SquadScreen` (`SquadNext.dc.html`): shows an honest coming-soon
/// card until private leagues exist on the server (never fakes league rows).
class SquadLeaguesSection extends StatelessWidget {
  const SquadLeaguesSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.squadLeaguesSectionTitle,
          style: context.matchText.title.copyWith(fontSize: 16),
        ),
        const SizedBox(height: MatchSpacing.small),
        Container(
          key: const Key('squad-leagues-card'),
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: 14,
            vertical: MatchSpacing.medium,
          ),
          decoration: BoxDecoration(
            color: NightMatchColors.card,
            borderRadius: BorderRadius.circular(MatchRadius.medium + 2),
            border: Border.all(
              color: NightMatchColors.chalk.withValues(alpha: 0.08),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: NightMatchColors.raised,
                  borderRadius: BorderRadius.circular(MatchRadius.medium - 2),
                ),
                alignment: Alignment.center,
                child: const AppIcon(
                  AppIcons.trophy,
                  size: 20,
                  color: NightMatchColors.accent,
                ),
              ),
              const SizedBox(width: MatchSpacing.medium),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.squadLeaguesEmptyTitle,
                      style: context.matchText.label.copyWith(fontSize: 15),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.squadLeaguesEmptyMessage,
                      style: context.matchText.caption,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
