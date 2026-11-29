import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/home/presentation/widgets/matches_formatters.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The day's title that stays at the top while the timeline scrolls: "النهارده" and under it the
/// date and how many matches (`MainNextB`). Western digits, the month in the app's language.
class MatchesDayHeaderDelegate extends SliverPersistentHeaderDelegate {
  const MatchesDayHeaderDelegate({
    required this.dayUtc,
    required this.isToday,
    required this.matchCount,
    required this.l10n,
  });

  final DateTime dayUtc;
  final bool isToday;

  /// Null while the day loads.
  final int? matchCount;
  final AppLocalizations l10n;

  static const height = 44.0;

  @override
  double get minExtent => height;

  @override
  double get maxExtent => height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final weekday = formatMatchStripWeekday(dayUtc, l10n);
    final month = DateFormat.MMMM(l10n.localeName).format(dayUtc);
    final date = '$weekday ${dayUtc.day} $month';
    final count = matchCount;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            NightMatchColors.pitchNight.withValues(alpha: 0.95),
            NightMatchColors.pitchNight.withValues(alpha: 0),
          ],
        ),
      ),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              isToday ? l10n.matchesDateToday : weekday,
              style: context.matchText.headline.copyWith(fontSize: 22),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                count == null
                    ? date
                    : '${isToday ? date : '${dayUtc.day} $month'} · '
                          '${l10n.matchesDayCount(count)}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.matchText.caption.copyWith(fontSize: 13),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(MatchesDayHeaderDelegate oldDelegate) =>
      oldDelegate.dayUtc != dayUtc ||
      oldDelegate.isToday != isToday ||
      oldDelegate.matchCount != matchCount ||
      oldDelegate.l10n.localeName != l10n.localeName;
}
