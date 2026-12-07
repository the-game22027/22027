import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/core/design/components/top_notice.dart';
import 'package:the_game/core/errors/describe_error_for_user.dart';
import 'package:the_game/features/social/presentation/view_models/social_actions_view_model.dart';
import 'package:the_game/features/social/presentation/widgets/avatar_report_sheet.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Prompts for a reason and submits a profile photo report to the server (ADR-0041).
Future<void> reportUserAvatar(
  BuildContext context,
  WidgetRef ref, {
  required String userId,
}) async {
  final reason = await showAvatarReportSheet(context);
  if (reason == null || !context.mounted) return;
  try {
    await ref
        .read(socialActionsViewModelProvider.notifier)
        .reportAvatar(userId, reason: reason);
    if (!context.mounted) return;
    TopNotice.show(
      context,
      AppLocalizations.of(context).avatarReportSentNotice,
    );
  } on Object catch (error) {
    if (!context.mounted) return;
    TopNotice.show(
      context,
      describeErrorForUser(error, AppLocalizations.of(context)),
    );
  }
}
