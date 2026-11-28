import 'package:the_game/features/battles/games/mines/domain/models/mines_round.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Joins a `MINES` round's criteria into the display title (e.g. "ريال مدريد × فرنسا").
String formatMinesCategory(
  List<MinesCriterion> criteria,
  AppLocalizations l10n,
) {
  final parts = <String>[];
  for (final criterion in criteria) {
    final label = switch (criterion.kind) {
      MinesCriterionKind.club ||
      MinesCriterionKind.nationality => criterion.entity?.name ?? '',
      MinesCriterionKind.decade => switch (criterion.fromYear) {
        final year? => l10n.minesDecade(year, year + 9),
        null => '',
      },
      MinesCriterionKind.unknown => criterion.entity?.name ?? '',
    };
    if (label.isNotEmpty) parts.add(label);
  }
  return parts.join(' × ');
}
