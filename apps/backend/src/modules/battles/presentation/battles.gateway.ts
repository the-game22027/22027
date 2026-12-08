import {
  MessageBody,
  type OnGatewayConnection,
  type OnGatewayDisconnect,
  type OnGatewayInit,
  SubscribeMessage,
  WebSocketGateway,
} from '@nestjs/websockets';
import { Inject } from '@nestjs/common';
import type { Namespace, Socket } from 'socket.io';
import { type AuthContext, SocketAuthenticator } from '@modules/auth';
import { CLOCK, type Clock } from '@shared/kernel';
import { BattleEngine } from '../application/battle-engine';
import type { Ack } from '../application/live-battle';
import { MatchmakingService } from '../application/matchmaking.service';
import { RoomService } from '../application/room.service';
import { RoomActionRefusedError } from '../domain/battle-errors';
import {
  answerCommand,
  auctionBidCommand,
  auctionCallCommand,
  auctionPickCommand,
  bridgePickCommand,
  threadAnswerCommand,
  imposterClueCommand,
  imposterGuessCommand,
  imposterVoteCommand,
  threadJumpCommand,
  buzzCommand,
  forfeitCommand,
  gridClaimCommand,
  gridSkipCommand,
  joinMatchmakingCommand,
  leaveMatchmakingCommand,
  minesTextCommand,
  oneTwoPassCommand,
  pressCallCommand,
  pressProveCommand,
  pressStackCommand,
  radarGuessCommand,
  forgedAccuseCommand,
  forgedCleanCommand,
  forgedForgeCommand,
  forgedLensCommand,
  radarHideCommand,
  radarScoutCommand,
  exclusiveClearCommand,
  exclusiveLockCommand,
  exclusivePickCommand,
  siegeMoveCommand,
  exclusiveReadCommand,
  exclusiveWriteCommand,
  whoHoldsEndCommand,
  whoHoldsGuessCommand,
  whoHoldsPickCommand,
  whoHoldsShowCommand,
  readyCommand,
  resyncCommand,
  roomResyncCommand,
  vaultTryCommand,
  hexPickCommand,
  rockPaperScissorsPickCommand,
  timeSyncCommand,
} from './battle-commands';
import { SocketBattleNotifier, userChannel } from './socket-battle-notifier';
import type { z } from 'zod';

const userIdOf = (socket: Socket): string => (socket.data as { auth: AuthContext }).auth.userId;

/** Reads `clientMsgId` even from a malformed payload, so the ack can still name the command. */
const clientMsgIdOf = (body: unknown): string =>
  typeof (body as { clientMsgId?: unknown } | null)?.clientMsgId === 'string'
    ? (body as { clientMsgId: string }).clientMsgId
    : '';

