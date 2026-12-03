import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/world_look.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_bar_of_state.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/battle_scaffold.dart';
import 'package:the_game/features/battles/games/radar/domain/models/radar_round.dart';
import 'package:the_game/features/battles/games/radar/presentation/widgets/radar_deal_card.dart';
import 'package:the_game/features/battles/games/radar/presentation/widgets/radar_hide_bar.dart';
import 'package:the_game/features/battles/games/radar/presentation/widgets/radar_world.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// `RadarDeal`: pick which of your three players to hide for the rival (`08` §22.1). Your pick is
/// only yours until the server answers; then the button waits for the rival.
class RadarDealView extends StatefulWidget {
  const RadarDealView({
    required this.battle,
    required this.round,
    required this.rivalName,
    required this.onHide,
    super.key,
  });

  final BattleState battle;
  final RadarRound round;
  final String rivalName;
  final Future<void> Function(int cardIndex) onHide;

  @override
  State<RadarDealView> createState() => _RadarDealViewState();
}

class _RadarDealViewState extends State<RadarDealView> {
  int _chosen = 0;
  bool _isSending = false;

  Future<void> _hide() async {
    setState(() => _isSending = true);
    await widget.onHide(_chosen);
    if (mounted) setState(() => _isSending = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final round = widget.round;
    final rival = widget.rivalName;
    final hasHidden = round.hidden != null;
    final chosen = hasHidden
        ? round.cards.indexWhere(
            (card) => card.entity.entityId == round.hidden!.entity.entityId,
          )
        : _chosen;
    final isRivalDone = round.hiddenBy.any(
      (id) => id != widget.battle.youParticipantId,
    );
    final hideMs = (widget.battle.publicConfig['hideMs'] as num?)?.toInt();
    final chosenName = chosen >= 0 && chosen < round.cards.length
        ? round.cards[chosen].entity.name
        : '';
    return BattleScaffold(
      world: const RadarWorld(
        mode: RadarMode.deal,
        presence: WorldPresence.faint,
      ),
      bar: BattleBarOfState(battle: widget.battle),
      body: SingleChildScrollView(
        padding: const EdgeInsetsDirectional.fromSTEB(
          MatchSpacing.screenGutter,
          MatchSpacing.small,
          MatchSpacing.screenGutter,
          MatchSpacing.large,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    l10n.radarDealTitle(rival),
                    style: context.matchText.headline.copyWith(
                      fontSize: 24,
                      height: 1.2,
                      color: NightMatchColors.accent,
                    ),
                  ),
                ),
                _RivalStatus(
                  text: isRivalDone
                      ? l10n.radarDealRivalHid(rival)
                      : l10n.radarDealRivalChoosing(rival),
                  color: isRivalDone
                      ? NightMatchColors.right
                      : NightMatchColors.muted,
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              l10n.radarDealHint,
              style: context.matchText.caption.copyWith(
                fontSize: 13,
                height: 1.6,
              ),
            ),
            const SizedBox(height: MatchSpacing.large),
            for (final (index, card) in round.cards.indexed) ...[
              if (index > 0) const SizedBox(height: 10),
              RadarDealCard(
                card: card,
                isChosen: index == chosen,
                onTap: hasHidden ? null : () => setState(() => _chosen = index),
              ),
            ],
          ],
        ),
      ),
      answerBar: RadarHideBar(
        prompt: hasHidden
            ? l10n.radarDealChosen(chosenName)
            : l10n.radarDealChosen(chosenName),
        deadline: round.hideDeadlineAt,
        totalTime: Duration(milliseconds: hideMs ?? 10000),
        buttonLabel: hasHidden
            ? l10n.radarDealWaiting(rival)
            : l10n.radarDealHide,
        onPressed: hasHidden || _isSending || round.cards.isEmpty
            ? null
            : _hide,
      ),
    );
  }
}

class _RivalStatus extends StatelessWidget {
  const _RivalStatus({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      DecoratedBox(
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        child: const SizedBox.square(dimension: 8),
      ),
      const SizedBox(width: 6),
      Text(text, style: context.matchText.caption),
    ],
  );
}
