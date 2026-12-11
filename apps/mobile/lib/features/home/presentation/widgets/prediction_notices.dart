import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/core/design/components/top_notice.dart';
import 'package:the_game/core/errors/describe_error_for_user.dart';
import 'package:the_game/features/home/presentation/view_models/matches_hub_view_model.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Tells the player when a pick was saved, and when saving it failed (their value stays shown).
void listenToPredictionNotices(
  BuildContext context,
  WidgetRef ref,
  AppLocalizations l10n,
) {
  ref
    ..listen(
      matchesHubViewModelProvider.select(
        (hub) => hub.value?.isShowingSavedToast ?? false,
      ),
      (was, isShowing) {
        if (isShowing && !(was ?? false)) {
          TopNotice.show(
            context,
            l10n.predictionsSavedToastTitle,
            detail: l10n.predictionsSavedToastBody,
          );
        }
      },
    )
    ..listen(predictionSaveFailureProvider, (_, failure) {
      if (failure == null) return;
      TopNotice.show(
        context,
        l10n.predictionsSaveFailedTitle,
        detail: describeErrorForUser(failure.error, l10n),
      );
    });
}
