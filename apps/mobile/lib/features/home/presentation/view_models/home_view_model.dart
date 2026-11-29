import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/core/session/player_profile_revision.dart';
import 'package:the_game/features/home/domain/models/player_profile.dart';
import 'package:the_game/features/home/home_providers.dart';

/// Loads the signed-in player's profile for the home screen, refetching whenever the app
/// saves a profile change elsewhere.
class HomeViewModel extends AsyncNotifier<PlayerProfile> {
  @override
  Future<PlayerProfile> build() {
    ref.watch(playerProfileRevisionProvider);
    return ref.watch(homeRepositoryProvider).fetchCurrentPlayerProfile();
  }
}

final currentPlayerProfileProvider =
    AsyncNotifierProvider.autoDispose<HomeViewModel, PlayerProfile>(
      HomeViewModel.new,
    );
