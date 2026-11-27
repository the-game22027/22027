import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/features/account/account_providers.dart';
import 'package:the_game/features/account/domain/models/player_account_profile.dart';

/// The profile screen: loads the player's profile and saves the edited fields.
class ProfileViewModel extends AsyncNotifier<PlayerAccountProfile> {
  @override
  Future<PlayerAccountProfile> build() =>
      ref.read(profileRepositoryProvider).fetchPlayerAccountProfile();

  /// Sends only the fields that differ from the loaded profile; an empty [username] removes
  /// it. Returns false when nothing changed. Failures are rethrown for the form to show.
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
            username: hasNewUsername && username.isNotEmpty ? username : null,
            removeUsername: hasNewUsername && username.isEmpty,
            favouriteTeamId: hasNewTeam ? favouriteTeamId : null,
            removeFavouriteTeam: hasNewTeam && favouriteTeamId == null,
          ),
        );
    if (ref.mounted) state = AsyncData(saved);
    return true;
  }
}

final profileViewModelProvider =
    AsyncNotifierProvider.autoDispose<ProfileViewModel, PlayerAccountProfile>(
      ProfileViewModel.new,
    );
