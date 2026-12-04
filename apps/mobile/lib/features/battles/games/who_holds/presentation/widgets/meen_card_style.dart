import 'dart:ui';

import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/who_holds/presentation/widgets/meen_card.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

class MeenCardStyle {
  const MeenCardStyle(
    this.bg,
    this.borderColor,
    this.borderWidth,
    this.status,
    this.statusBg,
    this.statusColor,
  );

  final Color bg;
  final Color borderColor;
  final double borderWidth;
  final String status;
  final Color statusBg;
  final Color statusColor;
}

MeenCardStyle resolveMeenCardStyle(MeenCardLook look, AppLocalizations l10n) =>
    switch (look) {
      MeenCardLook.rival => const MeenCardStyle(
        NightMatchColors.card,
        NightMatchColors.faintLine,
        1,
        '',
        NightMatchColors.raised,
        NightMatchColors.muted,
      ),
      MeenCardLook.target => MeenCardStyle(
        NightMatchColors.card,
        NightMatchColors.ink,
        2,
        l10n.whoHoldsCardStatusTarget,
        NightMatchColors.ink,
        NightMatchColors.pitchNight,
      ),
      MeenCardLook.caught => MeenCardStyle(
        NightMatchColors.right.withValues(alpha: 0.08),
        NightMatchColors.right,
        1.5,
        l10n.whoHoldsCardStatusCaught,
        NightMatchColors.right,
        NightMatchColors.onAccent,
      ),
      MeenCardLook.picking => MeenCardStyle(
        NightMatchColors.card,
        NightMatchColors.faintLine,
        1,
        l10n.whoHoldsCardStatusPicking,
        NightMatchColors.raised,
        NightMatchColors.muted,
      ),
      MeenCardLook.mine => MeenCardStyle(
        NightMatchColors.yellowCard.withValues(alpha: 0.06),
        NightMatchColors.yellowCard.withValues(alpha: 0.6),
        1.5,
        l10n.whoHoldsCardStatusMine,
        NightMatchColors.yellowCard,
        NightMatchColors.onAccent,
      ),
      MeenCardLook.survived => MeenCardStyle(
        NightMatchColors.right.withValues(alpha: 0.08),
        NightMatchColors.right,
        1.5,
        l10n.whoHoldsCardStatusSurvived(2),
        NightMatchColors.right,
        NightMatchColors.onAccent,
      ),
      MeenCardLook.ready => MeenCardStyle(
        NightMatchColors.yellowCard.withValues(alpha: 0.06),
        NightMatchColors.yellowCard.withValues(alpha: 0.6),
        1.5,
        l10n.whoHoldsCardStatusReady,
        NightMatchColors.right,
        NightMatchColors.onAccent,
      ),
    };
