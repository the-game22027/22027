import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/confirm_sheet.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Asks the host before leaving the lobby: the room closes for everyone in it, who are sent out
/// with a notice (PO, 2026-11-30). Returns true when the host closes it.
Future<bool> askHostToCloseRoom(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  return askToConfirm(
    context,
    title: l10n.roomCloseAskTitle,
    body: l10n.roomCloseAskBody,
    stayLabel: l10n.roomStayButton,
    goLabel: l10n.roomCloseAndLeaveButton,
  );
}
