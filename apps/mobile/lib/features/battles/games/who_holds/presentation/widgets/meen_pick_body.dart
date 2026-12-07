import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/games/who_holds/domain/models/who_holds_models.dart';
import 'package:the_game/features/battles/games/who_holds/domain/models/who_holds_round.dart';
import 'package:the_game/features/battles/games/who_holds/presentation/widgets/meen_card.dart';
import 'package:the_game/features/battles/games/who_holds/presentation/widgets/meen_pick_footer.dart';
import 'package:the_game/features/battles/games/who_holds/presentation/widgets/meen_seats.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Choose-condition and ready-waiting sections of `MeenPickView`.
List<Widget> buildMeenChooseOrReadyChildren({
  required BuildContext context,
  required BattleState battle,
  required WhoHoldsRound round,
  required List<WhoHoldsCondition> conditions,
  required int chosenIndex,
  required bool isChoosing,
  required ValueChanged<int> onSelectCondition,
}) {
  final l10n = AppLocalizations.of(context);
  final mySeat = round.seatOf(battle.youParticipantId);
  final myAvatarUrl = battle.findPlayer(battle.youParticipantId)?.avatarUrl;
  final shown = isChoosing
      ? (conditions.isNotEmpty ? conditions[chosenIndex].label : '')
      : round.myCard?.shown?.label ?? '';
  final hidden = isChoosing
      ? (conditions.length > 1 ? conditions[1 - chosenIndex].label : null)
      : round.myCard?.hidden?.label;
  final tiles = _previewTiles(round.myCard, hidden);

  if (isChoosing) {
    return [
      Text(l10n.whoHoldsChooseHeading, style: context.matchText.label),
      const SizedBox(height: MatchSpacing.small),
      for (var i = 0; i < conditions.length; i++) ...[
        if (i > 0) const SizedBox(height: MatchSpacing.small),
        MeenShowOptionButton(
          condition: conditions[i],
          isSelected: i == chosenIndex,
          isBroader: i == (round.pendingConditions?.broader ?? 0),
          onTap: () => onSelectCondition(i),
        ),
      ],
      const SizedBox(height: MatchSpacing.small),
      Text(l10n.whoHoldsChooseNote, style: context.matchText.caption),
      const SizedBox(height: MatchSpacing.medium),
      Text(l10n.whoHoldsChooseCardCaption, style: context.matchText.caption),
      const SizedBox(height: 6),
      MeenCard(
        look: MeenCardLook.mine,
        playerName: l10n.battleYou,
        avatarUrl: myAvatarUrl,
        score: mySeat.count,
        shownLabel: shown,
        hiddenLabel: hidden,
        tiles: tiles,
        answer: round.myCard?.entityName,
      ),
    ];
  }

  return [
    Text(l10n.whoHoldsReadyCardCaption, style: context.matchText.caption),
    const SizedBox(height: 6),
    MeenCard(
      look: MeenCardLook.ready,
      playerName: l10n.battleYou,
      avatarUrl: myAvatarUrl,
      score: mySeat.count,
      shownLabel: shown,
      hiddenLabel: hidden,
      tiles: tiles,
      answer: round.myCard?.entityName,
    ),
    const SizedBox(height: MatchSpacing.medium),
    for (final id in round.activeSeatIds)
      if (id != battle.youParticipantId) ...[
        MeenSeatStatusRow(
          name: meenParticipantName(battle, id, l10n.battleYou),
          isReady:
              round.seatOf(id).state == WhoHoldsSeatState.ready ||
              round.seatOf(id).state == WhoHoldsSeatState.onTable,
        ),
        const SizedBox(height: 6),
      ],
  ];
}

List<WhoHoldsTile> _previewTiles(WhoHoldsMyCard? card, String? hiddenLabel) {
  if (card == null) return const [];
  if (card.tiles.isNotEmpty) return card.tiles;
  return [
    ...card.facts,
    WhoHoldsTile(
      axis: WhoHoldsTileAxis.hiddenCondition,
      isOpen: false,
      value: WhoHoldsTileValue(label: hiddenLabel ?? ''),
    ),
  ];
}
