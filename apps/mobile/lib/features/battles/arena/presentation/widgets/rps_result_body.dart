import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/arena/presentation/widgets/rps_choice_card.dart';
import 'package:the_game/features/battles/engine/domain/models/rock_paper_scissors.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Who starts, as the server revealed it (artboard `GridRpsResult`): both throws face to face,
/// the winner's lit, then who starts and why. The server starts round 1 or the next attempt on
/// its own; the footer only says which one is coming.
class RpsResultBody extends StatelessWidget {
  const RpsResultBody({
    required this.result,
    required this.myParticipantId,
    required this.rivalName,
    super.key,
  });

  final RockPaperScissorsAttemptResult result;
  final String myParticipantId;
  final String rivalName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = context.matchText;
    final mine = _pickOf(isMine: true);
    final rivals = _pickOf(isMine: false);
    final winnerId = result.winnerId;
    final didIWin = winnerId == myParticipantId;
    final isTie = winnerId == null;
    final (title, titleColor) = isTie
        ? (l10n.rpsTie, NightMatchColors.ink)
        : didIWin
        ? (l10n.rpsYouStart, NightMatchColors.accent)
        : (l10n.rpsRivalStarts(rivalName), NightMatchColors.rival);
    final reason = mine == rivals || isTie
        ? null
        : _describeWhy(didIWin ? mine : rivals, l10n);
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        MatchSpacing.extraLarge,
        80,
        MatchSpacing.extraLarge,
        34,
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _card(
                mine,
                l10n.rpsYou,
                NightMatchColors.accent,
                isTie || didIWin,
                isTie,
              ),
              Text(
                'VS',
                style: text.digits.copyWith(
                  fontSize: 28,
                  color: NightMatchColors.muted,
                ),
              ),
              _card(
                rivals,
                rivalName,
                NightMatchColors.rival,
                isTie || !didIWin,
                isTie,
              ),
            ],
          ),
          const SizedBox(height: 50),
          Semantics(
            liveRegion: true,
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: text.headline.copyWith(
                fontSize: 44,
                height: 1.2,
                color: titleColor,
              ),
            ),
          ),
          if (reason != null) ...[
            const SizedBox(height: 8),
            Text(
              reason,
              textAlign: TextAlign.center,
              style: text.body.copyWith(
                fontSize: 17,
                color: NightMatchColors.muted,
              ),
            ),
          ],
          const Spacer(),
          _ComingNext(
            label: isTie ? l10n.rpsTryAgainSoon : l10n.rpsGameStartingSoon,
          ),
        ],
      ),
    );
  }

  RockPaperScissorsChoice _pickOf({required bool isMine}) =>
      result.picks
          .where((pick) => (pick.participantId == myParticipantId) == isMine)
          .firstOrNull
          ?.choice ??
      RockPaperScissorsChoice.unknown;

  /// A winner lights its card; on a tie neither is lit and neither rests.
  Widget _card(
    RockPaperScissorsChoice choice,
    String owner,
    Color color,
    bool isWinnerOrTie,
    bool isTie,
  ) => SizedBox(
    width: 140,
    height: 180,
    child: RpsChoiceCard(
      choice: choice,
      owner: owner,
      color: color,
      isLit: isWinnerOrTie && !isTie,
      isDimmed: !isWinnerOrTie,
      iconSize: 56,
      labelSize: 18,
    ),
  );

  static String _describeWhy(
    RockPaperScissorsChoice winning,
    AppLocalizations l10n,
  ) => switch (winning) {
    RockPaperScissorsChoice.paper => l10n.rpsPaperBeatsRock,
    RockPaperScissorsChoice.rock => l10n.rpsRockBeatsScissors,
    RockPaperScissorsChoice.scissors ||
    RockPaperScissorsChoice.unknown => l10n.rpsScissorsBeatsPaper,
  };
}

class _ComingNext extends StatelessWidget {
  const _ComingNext({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Container(
    height: 56,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: NightMatchColors.raised,
      borderRadius: BorderRadius.circular(MatchRadius.medium),
      border: Border.all(color: NightMatchColors.line),
    ),
    child: Text(
      label,
      style: context.matchText.label.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}
