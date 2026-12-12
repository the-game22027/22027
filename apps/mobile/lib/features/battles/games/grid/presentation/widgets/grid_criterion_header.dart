import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/components/network_crest.dart';
import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/grid/domain/models/grid_round.dart';
import 'package:the_game/features/battles/games/grid/presentation/widgets/grid_cell_painters.dart';

/// One row or column title of the board (games UX pass §11.1): the club's crest or the country's
/// flag the server sent, a trophy for a competition or award won, and the name under it. The
/// short code shows while a logo loads, or when there is none.
class GridCriterionHeader extends StatelessWidget {
  const GridCriterionHeader({required this.criterion, super.key});

  final GridCriterion criterion;

  static const _markSize = 32.0;

  @override
  Widget build(BuildContext context) {
    final entity = criterion.entity;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox.square(dimension: _markSize, child: _buildMark()),
        const SizedBox(height: 4),
        Text(
          entity.name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: context.matchText.label.copyWith(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            height: 1.2,
          ),
        ),
      ],
    );
  }

  Widget _buildMark() {
    final logoUrl = criterion.entity.logoUrl;
    if (criterion.kind == GridCriterionKind.competitionWon && logoUrl == null) {
      return const DecoratedBox(
        decoration: BoxDecoration(
          color: NightMatchColors.raisedHigh,
          shape: BoxShape.circle,
        ),
        child: Center(
          child: AppIcon(
            AppIcons.trophy,
            size: 18,
            color: NightMatchColors.yellowCard,
          ),
        ),
      );
    }
    return NetworkCrest(
      code: shortGridCriterionCode(criterion.entity),
      imageUrl: logoUrl,
      size: _markSize,
    );
  }
}
