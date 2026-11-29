import 'package:the_game/features/account/data/mappers/account_mappers.dart';
import 'package:the_game/features/account/data/services/me_service.dart';
import 'package:the_game/features/account/domain/models/player_account_profile.dart';
import 'package:the_game/features/account/domain/repositories/profile_repository.dart';

/// [ProfileRepository] over the REST API. [onProfileChanged] runs after every save, so other
/// features can reload the player's profile.
class ApiProfileRepository implements ProfileRepository {
  const ApiProfileRepository(this._service, {void Function()? onProfileChanged})
    : _onProfileChanged = onProfileChanged;

  final MeService _service;
  final void Function()? _onProfileChanged;

  @override
  Future<PlayerAccountProfile> fetchPlayerAccountProfile() async =>
      convertMeToProfile(await _service.fetchMe());

  @override
  Future<PlayerAccountProfile> updatePlayerAccountProfile(
    ProfileChanges changes,
  ) async {
    final me = await _service.updateMe(convertProfileChangesToRequest(changes));
    _onProfileChanged?.call();
    return convertMeToProfile(me);
  }

  @override
  Future<void> requestAccountDeletion() => _service.deleteMe();
}
