import 'package:the_game/features/home/domain/models/player_profile.dart';

/// Read-only profile summary for the home screen (`GET /v1/me`, API §6.2).
abstract interface class HomeRepository {
  Future<PlayerProfile> fetchCurrentPlayerProfile();
}
