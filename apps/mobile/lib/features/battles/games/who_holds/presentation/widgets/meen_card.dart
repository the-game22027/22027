import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/who_holds/domain/models/who_holds_models.dart';
import 'package:the_game/features/battles/games/who_holds/presentation/widgets/meen_card_parts.dart';
import 'package:the_game/features/battles/games/who_holds/presentation/widgets/meen_seats.dart';
import 'package:the_game/features/battles/games/who_holds/presentation/widgets/meen_tile.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Every visual look of `MeenCard` (`design/preview/project/MeenCard.dc.html`).
enum MeenCardLook { rival, target, caught, picking, mine, survived, ready }

/// One player's card on the table or in your pick preview (`MeenCard.dc.html`).
class MeenCard extends StatelessWidget {
  const MeenCard({
    required this.look,
    required this.playerName,
    required this.score,
    this.avatarUrl,
    this.shownLabel = '',
    this.hiddenLabel,
    this.tiles = const [],
    this.answer,
    this.statusOverride,
    this.onTap,
    super.key,
  });

  final MeenCardLook look;
  final String playerName;
  final String? avatarUrl;
  final int score;
  final String shownLabel;
  final String? hiddenLabel;
  final List<WhoHoldsTile> tiles;
  final String? answer;
  final String? statusOverride;
  final VoidCallback? onTap;

  bool get _isMine =>
      look == MeenCardLook.mine ||
      look == MeenCardLook.survived ||
      look == MeenCardLook.ready;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final style = resolveMeenCardStyle(look, l10n);
    final status = statusOverride ?? style.status;
    final seatColor = _isMine
        ? NightMatchColors.accent
        : NightMatchColors.rival;
    final answerColor =
        look == MeenCardLook.caught || look == MeenCardLook.survived
        ? NightMatchColors.right
        : NightMatchColors.yellowCard;

    final cardBody = Container(
      padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 12, 12),
      decoration: BoxDecoration(
        color: style.bg,
        borderRadius: BorderRadius.circular(MatchSpacing.large),
        border: Border.all(color: style.borderColor, width: style.borderWidth),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MeenCardHeaderRow(
            initials: meenInitials(playerName),
            avatarUrl: avatarUrl,
            name: playerName,
            score: score,
            seatColor: seatColor,
            status: status,
            statusBg: style.statusBg,
            statusColor: style.statusColor,
          ),
          if (answer != null && answer!.isNotEmpty) ...[
            const SizedBox(height: MatchSpacing.small),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  look == MeenCardLook.caught
                      ? l10n.whoHoldsCardAnswerWas
                      : l10n.whoHoldsCardAnswerYours,
                  style: context.matchText.caption,
                ),
                const SizedBox(width: MatchSpacing.small),
                Expanded(
                  child: Text(
                    answer!,
                    style: context.matchText.headline.copyWith(
                      fontSize: 24,
                      height: 1.15,
                      color: answerColor,
                    ),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: MatchSpacing.small),
          if (look == MeenCardLook.picking)
            MeenPickingPlaceholder(label: l10n.whoHoldsCardPickingBody)
          else ...[
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                if (shownLabel.isNotEmpty)
                  MeenConditionChip(
                    text: l10n.whoHoldsCardShownPrefix(shownLabel),
                    isHidden: false,
                  ),
                if (_isMine && hiddenLabel != null && hiddenLabel!.isNotEmpty)
                  MeenConditionChip(
                    text: l10n.whoHoldsCardHiddenPrefix(hiddenLabel!),
                    isHidden: true,
                  ),
              ],
            ),
            const SizedBox(height: MatchSpacing.small),
            Row(
              children: [
                for (var i = 0; i < 7; i++) ...[
                  if (i > 0) const SizedBox(width: MatchSpacing.tiny),
                  Expanded(
                    child: MeenTile(
                      tile: i < tiles.length
                          ? tiles[i]
                          : WhoHoldsTile(
                              axis: defaultWhoHoldsAxes[i],
                              isOpen: false,
                            ),
                      isMine: _isMine,
                      forceOpen:
                          look == MeenCardLook.caught ||
                          look == MeenCardLook.survived,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );

    if (onTap == null) return cardBody;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(MatchSpacing.large),
        child: cardBody,
      ),
    );
  }
}
