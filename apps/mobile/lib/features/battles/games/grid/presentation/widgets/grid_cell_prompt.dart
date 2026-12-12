import 'package:the_game/features/battles/games/grid/domain/models/grid_round.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// What a player must be to fill the cell of [row] and [col], as one sentence (games UX pass
/// §11.1): «من إيطاليا ولعب في برشلونة», «لعب في برشلونة وريال مدريد», «لعب في برشلونة وكسب
/// كأس العالم». A pair of kinds the app does not know reads «row × col».
String describeGridCellPrompt(
  AppLocalizations l10n,
  GridCriterion row,
  GridCriterion col,
) {
  final pair = [row, col];
  GridCriterion? first(GridCriterionKind kind) =>
      pair.where((criterion) => criterion.kind == kind).firstOrNull;
  final clubs = pair.where((c) => c.kind == GridCriterionKind.club).toList();
  final country = first(GridCriterionKind.nationality)?.entity.name;
  final honour = first(GridCriterionKind.competitionWon)?.entity.name;
  return switch ((clubs.length, country, honour)) {
    (2, _, _) => l10n.gridPromptTwoClubs(
      clubs.first.entity.name,
      clubs.last.entity.name,
    ),
    (1, final country?, _) => l10n.gridPromptCountryClub(
      country,
      clubs.single.entity.name,
    ),
    (1, _, final honour?) => l10n.gridPromptClubHonour(
      clubs.single.entity.name,
      honour,
    ),
    (0, final country?, final honour?) => l10n.gridPromptCountryHonour(
      country,
      honour,
    ),
    _ => l10n.gridPromptPair(row.entity.name, col.entity.name),
  };
}