/** The `/battles` namespace (WEBSOCKET.md). Thin: checks payloads, then hands commands to the application. */
@WebSocketGateway({ namespace: '/battles' })
export class BattlesGateway
  implements OnGatewayInit<Namespace>, OnGatewayConnection<Socket>, OnGatewayDisconnect<Socket>
{
  constructor(
    private readonly authenticator: SocketAuthenticator,
    private readonly notifier: SocketBattleNotifier,
    private readonly engine: BattleEngine,
    private readonly matchmaking: MatchmakingService,
    private readonly rooms: RoomService,
    @Inject(CLOCK) private readonly clock: Clock,
  ) {}

  afterInit(namespace: Namespace): void {
    namespace.use(this.authenticator.middleware());
    this.notifier.attach(namespace);
  }

  async handleConnection(socket: Socket): Promise<void> {
    const userId = userIdOf(socket);
    await socket.join(userChannel(userId));
    this.matchmaking.userCameBack(userId);
    await this.engine.userConnected(userId);
  }

  /** Only the user's last socket counts as leaving: another device may still be playing. */
  async handleDisconnect(socket: Socket): Promise<void> {
    const userId = userIdOf(socket);
    if (await this.notifier.isUserConnected(userId)) return;
    this.matchmaking.userWentOffline(userId);
    await this.engine.userDisconnected(userId);
  }

  @SubscribeMessage('time:sync')
  timeSync(@MessageBody() body: unknown): { t0: number | null; serverTime: string } {
    const parsed = timeSyncCommand.safeParse(body);
    return { t0: parsed.success ? parsed.data.t0 : null, serverTime: this.clock.now().toISOString() };
  }

  @SubscribeMessage('matchmaking:join')
  async joinMatchmaking(socket: Socket, body: unknown): Promise<Ack> {
    return this.withPayload(joinMatchmakingCommand, body, async (command) => {
      const code = await this.matchmaking.join(userIdOf(socket), command.gameType ?? null);
      return code
        ? { clientMsgId: command.clientMsgId, accepted: false, code }
        : { clientMsgId: command.clientMsgId, accepted: true };
    });
  }

  @SubscribeMessage('matchmaking:leave')
  async leaveMatchmaking(socket: Socket, body: unknown): Promise<Ack> {
    return this.withPayload(leaveMatchmakingCommand, body, async (command) => {
      await this.matchmaking.leave(userIdOf(socket));
      return { clientMsgId: command.clientMsgId, accepted: true };
    });
  }

  @SubscribeMessage('battle:ready')
  ready(socket: Socket, body: unknown): Promise<Ack> {
    return this.withPayload(readyCommand, body, (command) =>
      this.engine.ready(command.battleId, userIdOf(socket), socket.id, command.clientMsgId),
    );
  }

  /** «نكمل» between rounds and segments (WEBSOCKET.md §3, 08 §2.5). */
  @SubscribeMessage('battle:continue')
  continueToNext(socket: Socket, body: unknown): Promise<Ack> {
    return this.withPayload(readyCommand, body, (command) =>
      this.engine.continueToNext(command.battleId, userIdOf(socket), socket.id, command.clientMsgId),
    );
  }

  @SubscribeMessage('battle:rps-pick')
  pickRockPaperScissors(socket: Socket, body: unknown): Promise<Ack> {
    return this.withPayload(rockPaperScissorsPickCommand, body, (command) =>
      this.engine.pickRockPaperScissors(
        command.battleId,
        userIdOf(socket),
        socket.id,
        command.attempt,
        command.choice,
        command.clientMsgId,
      ),
    );
  }

  @SubscribeMessage('round:buzz')
  buzz(socket: Socket, body: unknown): Promise<Ack> {
    return this.withPayload(buzzCommand, body, (command) =>
      this.engine.buzz(command.battleId, userIdOf(socket), socket.id, command.roundNo, command.clientMsgId),
    );
  }

  @SubscribeMessage('round:answer')
  answer(socket: Socket, body: unknown): Promise<Ack> {
    return this.withPayload(answerCommand, body, (command) =>
      this.engine.answer(
        command.battleId,
        userIdOf(socket),
        socket.id,
        command.roundNo,
        command.answer,
        command.clientMsgId,
      ),
    );
  }

  @SubscribeMessage('grid:claim')
  claimGridCell(socket: Socket, body: unknown): Promise<Ack> {
    return this.withPayload(gridClaimCommand, body, (command) =>
      this.engine.claimGridCell(
        command.battleId,
        userIdOf(socket),
        socket.id,
        command.roundNo,
        { cell: command.cell.row * 3 + command.cell.col, text: command.answer.text },
        command.clientMsgId,
      ),
    );
  }

  @SubscribeMessage('grid:skip')
  skipGridTurn(socket: Socket, body: unknown): Promise<Ack> {
    return this.withPayload(gridSkipCommand, body, (command) =>
      this.engine.skipGridTurn(command.battleId, userIdOf(socket), socket.id, command.roundNo, command.clientMsgId),
    );
  }

  @SubscribeMessage('mines:bury')
  buryMine(socket: Socket, body: unknown): Promise<Ack> {
    return this.minesCommand(socket, body, 'MINE_BURY');
  }

  @SubscribeMessage('mines:answer')
  answerMines(socket: Socket, body: unknown): Promise<Ack> {
    return this.minesCommand(socket, body, 'MINE_ANSWER');
  }

  @SubscribeMessage('mines:scan')
  scanForMine(socket: Socket, body: unknown): Promise<Ack> {
    return this.minesCommand(socket, body, 'MINE_SCAN');
  }

  private minesCommand(socket: Socket, body: unknown, type: 'MINE_BURY' | 'MINE_ANSWER' | 'MINE_SCAN'): Promise<Ack> {
    return this.withPayload(minesTextCommand, body, (command) =>
      this.engine.sendMinesCommand(
        command.battleId,
        userIdOf(socket),
        socket.id,
        command.roundNo,
        { type, answer: { text: command.answer.text } },
        command.clientMsgId,
      ),
    );
  }

  @SubscribeMessage('auction:pick')
  pickAuctionList(socket: Socket, body: unknown): Promise<Ack> {
    return this.withPayload(auctionPickCommand, body, (command) =>
      this.sendAuction(socket, command, { type: 'AUCTION_PICK', list: command.list }),
    );
  }

  @SubscribeMessage('auction:bid')
  bidInAuction(socket: Socket, body: unknown): Promise<Ack> {
    return this.withPayload(auctionBidCommand, body, (command) =>
      this.sendAuction(socket, command, { type: 'AUCTION_BID', amount: command.amount }),
    );
  }

  @SubscribeMessage('auction:call')
  callInAuction(socket: Socket, body: unknown): Promise<Ack> {
    return this.withPayload(auctionCallCommand, body, (command) =>
      this.sendAuction(socket, command, { type: 'AUCTION_CALL' }),
    );
  }

  @SubscribeMessage('auction:answer')
  answerInAuction(socket: Socket, body: unknown): Promise<Ack> {
    return this.withPayload(minesTextCommand, body, (command) =>
      this.sendAuction(socket, command, { type: 'AUCTION_ANSWER', answer: { text: command.answer.text } }),
    );
  }

  private sendAuction(
    socket: Socket,
    command: { battleId: string; roundNo: number; clientMsgId: string },
    auctionCommand: Parameters<BattleEngine['sendAuctionCommand']>[4],
  ): Promise<Ack> {
    return this.engine.sendAuctionCommand(
      command.battleId,
      userIdOf(socket),
      socket.id,
      command.roundNo,
      auctionCommand,
      command.clientMsgId,
    );
  }

  @SubscribeMessage('hex:pick')
  pickHexCell(socket: Socket, body: unknown): Promise<Ack> {
    return this.withPayload(hexPickCommand, body, (command) =>
      this.sendHex(socket, command, { type: 'HEX_PICK', cell: command.cell, clear: command.clear ?? false }),
    );
  }

  @SubscribeMessage('hex:answer')
  answerInHex(socket: Socket, body: unknown): Promise<Ack> {
    return this.withPayload(minesTextCommand, body, (command) =>
      this.sendHex(socket, command, { type: 'HEX_ANSWER', answer: { text: command.answer.text } }),
    );
  }

  private sendHex(
    socket: Socket,
    command: { battleId: string; roundNo: number; clientMsgId: string },
    hexCommand: Parameters<BattleEngine['sendHexCommand']>[4],
  ): Promise<Ack> {
    return this.engine.sendHexCommand(
      command.battleId,
      userIdOf(socket),
      socket.id,
      command.roundNo,
      hexCommand,
      command.clientMsgId,
    );
  }

  @SubscribeMessage('lineup:answer')
  answerInLineup(socket: Socket, body: unknown): Promise<Ack> {
    return this.withPayload(minesTextCommand, body, (command) =>
      this.engine.sendLineupAnswer(
        command.battleId,
        userIdOf(socket),
        socket.id,
        command.roundNo,
        command.answer.text,
        command.clientMsgId,
      ),
    );
  }

  @SubscribeMessage('oneTwo:pass')
  passInOneTwo(socket: Socket, body: unknown): Promise<Ack> {
    return this.withPayload(oneTwoPassCommand, body, (command) =>
      this.engine.sendOneTwoCommand(
        command.battleId,
        userIdOf(socket),
        socket.id,
        command.roundNo,
        { type: 'ONE_TWO_PASS', passType: command.passType },
        command.clientMsgId,
      ),
    );
  }

  @SubscribeMessage('oneTwo:answer')
  answerInOneTwo(socket: Socket, body: unknown): Promise<Ack> {
    return this.withPayload(minesTextCommand, body, (command) =>
      this.engine.sendOneTwoCommand(
        command.battleId,
        userIdOf(socket),
        socket.id,
        command.roundNo,
        { type: 'ONE_TWO_ANSWER', answer: { text: command.answer.text } },
        command.clientMsgId,
      ),
    );
  }

  @SubscribeMessage('bridge:pick')
  pickBridgeLine(socket: Socket, body: unknown): Promise<Ack> {
    return this.withPayload(bridgePickCommand, body, (command) =>
      this.engine.sendBridgeCommand(
        command.battleId,
        userIdOf(socket),
        socket.id,
        command.roundNo,
        { type: 'BRIDGE_PICK', line: command.line },
        command.clientMsgId,
      ),
    );
  }

  @SubscribeMessage('bridge:answer')
  answerOnBridge(socket: Socket, body: unknown): Promise<Ack> {
    return this.withPayload(minesTextCommand, body, (command) =>
      this.engine.sendBridgeCommand(
        command.battleId,
        userIdOf(socket),
        socket.id,
        command.roundNo,
        { type: 'BRIDGE_ANSWER', answer: { text: command.answer.text } },
        command.clientMsgId,
      ),
    );
  }

  @SubscribeMessage('press:stack')
  stackPressCard(socket: Socket, body: unknown): Promise<Ack> {
    return this.withPayload(pressStackCommand, body, (command) =>
      this.engine.sendHighPressCommand(
        command.battleId,
        userIdOf(socket),
        socket.id,
        command.roundNo,
        { type: 'PRESS_STACK', cardId: command.cardId },
        command.clientMsgId,
      ),
    );
  }

  @SubscribeMessage('press:challenge')
  challengePressStack(socket: Socket, body: unknown): Promise<Ack> {
    return this.withPayload(pressCallCommand, body, (command) =>
      this.engine.sendHighPressCommand(
        command.battleId,
        userIdOf(socket),
        socket.id,
        command.roundNo,
        { type: 'PRESS_CHALLENGE' },
        command.clientMsgId,
      ),
    );
  }

  @SubscribeMessage('press:claim')
  claimPressStack(socket: Socket, body: unknown): Promise<Ack> {
    return this.withPayload(pressCallCommand, body, (command) =>
      this.engine.sendHighPressCommand(
        command.battleId,
        userIdOf(socket),
        socket.id,
        command.roundNo,
        { type: 'PRESS_CLAIM' },
        command.clientMsgId,
      ),
    );
  }

  @SubscribeMessage('press:prove')
  provePressStack(socket: Socket, body: unknown): Promise<Ack> {
    return this.withPayload(pressProveCommand, body, (command) =>
      this.engine.sendHighPressCommand(
        command.battleId,
        userIdOf(socket),
        socket.id,
        command.roundNo,
        { type: 'PRESS_PROVE', answer: { text: command.answer.text } },
        command.clientMsgId,
      ),
    );
  }

  @SubscribeMessage('radar:hide')
  hideRadarCard(socket: Socket, body: unknown): Promise<Ack> {
    return this.withPayload(radarHideCommand, body, (command) =>
      this.engine.sendRadarCommand(
        command.battleId,
        userIdOf(socket),
        socket.id,
        command.roundNo,
        { type: 'RADAR_HIDE', card: command.card },
        command.clientMsgId,
      ),
    );
  }

  @SubscribeMessage('radar:guess')
  guessRadarPlayer(socket: Socket, body: unknown): Promise<Ack> {
    return this.withPayload(radarGuessCommand, body, (command) =>
      this.engine.sendRadarCommand(
        command.battleId,
        userIdOf(socket),
        socket.id,
        command.roundNo,
        { type: 'RADAR_GUESS', answer: { text: command.answer.text } },
        command.clientMsgId,
      ),
    );
  }

  @SubscribeMessage('radar:scout')
  scoutRadarPlayer(socket: Socket, body: unknown): Promise<Ack> {
    return this.withPayload(radarScoutCommand, body, (command) =>
      this.engine.sendRadarCommand(
        command.battleId,
        userIdOf(socket),
        socket.id,
        command.roundNo,
        { type: 'RADAR_SCOUT' },
        command.clientMsgId,
      ),
    );
  }

  @SubscribeMessage('forged:forge')
  forgeForgedName(socket: Socket, body: unknown): Promise<Ack> {
    return this.withPayload(forgedForgeCommand, body, (command) =>
      this.engine.sendForgedCommand(
        command.battleId,
        userIdOf(socket),
        socket.id,
        command.roundNo,
        'clean' in command
          ? { type: 'FORGED_FORGE', slotId: '', clean: true, lie: { text: '' } }
          : {
              type: 'FORGED_FORGE',
              slotId: command.slotId,
              clean: false,
              lie:
                'score' in command.lie
                  ? { score: command.lie.score }
                  : 'entityId' in command.lie
                    ? { entityId: command.lie.entityId }
                    : { text: command.lie.text },
            },
        command.clientMsgId,
      ),
    );
  }

  @SubscribeMessage('forged:lens')
  useForgedLens(socket: Socket, body: unknown): Promise<Ack> {
    return this.withPayload(forgedLensCommand, body, (command) =>
      this.engine.sendForgedCommand(
        command.battleId,
        userIdOf(socket),
        socket.id,
        command.roundNo,
        { type: 'FORGED_LENS' },
        command.clientMsgId,
      ),
    );
  }

  @SubscribeMessage('forged:accuse')
  accuseForgedName(socket: Socket, body: unknown): Promise<Ack> {
    return this.withPayload(forgedAccuseCommand, body, (command) =>
      this.engine.sendForgedCommand(
        command.battleId,
        userIdOf(socket),
        socket.id,
        command.roundNo,
        {
          type: 'FORGED_ACCUSE',
          slotId: command.slotId,
          truth: 'score' in command.truth ? { score: command.truth.score } : { text: command.truth.text },
        },
        command.clientMsgId,
      ),
    );
  }

  @SubscribeMessage('forged:clean')
  callForgedCardClean(socket: Socket, body: unknown): Promise<Ack> {
    return this.withPayload(forgedCleanCommand, body, (command) =>
      this.engine.sendForgedCommand(
        command.battleId,
        userIdOf(socket),
        socket.id,
        command.roundNo,
        { type: 'FORGED_CLEAN' },
        command.clientMsgId,
      ),
    );
  }

  @SubscribeMessage('exclusive:pick')
  pickExclusiveList(socket: Socket, body: unknown): Promise<Ack> {
    return this.withPayload(exclusivePickCommand, body, (command) =>
      this.engine.sendExclusiveCommand(
        command.battleId,
        userIdOf(socket),
        socket.id,
        command.roundNo,
        { type: 'EXCLUSIVE_PICK', list: command.list },
        command.clientMsgId,
      ),
    );
  }

  @SubscribeMessage('exclusive:write')
  writeExclusiveName(socket: Socket, body: unknown): Promise<Ack> {
    return this.withPayload(exclusiveWriteCommand, body, (command) =>
      this.engine.sendExclusiveCommand(
        command.battleId,
        userIdOf(socket),
        socket.id,
        command.roundNo,
        { type: 'EXCLUSIVE_WRITE', slot: command.slot, text: command.answer.text },
        command.clientMsgId,
      ),
    );
  }

  @SubscribeMessage('exclusive:clear')
  clearExclusiveSlot(socket: Socket, body: unknown): Promise<Ack> {
    return this.withPayload(exclusiveClearCommand, body, (command) =>
      this.engine.sendExclusiveCommand(
        command.battleId,
        userIdOf(socket),
        socket.id,
        command.roundNo,
        { type: 'EXCLUSIVE_CLEAR', slot: command.slot },
        command.clientMsgId,
      ),
    );
  }

  @SubscribeMessage('exclusive:read')
  readExclusiveFriend(socket: Socket, body: unknown): Promise<Ack> {
    return this.withPayload(exclusiveReadCommand, body, (command) =>
      this.engine.sendExclusiveCommand(
        command.battleId,
        userIdOf(socket),
        socket.id,
        command.roundNo,
        { type: 'EXCLUSIVE_READ', targetId: command.targetId, text: command.answer.text },
        command.clientMsgId,
      ),
    );
  }

  @SubscribeMessage('exclusive:lock')
  lockExclusiveEntries(socket: Socket, body: unknown): Promise<Ack> {
    return this.withPayload(exclusiveLockCommand, body, (command) =>
      this.engine.sendExclusiveCommand(
        command.battleId,
        userIdOf(socket),
        socket.id,
        command.roundNo,
        { type: 'EXCLUSIVE_LOCK' },
        command.clientMsgId,
      ),
    );
  }

  @SubscribeMessage('whoHolds:pick')
  pickWhoHoldsCard(socket: Socket, body: unknown): Promise<Ack> {
    return this.withPayload(whoHoldsPickCommand, body, (command) =>
      this.engine.sendWhoHoldsCommand(
        command.battleId,
        userIdOf(socket),
        socket.id,
        command.roundNo,
        { type: 'WHO_HOLDS_PICK', text: command.answer.text },
        command.clientMsgId,
      ),
    );
  }

  @SubscribeMessage('whoHolds:show')
  showWhoHoldsCondition(socket: Socket, body: unknown): Promise<Ack> {
    return this.withPayload(whoHoldsShowCommand, body, (command) =>
      this.engine.sendWhoHoldsCommand(
        command.battleId,
        userIdOf(socket),
        socket.id,
        command.roundNo,
        { type: 'WHO_HOLDS_SHOW', condition: command.condition },
        command.clientMsgId,
      ),
    );
  }

  @SubscribeMessage('whoHolds:guess')
  guessWhoHoldsCard(socket: Socket, body: unknown): Promise<Ack> {
    return this.withPayload(whoHoldsGuessCommand, body, (command) =>
      this.engine.sendWhoHoldsCommand(
        command.battleId,
        userIdOf(socket),
        socket.id,
        command.roundNo,
        { type: 'WHO_HOLDS_GUESS', targetId: command.targetId, cardNo: command.cardNo, text: command.answer.text },
        command.clientMsgId,
      ),
    );
  }

  @SubscribeMessage('whoHolds:end')
  endWhoHoldsMatch(socket: Socket, body: unknown): Promise<Ack> {
    return this.withPayload(whoHoldsEndCommand, body, (command) =>
      this.engine.sendWhoHoldsCommand(
        command.battleId,
        userIdOf(socket),
        socket.id,
        command.roundNo,
        { type: 'WHO_HOLDS_END' },
        command.clientMsgId,
      ),
    );
  }

  @SubscribeMessage('siege:move')
  moveInSiege(socket: Socket, body: unknown): Promise<Ack> {
    return this.withPayload(siegeMoveCommand, body, (command) =>
      this.engine.sendSiegeMove(
        command.battleId,
        userIdOf(socket),
        socket.id,
        command.roundNo,
        command.cell,
        command.answer.text,
        command.clientMsgId,
      ),
    );
  }

  @SubscribeMessage('thread:answer')
  answerInThread(socket: Socket, body: unknown): Promise<Ack> {
    return this.withPayload(threadAnswerCommand, body, (command) =>
      this.engine.sendThreadCommand(
        command.battleId,
        userIdOf(socket),
        socket.id,
        command.roundNo,
        { type: 'THREAD_ANSWER', room: command.room, answer: { text: command.answer.text } },
        command.clientMsgId,
      ),
    );
  }

  @SubscribeMessage('thread:jump')
  jumpInThread(socket: Socket, body: unknown): Promise<Ack> {
    return this.withPayload(threadJumpCommand, body, (command) =>
      this.engine.sendThreadCommand(
        command.battleId,
        userIdOf(socket),
        socket.id,
        command.roundNo,
        { type: 'THREAD_JUMP', room: command.room },
        command.clientMsgId,
      ),
    );
  }

  @SubscribeMessage('imposter:clue')
  giveImposterClue(socket: Socket, body: unknown): Promise<Ack> {
    return this.withPayload(imposterClueCommand, body, (command) =>
      this.engine.sendImposterCommand(
        command.battleId,
        userIdOf(socket),
        socket.id,
        command.roundNo,
        { type: 'IMPOSTER_CLUE', text: command.text },
        command.clientMsgId,
      ),
    );
  }

  @SubscribeMessage('imposter:vote')
  voteForImposter(socket: Socket, body: unknown): Promise<Ack> {
    return this.withPayload(imposterVoteCommand, body, (command) =>
      this.engine.sendImposterCommand(
        command.battleId,
        userIdOf(socket),
        socket.id,
        command.roundNo,
        { type: 'IMPOSTER_VOTE', participantId: command.participantId },
        command.clientMsgId,
      ),
    );
  }

  @SubscribeMessage('imposter:guess')
  guessImposterSecret(socket: Socket, body: unknown): Promise<Ack> {
    return this.withPayload(imposterGuessCommand, body, (command) =>
      this.engine.sendImposterCommand(
        command.battleId,
        userIdOf(socket),
        socket.id,
        command.roundNo,
        { type: 'IMPOSTER_GUESS', answer: { text: command.answer.text } },
        command.clientMsgId,
      ),
    );
  }

  @SubscribeMessage('vault:try')
  tryVaultAnswers(socket: Socket, body: unknown): Promise<Ack> {
    return this.withPayload(vaultTryCommand, body, (command) =>
      this.engine.sendVaultTry(
        command.battleId,
        userIdOf(socket),
        socket.id,
        command.roundNo,
        command.answers,
        command.clientMsgId,
      ),
    );
  }

  @SubscribeMessage('battle:resync')
  resync(socket: Socket, body: unknown): Promise<Ack> {
    return this.withPayload(resyncCommand, body, (command) =>
      this.engine.resync(command.battleId, userIdOf(socket), socket.id, command.clientMsgId),
    );
  }

  /** The room as it is now (WEBSOCKET.md §3), for a lobby screen after a reconnect. */
  @SubscribeMessage('room:resync')
  resyncRoom(socket: Socket, body: unknown): Promise<Ack> {
    return this.withPayload(roomResyncCommand, body, async (command) => {
      try {
        const room = await this.rooms.getRoom(userIdOf(socket), command.roomId);
        return { clientMsgId: command.clientMsgId, accepted: true, data: { room } };
      } catch (error) {
        if (error instanceof RoomActionRefusedError) {
          return { clientMsgId: command.clientMsgId, accepted: false, code: error.code };
        }
        throw error;
      }
    });
  }

  @SubscribeMessage('battle:forfeit')
  forfeit(socket: Socket, body: unknown): Promise<Ack> {
    return this.withPayload(forfeitCommand, body, (command) =>
      this.engine.forfeit(command.battleId, userIdOf(socket), command.clientMsgId),
    );
  }

  private async withPayload<Schema extends z.ZodType>(
    schema: Schema,
    body: unknown,
    handle: (command: z.infer<Schema>) => Promise<Ack>,
  ): Promise<Ack> {
    const parsed = schema.safeParse(body);
    if (!parsed.success) return { clientMsgId: clientMsgIdOf(body), accepted: false, code: 'INVALID_PAYLOAD' };
    return handle(parsed.data);
  }
}
