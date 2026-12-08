import 'package:the_game/features/battles/games/lineup/domain/models/lineup_round.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Translates a `LINEUP` role code or line (`08 §14.4`) into the player's language.
String translateLineupRole(LineupSlotSpec spec, AppLocalizations l10n) =>
    switch (spec.role?.toUpperCase()) {
      'GK' => l10n.lineupRoleGk,
      'LB' => l10n.lineupRoleLb,
      'CB' => l10n.lineupRoleCb,
      'RB' => l10n.lineupRoleRb,
      'DM' => l10n.lineupRoleDm,
      'CM' => l10n.lineupRoleCm,
      'AM' => l10n.lineupRoleAm,
      'LM' => l10n.lineupRoleLm,
      'RM' => l10n.lineupRoleRm,
      'LW' => l10n.lineupRoleLw,
      'RW' => l10n.lineupRoleRw,
      'SS' => l10n.lineupRoleSs,
      'CF' => l10n.lineupRoleCf,
      _ => switch (spec.line.toUpperCase()) {
        'GK' => l10n.lineupRoleGk,
        'DEF' => l10n.lineupRoleDef,
        'MID' => l10n.lineupRoleMid,
        'FWD' => l10n.lineupRoleFwd,
        _ => spec.line,
      },
    };

/// Formats `1:00` or `0:38` in Western digits as on `LineupPlay.dc.html`.
String formatLineupClock(int seconds) =>
    '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
