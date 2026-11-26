import 'package:the_game/features/battles/engine/domain/models/battle_command_result.dart';
import 'package:the_game/features/battles/engine/domain/ports/round_command_sender.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_view_model.dart';

/// The `AUCTION` commands (`08 §11`, `WEBSOCKET.md` §3).
class AuctionActions {
  const AuctionActions(this._sender);

  final RoundCommandSender _sender;

  /// `auction:pick`: the picker chooses list 0, 1 or 2 (`08` §11.1).
  Future<BattleCommandResult> pickList(int list) =>
      _sender.sendRoundCommand('auction:pick', {'list': list});

  /// `auction:bid`: opens or raises. A bid of the whole list is the all-in; the server refuses
  /// `BID_TOO_LOW` and `BID_TOO_HIGH`.
  Future<BattleCommandResult> bid(int amount) =>
      _sender.sendRoundCommand('auction:bid', {'amount': amount});

  /// `auction:call` ("اتفضل ورّيني"): the last bidder must now prove the bid.
  Future<BattleCommandResult> callBid() =>
      _sender.sendRoundCommand('auction:call', const {});

  /// `auction:answer`: a name during your proof or your steal. The verdict arrives as
  /// `auction:answered`.
  Future<BattleCommandResult> answer(String text) =>
      _sender.sendRoundCommand('auction:answer', {
        'answer': {'text': text},
      });
}

/// `session.auction.…`: the game's commands on the battles session (ADR-0028).
extension AuctionActionsOfSession on BattleSessionViewModel {
  AuctionActions get auction => AuctionActions(this);
}
