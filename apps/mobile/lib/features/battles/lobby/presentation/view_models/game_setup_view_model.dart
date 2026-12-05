import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/core/errors/app_error.dart';
import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/features/battles/battles_providers.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_view_model.dart';
import 'package:the_game/features/battles/lobby/domain/models/battle_room.dart';
import 'package:the_game/features/battles/lobby/domain/models/room_limits.dart';

/// Customizing one game before its room is made (artboard `GameSetup`, ADR-0032): how many rounds,
/// which topics, which level.
class GameSetupState {
  const GameSetupState({
    required this.gameType,
    required this.rounds,
    this.topics = const [],
    this.pickedTopicSlugs = const [],
    this.level = RoomDifficultyLevel.mixed,
    this.isSaving = false,
    this.errorCode,
    this.isCreated = false,
  });

  final GameType gameType;
  final int rounds;
  final List<BattleTopic> topics;

  /// Empty means every topic.
  final List<String> pickedTopicSlugs;
  final RoomDifficultyLevel level;
  final bool isSaving;
  final String? errorCode;
  final bool isCreated;

  GameRoundLimits get limits => findRoundLimits(gameType);

  /// How many rounds the picked topics can fill at [level]; null until the topics are known.
  int? countRoundsAtLevel(RoomDifficultyLevel level) {
    if (topics.isEmpty) return null;
    final shown = pickedTopicSlugs.isEmpty
        ? topics
        : topics.where((topic) => pickedTopicSlugs.contains(topic.slug));
    return shown.fold<int>(
      0,
      (sum, topic) => sum + topic.countRoundsAtLevel(level),
    );
  }

  bool canFillRoundsAtLevel(RoomDifficultyLevel level) {
    final count = countRoundsAtLevel(level);
    return count == null || count >= rounds;
  }

  GameSetupState copyWith({
    int? rounds,
    List<BattleTopic>? topics,
    List<String>? pickedTopicSlugs,
    RoomDifficultyLevel? level,
    bool? isSaving,
    String? Function()? errorCode,
    bool? isCreated,
  }) => GameSetupState(
    gameType: gameType,
    rounds: rounds ?? this.rounds,
    topics: topics ?? this.topics,
    pickedTopicSlugs: pickedTopicSlugs ?? this.pickedTopicSlugs,
    level: level ?? this.level,
    isSaving: isSaving ?? this.isSaving,
    errorCode: errorCode == null ? this.errorCode : errorCode(),
    isCreated: isCreated ?? this.isCreated,
  );
}

class GameSetupViewModel extends Notifier<GameSetupState> {
  GameSetupViewModel(this.gameType);

  final GameType gameType;

  @override
  GameSetupState build() {
    Future.microtask(_loadTopics);
    return GameSetupState(
      gameType: gameType,
      rounds: findRoundLimits(gameType).officialRounds,
    );
  }

  void changeRounds(int change) {
    final next = (state.rounds + change).clamp(1, state.limits.maxRounds);
    state = state.copyWith(rounds: next, errorCode: () => null);
    _fallBackToMixedWhenLevelTooSmall();
  }

  /// Picking everything clears the others; a topic past the limit is ignored.
  void toggleTopic(String slug) {
    final picked = state.pickedTopicSlugs;
    if (picked.contains(slug)) {
      state = state.copyWith(
        pickedTopicSlugs: picked.where((picked) => picked != slug).toList(),
      );
    } else if (picked.length < maxRoomTopics) {
      state = state.copyWith(pickedTopicSlugs: [...picked, slug]);
    }
    _fallBackToMixedWhenLevelTooSmall();
  }

  void pickEveryTopic() {
    state = state.copyWith(pickedTopicSlugs: const []);
    _fallBackToMixedWhenLevelTooSmall();
  }

  void pickLevel(RoomDifficultyLevel level) {
    if (state.canFillRoundsAtLevel(level)) state = state.copyWith(level: level);
  }

  void _fallBackToMixedWhenLevelTooSmall() {
    if (!state.canFillRoundsAtLevel(state.level)) {
      state = state.copyWith(level: RoomDifficultyLevel.mixed);
    }
  }

  /// Makes the room with this one game, the topics and the level, then invites any
  /// [inviteUserIds] picked from the Squad bench.
  Future<void> createRoomWithThisGame({
    List<String> inviteUserIds = const [],
  }) async {
    if (state.isSaving) return;
    state = state.copyWith(isSaving: true, errorCode: () => null);
    try {
      final session = ref.read(battleSessionProvider.notifier);
      await session.createRoom(gameType);
      await session.updateRoom(
        segments: [
          RoomSegmentChoice(gameType: gameType, roundCount: state.rounds),
        ],
        topics: state.pickedTopicSlugs,
        difficultyLevel: state.level,
      );
      if (inviteUserIds.isNotEmpty) {
        try {
          await session.inviteFriends(inviteUserIds);
        } on AppError {
          // The room is open; the host can still invite friends from the lobby.
        }
      }
      if (ref.mounted) state = state.copyWith(isSaving: false, isCreated: true);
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
    try {
      final topics = await ref
          .read(roomsRepositoryProvider)
          .fetchTopicsForGame(gameType);
      if (ref.mounted) state = state.copyWith(topics: topics);
    } on AppError {
      return; // Every topic stays available; the choices show when the connection is back.
    }
  }
}

final gameSetupViewModelProvider = NotifierProvider.autoDispose
    .family<GameSetupViewModel, GameSetupState, GameType>(
      GameSetupViewModel.new,
    );
