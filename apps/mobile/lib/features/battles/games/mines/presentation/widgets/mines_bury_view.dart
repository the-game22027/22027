import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/answer_bar.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_bar_of_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_scaffold.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/server_clock_ticker.dart';
import 'package:the_game/features/battles/games/mines/domain/models/mines_round.dart';
import 'package:the_game/features/battles/games/mines/presentation/view_models/mines_rules.dart';
import 'package:the_game/features/battles/games/mines/presentation/widgets/minefield_world.dart';
import 'package:the_game/features/battles/games/mines/presentation/widgets/mines_bury_header_card.dart';
import 'package:the_game/features/battles/games/mines/presentation/widgets/mines_bury_slots_card.dart';
import 'package:the_game/features/battles/games/mines/presentation/widgets/mines_category_format.dart';
import 'package:the_game/features/battles/games/mines/presentation/widgets/mines_notice_banner.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Secret burying phase of `MINES` (`MinesPlay.dc.html`, `start="bury"`).
class MinesBuryView extends StatelessWidget {
  const MinesBuryView({
    required this.battle,
    required this.round,
    required this.rules,
    required this.isBusy,
    required this.onBury,
    this.alert,
    super.key,
  });

  final BattleState battle;
  final MinesRound round;
  final MinesRules rules;
  final bool isBusy;
  final ValueChanged<String> onBury;
  final MinesBanner? alert;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final category = formatMinesCategory(round.criteria, l10n);
    final total = rules.minesPerPlayer;
    final buried = round.yourMines;
    final allBuried = total != null && buried.length >= total;
    final nextMineNo = total == null
        ? buried.length + 1
        : (buried.length + 1).clamp(1, total);
    final wrongLeft = round.wrongTriesLeft;

    return ServerClockSelector<int>(
      select: (serverNow) => round.buryDeadlineAt == null
          ? 0
          : countSecondsLeft(round.buryDeadlineAt!, serverNow),
      builder: (context, leftSec) {
        final clockColor = leftSec <= 5
            ? NightMatchColors.wrong
            : NightMatchColors.accent;

        return BattleScaffold(
          world: const MinefieldWorld(mode: MinefieldMode.bury),
          bar: BattleBarOfState(battle: battle),
          body: ListView(
            padding: const EdgeInsetsDirectional.fromSTEB(
              MatchSpacing.extraLarge,
              MatchSpacing.medium,
              MatchSpacing.extraLarge,
              MatchSpacing.large,
            ),
            children: [
              MinesBuryHeaderCard(
                category: category,
                answerCount: round.answerCount,
                minesTotal: total,
                clockText: formatClock(leftSec),
                clockColor: clockColor,
                wrongTriesLeft: wrongLeft,
                maxWrongTries: rules.maxWrongTries,
              ),
              const SizedBox(height: MatchSpacing.medium),
              MinesBurySlotsCard(buried: buried, total: total),
              const SizedBox(height: MatchSpacing.medium),
              if (alert case final activeAlert?)
                MinesNoticeBanner(banner: activeAlert)
              else
                Container(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: MatchSpacing.large,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: NightMatchColors.card,
                    borderRadius: BorderRadius.circular(MatchRadius.medium),
                    border: Border.all(
                      color: NightMatchColors.chalk.withValues(alpha: 0.10),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        allBuried
                            ? l10n.minesBuryAllDoneTitle
                            : l10n.minesBurySecretTitle,
                        style: context.matchText.label.copyWith(fontSize: 13),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        allBuried
                            ? l10n.minesBuryAllDoneBody
                            : l10n.minesBurySecretBody,
                        style: context.matchText.caption.copyWith(height: 1.55),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          answerBar: allBuried
              ? null
              : AnswerBar(
                  prompt: l10n.minesBuryPrompt(nextMineNo, category),
                  placeholder: l10n.minesBuryPlaceholder(category),
                  sendLabel: l10n.minesBurySend,
                  deadline: round.buryDeadlineAt,
                  totalTime: rules.buryDuration,
                  isEnabled: !isBusy && (wrongLeft == null || wrongLeft > 0),
                  onSubmitted: onBury,
                ),
        );
      },
    );
  }
}
