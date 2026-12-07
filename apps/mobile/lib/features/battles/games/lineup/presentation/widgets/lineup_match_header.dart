import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/lineup/domain/models/lineup_teams.dart';
import 'package:the_game/features/battles/games/lineup/presentation/widgets/lineup_round_clock.dart';
import 'package:the_game/features/battles/games/lineup/presentation/widgets/lineup_team_crest.dart';
import 'package:the_game/features/battles/games/lineup/presentation/widgets/lineup_title.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Splits a server `LINEUP` title into the team heading and the match subtitle (`08 §14.4`).
({String heading, String? subtitle}) splitLineupTitle(
  String rawTitle,
  AppLocalizations l10n,
) {
  final parts = parseLineupTitle(rawTitle);
  if (parts.opponent == null && parts.description == null) {
    return (heading: rawTitle, subtitle: null);
  }
  final subtitle = [
    if (parts.opponent case final opponent?) l10n.lineupVersusTeam(opponent),
    ?parts.description,
  ].join(' · ');
  return (
    heading: l10n.lineupTeamHeading(parts.team),
    subtitle: subtitle.isEmpty ? null : subtitle,
  );
}

/// The top match card of `LineupPlay.dc.html`: the two teams side by side, crest (their logo from the
/// server, or their short code) over name, with the
/// round timer between them. The team whose lineup you write is lit in the accent and tagged; the
/// team it played stays quiet. Under them, the match line (stage, competition, score) in full.
class LineupMatchHeader extends StatelessWidget {
  const LineupMatchHeader({
    required this.title,
    required this.isDone,
    this.teams,
    this.roundDeadlineAt,
    this.hasHintsScheduled = false,
    this.areHintsOut = false,
    super.key,
  });

  final String title;

  /// Both teams with their logos from the server; null from an older bundle, then the title is cut.
  final LineupTeams? teams;
  final bool isDone;
  final DateTime? roundDeadlineAt;
  final bool hasHintsScheduled;
  final bool areHintsOut;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final parsed = parseLineupTitle(title);
    final team = teams?.team ?? LineupTeam(name: parsed.team);
    final opponent = teams != null
        ? teams!.opponent
        : parsed.opponent == null
        ? null
        : LineupTeam(name: parsed.opponent!);
    final matchLine = teams != null ? teams!.matchLine : parsed.description;
    final hintStatus = isDone
        ? l10n.lineupHintsDone
        : areHintsOut
        ? l10n.lineupHintsOut
        : hasHintsScheduled
        ? l10n.lineupHintsScheduled
        : '';
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(
        MatchSpacing.small,
        MatchSpacing.medium,
        MatchSpacing.small,
        MatchSpacing.small,
      ),
      decoration: BoxDecoration(
        color: NightMatchColors.card,
        borderRadius: BorderRadius.circular(MatchRadius.medium),
        border: Border.all(color: NightMatchColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _TeamColumn(
                  team: team,
                  isYours: !isDone,
                  tag: isDone ? null : l10n.lineupYouWriteFor,
                ),
              ),
              SizedBox(
                width: 84,
                child: LineupRoundClock(
                  isDone: isDone,
                  roundDeadlineAt: roundDeadlineAt,
                  hintStatus: hintStatus,
                ),
              ),
              Expanded(
                child: opponent == null
                    ? const SizedBox.shrink()
                    : _TeamColumn(team: opponent, isYours: false),
              ),
            ],
          ),
          if (matchLine case final description?) ...[
            const SizedBox(height: MatchSpacing.small),
            Text(
              description,
              textAlign: TextAlign.center,
              style: context.matchText.caption.copyWith(
                fontSize: 11.5,
                height: 1.3,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// One team: its crest over its name. Yours is lit in the accent with a small tag under the name.
class _TeamColumn extends StatelessWidget {
  const _TeamColumn({required this.team, required this.isYours, this.tag});

  final LineupTeam team;
  final bool isYours;
  final String? tag;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      LineupTeamCrest(
        name: team.name,
        imageUrl: team.logoUrl,
        size: 44,
        color: isYours ? NightMatchColors.accent : NightMatchColors.muted,
        isLit: isYours,
      ),
      const SizedBox(height: 6),
      Text(
        team.name,
        textAlign: TextAlign.center,
        style: context.matchText.label.copyWith(
          fontSize: 13.5,
          fontWeight: isYours ? FontWeight.w700 : FontWeight.w500,
          height: 1.2,
          color: isYours ? NightMatchColors.ink : NightMatchColors.muted,
        ),
      ),
      if (tag case final tag?) ...[
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: 8,
            vertical: 2,
          ),
          decoration: BoxDecoration(
            color: NightMatchColors.accent.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(MatchRadius.pill),
          ),
          child: Text(
            tag,
            textAlign: TextAlign.center,
            style: context.matchText.caption.copyWith(
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              color: NightMatchColors.accent,
            ),
          ),
        ),
      ],
    ],
  );
}
