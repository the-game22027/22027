import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/core/design/components/top_notice.dart';
import 'package:the_game/core/errors/describe_error_for_user.dart';
import 'package:the_game/features/account/account_providers.dart';
import 'package:the_game/features/account/domain/ports/avatar_image_picker.dart';
import 'package:the_game/features/account/presentation/view_models/profile_view_model.dart';
import 'package:the_game/features/account/presentation/widgets/avatar_photo_sheet.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Opens the profile photo sheet, picks or removes the photo, and calls the server (ADR-0041).
/// Returns the updated `avatarUrl` (which may be `null` if removed) or `null` if cancelled/failed.
Future<void> changeProfileAvatar(
  BuildContext context,
  WidgetRef ref, {
  required bool hasPhoto,
  ValueChanged<bool>? onBusyChanged,
}) async {
  final choice = await showAvatarPhotoSheet(context, hasPhoto: hasPhoto);
  if (choice == null || !context.mounted) return;
  if (choice == AvatarPhotoChoice.remove) {
    await removeProfileAvatar(context, ref, onBusyChanged: onBusyChanged);
    return;
  }

  final source = switch (choice) {
    AvatarPhotoChoice.gallery => AvatarPhotoSource.gallery,
    AvatarPhotoChoice.camera => AvatarPhotoSource.camera,
    AvatarPhotoChoice.remove => AvatarPhotoSource.gallery,
  };
  final picked = await ref.read(avatarImagePickerProvider).pick(source);
  if (picked == null || !context.mounted) return;

  onBusyChanged?.call(true);
  try {
    await ref
        .read(profileViewModelProvider.notifier)
        .uploadAvatar(picked.bytes, picked.filename);
    if (!context.mounted) return;
    TopNotice.show(context, AppLocalizations.of(context).avatarUpdatedNotice);
  } on Object catch (error) {
    if (!context.mounted) return;
    TopNotice.show(
      context,
      describeErrorForUser(error, AppLocalizations.of(context)),
    );
  } finally {
    onBusyChanged?.call(false);
  }
}

/// Removes the player's profile photo directly (used by the sheet and the explicit remove pill).
Future<void> removeProfileAvatar(
  BuildContext context,
  WidgetRef ref, {
  ValueChanged<bool>? onBusyChanged,
}) async {
  onBusyChanged?.call(true);
  try {
    await ref.read(profileViewModelProvider.notifier).removeAvatar();
    if (!context.mounted) return;
    TopNotice.show(context, AppLocalizations.of(context).avatarRemovedNotice);
  } on Object catch (error) {
    if (!context.mounted) return;
    TopNotice.show(
      context,
      describeErrorForUser(error, AppLocalizations.of(context)),
    );
  } finally {
    onBusyChanged?.call(false);
  }
}
