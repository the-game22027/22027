import 'package:the_game/features/home/data/mappers/home_mappers.dart';
import 'package:the_game/features/home/data/services/home_service.dart';
import 'package:the_game/features/home/domain/models/player_profile.dart';
import 'package:the_game/features/home/domain/repositories/home_repository.dart';

/// [HomeRepository] over the REST API.
class ApiHomeRepository implements HomeRepository {
  const ApiHomeRepository(this._service);

  final HomeService _service;

  @override
  Future<PlayerProfile> fetchCurrentPlayerProfile() async =>
      convertMeToPlayerProfile(await _service.fetchMe());
}
