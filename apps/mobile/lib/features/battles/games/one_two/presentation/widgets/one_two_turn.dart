import 'package:the_game/features/battles/games/one_two/domain/models/one_two_round.dart';

/// Whose move it is in a rally.
enum OneTwoTurn { myPass, rivalPass, myReceive, rivalReceive, done }

OneTwoTurn findOneTwoTurn(OneTwoRound round, String youId) =>
    switch (round.phase) {
      OneTwoPhase.closed => OneTwoTurn.done,
      OneTwoPhase.picking when round.passerId == youId => OneTwoTurn.myPass,
      OneTwoPhase.picking => OneTwoTurn.rivalPass,
      OneTwoPhase.answering when round.passerId == youId =>
        OneTwoTurn.rivalReceive,
      OneTwoPhase.answering => OneTwoTurn.myReceive,
    };
