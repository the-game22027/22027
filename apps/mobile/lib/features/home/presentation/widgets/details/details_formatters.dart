/// Text for the match details screen, from server values and the server clock only.
library;

import 'package:the_game/features/home/domain/models/hub_detail_models.dart';
import 'package:the_game/features/home/domain/models/hub_match_facts_models.dart';
import 'package:the_game/features/home/domain/models/hub_preview_models.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// "In 3 h 12 min" / "Kickoff in 48 min"; null once kickoff has passed.
String? formatKickoffCountdown(
  DateTime kickoffAt,
  DateTime serverTime,
  AppLocalizations l10n,
) {
  final remaining = kickoffAt.difference(serverTime);
  if (remaining.isNegative) return null;
  final hours = remaining.inHours;
  final minutes = remaining.inMinutes.remainder(60);
  return hours == 0
      ? l10n.matchDetailsKickoffInMinutes(minutes)
      : l10n.matchDetailsKickoffIn(hours, minutes);
}

/// `63'` or `90+2'`.
String formatEventMinute(HubMatchEvent event) => event.extraMinute == null
    ? "${event.minute}'"
    : "${event.minute}+${event.extraMinute}'";

String formatEventKind(HubEventType type, AppLocalizations l10n) =>
    switch (type) {
      HubEventType.goal => l10n.matchDetailsEventGoal,
      HubEventType.ownGoal => l10n.matchDetailsEventOwnGoal,
      HubEventType.penaltyGoal => l10n.matchDetailsEventPenaltyGoal,
      HubEventType.missedPenalty => l10n.matchDetailsEventMissedPenalty,
      HubEventType.yellowCard => l10n.matchDetailsEventYellowCard,
      HubEventType.redCard => l10n.matchDetailsEventRedCard,
      HubEventType.substitution ||
      HubEventType.unknown => l10n.matchDetailsEventSubstitution,
    };

/// The second line of an event: "Goal · Assist X", "For Y", or just the kind.
String formatEventDetail(HubMatchEvent event, AppLocalizations l10n) {
  final related = event.relatedPlayerName;
  final kind = formatEventKind(event.type, l10n);
  if (related == null) return kind;
  return event.type == HubEventType.substitution
      ? l10n.matchDetailsEventSubstitutedFor(related)
      : '$kind · ${l10n.matchDetailsEventAssist(related)}';
}

String formatStatLabel(HubStatKey key, AppLocalizations l10n) => switch (key) {
  HubStatKey.possession => l10n.matchDetailsStatPossession,
  HubStatKey.shots => l10n.matchDetailsStatShots,
  HubStatKey.shotsOnTarget => l10n.matchDetailsStatShotsOnTarget,
  HubStatKey.corners || HubStatKey.unknown => l10n.matchDetailsStatCorners,
};

/// `54%` for possession, a whole number for counts.
String formatStatValue(HubStatKey key, double value) {
  final number = value == value.roundToDouble()
      ? value.toInt().toString()
      : value.toStringAsFixed(1);
  return key == HubStatKey.possession ? '$number%' : number;
}

({String letter, String label}) formatFormResult(
  HubFormResult result,
  AppLocalizations l10n,
) => switch (result) {
  HubFormResult.win => (
    letter: l10n.matchDetailsFormWinLetter,
    label: l10n.matchDetailsFormWin,
  ),
  HubFormResult.draw => (
    letter: l10n.matchDetailsFormDrawLetter,
    label: l10n.matchDetailsFormDraw,
  ),
  HubFormResult.loss => (
    letter: l10n.matchDetailsFormLossLetter,
    label: l10n.matchDetailsFormLoss,
  ),
};

/// One decimal, as the provider rates: `8.1`.
String formatRating(double rating) => rating.toStringAsFixed(1);

/// `4-3-3` kept left to right inside Arabic text, which would otherwise show it as `3-3-4`.
String formatFormation(String formation) => '\u2066$formation\u2069';

/// The first two words of a club's full name: `RCD Espanyol de Barcelona` → `RCD Espanyol`
/// (product owner, 2026-12-04), so two names and the score fit one row.
String shortenTeamName(String name) =>
    name.trim().split(RegExp(r'\s+')).take(2).join(' ');

/// The details bundle with every team name shortened, once, before the sections draw it.
HubMatchDetailsBundle shortenTeamNames(HubMatchDetailsBundle details) {
  final match = details.match;
  final headToHead = details.preview?.headToHead;
  return details.copyWith(
    match: match.copyWith(
      homeTeam: match.homeTeam.copyWith(
        name: shortenTeamName(match.homeTeam.name),
      ),
      awayTeam: match.awayTeam.copyWith(
        name: shortenTeamName(match.awayTeam.name),
      ),
    ),
    preview: headToHead == null
        ? details.preview
        : details.preview!.copyWith(
            headToHead: headToHead.copyWith(
              meetings: [
                for (final meeting in headToHead.meetings)
                  meeting.copyWith(
                    homeTeamName: shortenTeamName(meeting.homeTeamName),
                    awayTeamName: shortenTeamName(meeting.awayTeamName),
                  ),
              ],
            ),
          ),
  );
}
