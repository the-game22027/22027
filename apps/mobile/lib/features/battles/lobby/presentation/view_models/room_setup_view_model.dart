import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/core/errors/app_error.dart';
import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/battles/battles_providers.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_view_model.dart';
import 'package:the_game/features/battles/lobby/domain/models/battle_room.dart';
import 'package:the_game/features/battles/lobby/domain/models/room_draft.dart';

/// Setting up a room (artboard `RoomSetup`): the draft, the topics the games can offer, and the
/// save in flight.
class RoomSetupState {
  const RoomSetupState({
    required this.draft,
    this.topics = const [],
    this.isSaving = false,
    this.errorCode,
    this.isSaved = false,
  });

  final RoomDraft draft;

  /// Topics of the chosen games, named in the player's language, without duplicates.
  final List<BattleTopic> topics;
  final bool isSaving;

  /// The server's refusal (`INVALID_SEGMENTS`, `PLAYER_BUSY`, `INVALID_TOPICS`, …).
  final String? errorCode;
  final bool isSaved;

  RoomSetupState copyWith({
    RoomDraft? draft,
    List<BattleTopic>? topics,
    bool? isSaving,
    String? Function()? errorCode,
    bool? isSaved,
  }) => RoomSetupState(
    draft: draft ?? this.draft,
    topics: topics ?? this.topics,
    isSaving: isSaving ?? this.isSaving,
    errorCode: errorCode == null ? this.errorCode : errorCode(),
    isSaved: isSaved ?? this.isSaved,
  );
}

/// The family argument says whether the room already exists (the host edits it in the lobby)
/// or is created by the save.
class RoomSetupViewModel extends Notifier<RoomSetupState> {
  RoomSetupViewModel(this.isEditing);

  final bool isEditing;
  final _topicsByGame = <GameType, List<BattleTopic>>{};

  @override
  RoomSetupState build() {
    final room = isEditing ? ref.read(battleSessionProvider).room : null;
    final draft = room == null ? RoomDraft.starter() : RoomDraft.fromRoom(room);
    Future.microtask(_loadTopics);
    return RoomSetupState(draft: draft);
  }

  void pickLength(RoomLength length) => _change(state.draft.withLength(length));

  void changeRounds(int index, int change) =>
      _change(state.draft.withRoundsChanged(index, change));

  void removeGame(int index) {
    if (state.draft.segments.length <= 1) return;
    _change(state.draft.withSegmentRemoved(index));
  }

  void addGame(GameType gameType) =>
      _change(state.draft.withGameAdded(gameType));

  void toggleTopic(String slug) => _change(state.draft.withTopicToggled(slug));

  void pickGeneralTopic() => _change(state.draft.withGeneralTopic());

  void pickLevel(RoomDifficultyLevel level) =>
      _change(state.draft.copyWith(level: level));

  void _change(RoomDraft draft) {
    state = state.copyWith(draft: draft, errorCode: () => null);
    Future.microtask(_loadTopics);
  }

  /// Creates the room (or updates the one the host is in) with the draft.
  /// When creating a new room, any [inviteUserIds] picked from the Squad bench are invited.
  Future<void> save({List<String> inviteUserIds = const []}) async {
    if (state.isSaving) return;
    state = state.copyWith(isSaving: true, errorCode: () => null);
    final draft = state.draft;
    try {
      final session = ref.read(battleSessionProvider.notifier);
      if (!isEditing) await session.createRoom(draft.segments.first.gameType);
      await session.updateRoom(
        segments: draft.toChoices(),
        topics: draft.topics,
        difficultyLevel: draft.level,
      );
      if (!isEditing && inviteUserIds.isNotEmpty) {
        try {
          await session.inviteFriends(inviteUserIds);
        } on AppError {
          // The room is open; the host can still invite friends from the lobby.
        }
      }
      if (ref.mounted) state = state.copyWith(isSaving: false, isSaved: true);
    } on AppError catch (error) {
      if (!ref.mounted) return;
      state = state.copyWith(
        isSaving: false,
        errorCode: () =>
            error is ApiProblemError ? error.problem.code : 'UNEXPECTED',
      );
    }
  }

  Future<void> _loadTopics() async {
    final games = state.draft.segments
        .map((segment) => segment.gameType)
        .toSet();
    final repository = ref.read(roomsRepositoryProvider);
    try {
      for (final game in games.where(
        (game) => !_topicsByGame.containsKey(game),
      )) {
        _topicsByGame[game] = await repository.fetchTopicsForGame(game);
      }
    } on AppError {
      return; // General stays available; the topics show when the connection is back.
    }
    if (!ref.mounted) return;
    final bySlug = <String, BattleTopic>{};
    for (final game in games) {
      for (final topic in _topicsByGame[game] ?? const <BattleTopic>[]) {
        bySlug.putIfAbsent(topic.slug, () => topic);
      }
    }
    state = state.copyWith(topics: bySlug.values.toList());
  }
}

final roomSetupViewModelProvider = NotifierProvider.autoDispose
    .family<RoomSetupViewModel, RoomSetupState, bool>(RoomSetupViewModel.new);
