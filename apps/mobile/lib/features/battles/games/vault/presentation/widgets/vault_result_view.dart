import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/solid_card.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/engine/domain/events/battle_flow_events.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Round-over view for الخزنة (`VaultOpened.dc.html`): outcome title, revealed code,
/// every question with its server answer, and waiting notice for the next round.
class VaultResultView extends StatelessWidget {
  const VaultResultView({
    required this.battle,
    required this.result,
    required this.questions,
    super.key,
  });

  final BattleState battle;
  final RoundEnded result;
  final List<String> questions;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final code = _readCode(result.reveal);
    final openedBy = result.reveal['openedBy'] as String?;
    final youWon = openedBy == battle.youParticipantId;
    final winnerName = openedBy == null
        ? null
        : battle.findPlayer(openedBy)?.displayName;
    final yourPoints = result.pointsByParticipant[battle.youParticipantId] ?? 0;

    final (headline, accent) = youWon
        ? (l10n.vaultOpenedByYouTitle, NightMatchColors.accent)
        : winnerName != null
        ? (l10n.vaultOpenedByRivalTitle(winnerName), NightMatchColors.rival)
        : (l10n.vaultNobodyOpenedTitle, NightMatchColors.muted);

    return ListView(
      padding: EdgeInsetsDirectional.fromSTEB(
        MatchSpacing.extraLarge,
        MatchSpacing.large,
        MatchSpacing.extraLarge,
        MatchSpacing.bottomSafeGap + MediaQuery.paddingOf(context).bottom,
      ),
      children: [
        Text(
          headline,
          textAlign: TextAlign.center,
          style: context.matchText.headlineLarge.copyWith(
            fontSize: 42,
            color: accent,
          ),
        ),
        const SizedBox(height: MatchSpacing.medium),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < code.length; i++) ...[
              if (i > 0) const SizedBox(width: 10),
              Flexible(
                child: Container(
                  constraints: const BoxConstraints(
                    minWidth: 56,
                    minHeight: 68,
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                    color: NightMatchColors.raisedHigh,
                    borderRadius: BorderRadius.circular(MatchRadius.medium),
                    border: Border.all(color: accent, width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: accent.withValues(alpha: 0.3),
                        blurRadius: 18,
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(
                        '${code[i]}',
                        style: context.matchText.digits.copyWith(
                          fontSize: 36,
                          color: accent,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
        if (yourPoints > 0) ...[
          const SizedBox(height: MatchSpacing.small + 2),
          Text(
            l10n.vaultPointsEarnedSummary(yourPoints),
            textAlign: TextAlign.center,
            style: context.matchText.caption.copyWith(fontSize: 13),
          ),
        ],
        const SizedBox(height: MatchSpacing.extraLarge),
        SolidCard(
          radius: MatchRadius.large,
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: MatchSpacing.medium + 2,
            vertical: MatchSpacing.small,
          ),
          child: Column(
            children: [
              for (var i = 0; i < code.length; i++) ...[
                if (i > 0)
                  const Divider(
                    height: 1,
                    thickness: 1,
                    color: NightMatchColors.faintLine,
                  ),
                Padding(
                  padding: const EdgeInsetsDirectional.symmetric(vertical: 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          i < questions.length
                              ? questions[i]
                              : l10n.vaultQuestionNumber(i + 1),
                          style: context.matchText.body.copyWith(
                            fontSize: 13,
                            height: 1.5,
                          ),
                        ),
                      ),
                      const SizedBox(width: MatchSpacing.medium),
                      Container(
                        constraints: const BoxConstraints(
                          minWidth: 36,
                          minHeight: 36,
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        decoration: BoxDecoration(
                          color: NightMatchColors.raised,
                          borderRadius: BorderRadius.circular(
                            MatchRadius.small,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text(
                            '${code[i]}',
                            style: context.matchText.digits.copyWith(
                              fontSize: 20,
                              color: NightMatchColors.accent,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: MatchSpacing.extraLarge),
        Container(
          height: MatchSizes.buttonHeight,
          decoration: BoxDecoration(
            color: NightMatchColors.raised,
            borderRadius: BorderRadius.circular(MatchRadius.medium),
            border: Border.all(color: NightMatchColors.line),
          ),
          alignment: Alignment.center,
          child: Text(l10n.vaultNextVaultSoon, style: context.matchText.button),
        ),
      ],
    );
  }
}

List<int> _readCode(Map<String, Object?> reveal) {
  final raw = reveal['code'];
  if (raw is! List) return const [];
  return [
    for (final item in raw)
      if (item is num) item.toInt(),
  ];
}
