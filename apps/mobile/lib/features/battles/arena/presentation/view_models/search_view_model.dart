import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_command_result.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_socket_status.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_view_model.dart';

/// The search for a random match (artboard `ArenaSearching`): connect the socket, join the one
/// random queue once it is up, and say why the server refused if it did. With a [gameType] it
/// joins that game's own queue instead (the server runs those in development, where a bot
/// answers after a few seconds: the demo of one game).
class SearchState {
  const SearchState({this.hasJoined = false, this.refusalCode});

  final bool hasJoined;

  /// `PLAYER_BUSY`, `NO_CONTENT`, `NOT_CONNECTED`, … from the server's ack or error.
  final String? refusalCode;
}

class SearchViewModel extends Notifier<SearchState> {
  SearchViewModel(this.gameType);

  final GameType? gameType;

  @override
  SearchState build() {
    ref.listen(battleSessionProvider.select((session) => session.connection), (
      _,
      status,
    ) {
      if (status == BattleSocketStatus.connected) unawaited(_joinQueueOnce());
    });
    ref.listen(
      battleSessionProvider.select((session) => session.lastServerError),
      (_, error) {
        if (error != null && state.hasJoined) {
          state = SearchState(hasJoined: true, refusalCode: error.code);
        }
      },
    );
    return const SearchState();
  }

  /// Starts the search: joins at once when connected, otherwise after the socket connects.
  void startSearching() {
    final session = ref.read(battleSessionProvider);
    if (session.connection == BattleSocketStatus.connected) {
      unawaited(_joinQueueOnce());
    } else {
      ref.read(battleSessionProvider.notifier).connect();
    }
  }

  /// The player gave up waiting; the server takes the ticket out of the queue.
  Future<void> stopSearching() async {
    await ref.read(battleSessionProvider.notifier).leaveMatchmaking();
  }

  Future<void> _joinQueueOnce() async {
    if (state.hasJoined) return;
    state = const SearchState(hasJoined: true);
    final result = await ref
        .read(battleSessionProvider.notifier)
        .joinMatchmaking(gameType);
    if (result is BattleCommandRejected && ref.mounted) {
      state = SearchState(hasJoined: true, refusalCode: result.code);
    }
  }
}

final searchViewModelProvider = NotifierProvider.autoDispose
    .family<SearchViewModel, SearchState, GameType?>(SearchViewModel.new);
