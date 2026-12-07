import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/core/session/player_profile_reload_request.dart';
import 'package:the_game/core/session/session_controller.dart';
import 'package:the_game/features/account/account_providers.dart';
import 'package:the_game/features/account/domain/models/player_account_profile.dart';

/// The profile screen: loads the player's profile and saves the edited fields.
class ProfileViewModel extends AsyncNotifier<PlayerAccountProfile> {
  @override
  Future<PlayerAccountProfile> build() {
    // Any page's pull to refresh asks again, so a profile that failed offline loads once online.
    ref.watch(playerProfileReloadRequestProvider);
    return ref.read(profileRepositoryProvider).fetchPlayerAccountProfile();
  }

  /// Sends only the fields that differ from the loaded profile. The username is required
  /// (ADR-0031), so the form refuses an empty one before this runs. Returns false when nothing
  /// changed. Failures are rethrown for the form to show.
  Future<bool> saveChangedFields({
    required String displayName,
    required String username,
    String? favouriteTeamId,
    bool updateFavouriteTeam = false,
  }) async {
    final profile = state.requireValue;
    final hasNewDisplayName = displayName != profile.displayName;
    final hasNewUsername = username != (profile.username ?? '');
    final hasNewTeam =
        updateFavouriteTeam && favouriteTeamId != profile.favouriteTeamId;
    if (!hasNewDisplayName && !hasNewUsername && !hasNewTeam) return false;
    final saved = await ref
        .read(profileRepositoryProvider)
        .updatePlayerAccountProfile(
          ProfileChanges(
            displayName: hasNewDisplayName ? displayName : null,
            username: hasNewUsername ? username : null,
            favouriteTeamId: hasNewTeam ? favouriteTeamId : null,
            removeFavouriteTeam: hasNewTeam && favouriteTeamId == null,
          ),
        );
    await ref
        .read(sessionControllerProvider.notifier)
        .rememberWhetherProfileSetupIsNeeded(saved.username == null);
    if (ref.mounted) state = AsyncData(saved);
    return true;
  }

  /// Uploads a new profile photo and updates the loaded profile state (ADR-0041).
  Future<PlayerAccountProfile> uploadAvatar(
    Uint8List bytes,
    String filename,
  ) async {
    final saved = await ref
        .read(profileRepositoryProvider)
        .uploadAvatar(bytes, filename);
    if (ref.mounted) state = AsyncData(saved);
    return saved;
  }

  /// Removes the player's profile photo and updates the loaded profile state (ADR-0041).
  Future<PlayerAccountProfile> removeAvatar() async {
    final saved = await ref.read(profileRepositoryProvider).deleteAvatar();
    if (ref.mounted) state = AsyncData(saved);
    return saved;
  }
}

final profileViewModelProvider =
    AsyncNotifierProvider.autoDispose<ProfileViewModel, PlayerAccountProfile>(
      ProfileViewModel.new,
    );
