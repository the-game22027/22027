import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/games/who_holds/domain/models/who_holds_end_summary.dart';
import 'package:the_game/features/battles/games/who_holds/domain/models/who_holds_round.dart';
import 'package:the_game/features/battles/games/who_holds/presentation/widgets/meen_play_parts.dart';
import 'package:the_game/features/battles/games/who_holds/presentation/widgets/meen_seats.dart';
import 'package:the_game/features/battles/games/who_holds/presentation/widgets/meen_world.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Computes banner copy, banner tone, and world mood for `MeenPlayView`.
(String, MeenBannerTone, MeenMode) describeMeenPlayStatus({
  required AppLocalizations l10n,
  required BattleState battle,
  required WhoHoldsRound round,
  required bool isLocked,
  String? lastWrongGuess,
}) {
  final youId = battle.youParticipantId;
  if (round.starMoment != null) {
    final winner = round.starMoment!.participantId;
    return (
      winner == youId
          ? l10n.whoHoldsPlayStarTitleYou(round.starAt)
          : l10n.whoHoldsPlayStarTitleOther(
              meenParticipantName(battle, winner, l10n.battleYou),
              round.starAt,
            ),
      MeenBannerTone.good,
      MeenMode.star,
    );
  }
  if (isLocked) {
    final sec = (round.wrongLockMs / 1000).round();
    final text = lastWrongGuess != null && lastWrongGuess.isNotEmpty
        ? l10n.whoHoldsPlayBannerLockedWithGuess(lastWrongGuess, sec)
        : l10n.whoHoldsPlayBannerLocked(sec);
    return (text, MeenBannerTone.bad, MeenMode.play);
  }
  final notice = round.lastNotice;
  if (notice == null) {
    return (
      l10n.whoHoldsPlayBannerDefault,
      MeenBannerTone.neutral,
      MeenMode.play,
    );
  }
  final owner = meenParticipantName(
    battle,
    notice.participantId ?? '',
    l10n.battleYou,
  );
  final guesser = meenParticipantName(
    battle,
    notice.guesserId ?? '',
    l10n.battleYou,
  );
  return switch (notice.kind) {
    WhoHoldsNoticeKind.right => (
      notice.guesserId == youId
          ? l10n.whoHoldsPlayBannerRight(notice.points ?? 3, owner)
          : l10n.whoHoldsPlayBannerOtherNamed(
              guesser,
              owner,
              notice.entityName ?? '',
              notice.points ?? 3,
            ),
      MeenBannerTone.good,
      MeenMode.win,
    ),
    WhoHoldsNoticeKind.caught => (
      l10n.whoHoldsPlayBannerCaught(
        guesser,
        notice.entityName ?? '',
        notice.points ?? 3,
      ),
      MeenBannerTone.bad,
      MeenMode.lose,
    ),
    WhoHoldsNoticeKind.survived => (
      notice.participantId == youId
          ? l10n.whoHoldsPlayBannerSurvived(
              notice.entityName ?? '',
              notice.points ?? 2,
            )
          : l10n.whoHoldsPlayBannerOtherSurvived(
              owner,
              notice.entityName ?? '',
              notice.points ?? 2,
            ),
      MeenBannerTone.good,
      MeenMode.win,
    ),
    WhoHoldsNoticeKind.left => (
      l10n.whoHoldsPlayBannerLeft(owner),
      MeenBannerTone.neutral,
      MeenMode.play,
    ),
    _ => (
      l10n.whoHoldsPlayBannerDefault,
      MeenBannerTone.neutral,
      MeenMode.play,
    ),
  };
}
