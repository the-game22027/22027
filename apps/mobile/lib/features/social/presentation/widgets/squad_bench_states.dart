import 'package:flutter/material.dart';
import 'package:the_game/core/design/components/pressable_surface.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/social/presentation/widgets/squad_bench_avatar.dart';
import 'package:the_game/features/social/presentation/widgets/squad_bench_extras.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Empty bench prompt banner pointing players to Discover (`SquadNextEmpty.dc.html`).
class SquadBenchEmptyBanner extends StatelessWidget {
  const SquadBenchEmptyBanner({required this.onOpenDiscover, super.key});

  final VoidCallback onOpenDiscover;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      key: const Key('squad-bench-empty-banner'),
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 14,
        vertical: MatchSpacing.medium,
      ),
      decoration: BoxDecoration(
        color: NightMatchColors.card,
        borderRadius: BorderRadius.circular(MatchRadius.medium + 2),
        border: Border.all(
          color: NightMatchColors.rival.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              l10n.squadBenchEmptyBanner,
              style: context.matchText.body.copyWith(fontSize: 13, height: 1.6),
            ),
          ),
          const SizedBox(width: MatchSpacing.medium),
          Material(
            color: NightMatchColors.raised,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(MatchRadius.medium - 2),
              side: BorderSide(
                color: NightMatchColors.rival.withValues(alpha: 0.5),
              ),
            ),
            child: PressableSurface(
              key: const Key('squad-bench-discover-cta'),
              onTap: onOpenDiscover,
              borderRadius: BorderRadius.circular(MatchRadius.medium - 2),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 40),
                child: Padding(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: 14,
                  ),
                  child: Center(
                    child: Text(
                      l10n.squadBenchDiscoverButton,
                      style: context.matchText.label.copyWith(
                        fontSize: 13,
                        color: NightMatchColors.rival,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Loading placeholder seats while friends load from the server.
class SquadBenchLoadingRow extends StatelessWidget {
  const SquadBenchLoadingRow({super.key});

  @override
  Widget build(BuildContext context) => Row(
    key: const Key('squad-bench-loading'),
    children: [
      const SquadBenchMeSeat(),
      for (var i = 0; i < 3; i++) ...[
        const SizedBox(width: MatchSpacing.small),
        SizedBox(
          width: squadBenchSeatWidth,
          child: Column(
            children: [
              Container(
                width: squadBenchAvatarSize,
                height: squadBenchAvatarSize,
                decoration: const BoxDecoration(
                  color: NightMatchColors.raised,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                width: 40,
                height: 10,
                decoration: BoxDecoration(
                  color: NightMatchColors.raised,
                  borderRadius: BorderRadius.circular(MatchRadius.pill),
                ),
              ),
            ],
          ),
        ),
      ],
    ],
  );
}
