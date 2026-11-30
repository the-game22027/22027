import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/confirm_sheet.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Asks before leaving the queue (artboard `ArenaLeave`): leaving costs the place in it.
/// Returns true when the player leaves.
Future<bool> askToLeaveSearch(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  return askToConfirm(
    context,
    title: l10n.battleLeaveSearchTitle,
    body: l10n.battleLeaveSearchBody,
    stayLabel: l10n.battleKeepSearchingButton,
    goLabel: l10n.battleLeaveSearchButton,
  );
}
