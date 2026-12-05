import 'package:the_game/features/home/domain/models/hub_match_models.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Formats a timestamp in the device's local timezone as `2:30 م` (Arabic) or `2:30 PM` (English)
/// with Western digits. Server timestamps arrive in UTC and are converted to the user's region.
String formatMatchKickoffTime(DateTime kickoffAt, AppLocalizations l10n) {
  final local = kickoffAt.toLocal();
  final isArabic = l10n.localeName.startsWith('ar');
  final hour24 = local.hour;
  final isPm = hour24 >= 12;
  final hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
  final minute = local.minute.toString().padLeft(2, '0');
  final suffix = isArabic ? (isPm ? 'م' : 'ص') : (isPm ? 'PM' : 'AM');
  return '$hour12:$minute $suffix';
}

/// Short weekday name on the 5-day date strip (`Main.dc.html`).
String formatMatchStripWeekday(DateTime date, AppLocalizations l10n) =>
    switch (date.weekday) {
      DateTime.monday => l10n.matchesDateDayMon,
      DateTime.tuesday => l10n.matchesDateDayTue,
      DateTime.wednesday => l10n.matchesDateDayWed,
      DateTime.thursday => l10n.matchesDateDayThu,
      DateTime.friday => l10n.matchesDateDayFri,
      DateTime.saturday => l10n.matchesDateDaySat,
      _ => l10n.matchesDateDaySun,
    };

/// Formats remaining time before kickoff (`2س 14د` / `2h 14m`) with Western digits.
String formatLockCountdown(
  DateTime kickoffAt,
  DateTime nowUtc,
  AppLocalizations l10n,
) {
  final diff = kickoffAt.difference(nowUtc);
  final totalMinutes = diff.isNegative ? 0 : diff.inMinutes;
  final hours = totalMinutes ~/ 60;
  final minutes = totalMinutes % 60;
  final isArabic = l10n.localeName.startsWith('ar');
  if (hours <= 0) {
    return isArabic ? '$minutesد' : '${minutes}m';
  }
  return isArabic ? '$hoursس $minutesد' : '${hours}h ${minutes}m';
}

/// Formats MOTM remaining poll duration as `mm:ss` (`42:10`) with Western digits.
String formatMotmCountdown(Duration remaining) {
  final clampedSeconds = remaining.isNegative ? 0 : remaining.inSeconds;
  final minutes = (clampedSeconds ~/ 60).toString().padLeft(2, '0');
  final seconds = (clampedSeconds % 60).toString().padLeft(2, '0');
  return '$minutes:$seconds';
}

/// Names the predicted winner so RTL/LTR team order never confuses who wins (`docs/design/README.md`).
String formatNamedScorePick({
  required String homeName,
  required String awayName,
  required int homeGoals,
  required int awayGoals,
  required AppLocalizations l10n,
}) {
  if (homeGoals == awayGoals) {
    return l10n.predictionsDrawOutcome(homeGoals, awayGoals);
  }
  if (homeGoals > awayGoals) {
    return l10n.predictionsTeamWinsOutcome(homeName, homeGoals, awayGoals);
  }
  return l10n.predictionsTeamWinsOutcome(awayName, awayGoals, homeGoals);
}

/// Up to two space-separated initials (`محمد عادل` -> `م ع`, `Karim Sami` -> `KS`).
String extractDisplayInitials(String displayName) {
  final parts = displayName
      .trim()
      .split(RegExp(r'\s+'))
      .where((part) => part.isNotEmpty)
      .toList();
  if (parts.isEmpty) return '?';
  if (parts.length == 1) return parts.first.substring(0, 1);
  final hasArabic = RegExp(r'[\u0600-\u06FF]').hasMatch(displayName);
  final first = parts.first.substring(0, 1);
  final second = parts[1].substring(0, 1);
  return hasArabic ? '$first $second' : '$first$second'.toUpperCase();
}

/// Status caption under the `Details` scoreboard.
String formatMatchDetailsStatus(HubMatch match, AppLocalizations l10n) =>
    switch (match.status) {
      HubMatchStatus.finished => l10n.matchesCardFinishedPill,
      HubMatchStatus.live => l10n.matchesCardLivePill(
        '${match.liveMinute ?? 45}',
      ),
      HubMatchStatus.postponed => l10n.matchesCardPostponedPill,
      HubMatchStatus.cancelled ||
      HubMatchStatus.abandoned => l10n.matchesCardCancelledPill,
      _ => formatMatchKickoffTime(match.kickoffAt, l10n),
    };
