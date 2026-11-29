import 'package:api_client/api_client.dart';

import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/core/time/parse_server_timestamp.dart';
import 'package:the_game/features/battles/lobby/data/mappers/room_mappers.dart';
import 'package:the_game/features/battles/lobby/data/services/play_state_service.dart';
import 'package:the_game/features/battles/lobby/domain/models/play_state.dart';
import 'package:the_game/features/battles/lobby/domain/repositories/play_state_repository.dart';

/// [PlayStateRepository] over the REST API.
class ApiPlayStateRepository implements PlayStateRepository {
  const ApiPlayStateRepository(this._service);

  final PlayStateService _service;

  @override
  Future<PlayState> fetchPlayState() async {
    final playState = await _service.fetchPlayState();
    final queue = playState.queue;
    final room = playState.room;
    return PlayState(
      room: room == null ? null : convertBattleRoom(room),
      serverTime: parseServerTimestamp(playState.serverTime),
      queuedTicket: queue == null ? null : convertMatchmakingTicket(queue),
      battleId: playState.battle?.battleId,
      battleStatus: playState.battle?.status,
    );
  }

  @override
  Future<MatchmakingTicket> joinMatchmaking([GameType? gameType]) async =>
      convertMatchmakingTicket(
        await _service.joinMatchmaking(
          JoinMatchmakingDto(
            gameType: gameType == null
                ? null
                : JoinMatchmakingDtoGameTypeEnum.values.firstWhere(
                    (value) => value.value == convertGameTypeToCode(gameType),
                  ),
          ),
        ),
      );

  @override
  Future<void> leaveMatchmaking() => _service.leaveMatchmaking();

  @override
  Future<String> fetchSignedInUserId() async => (await _service.fetchMe()).id;
}
