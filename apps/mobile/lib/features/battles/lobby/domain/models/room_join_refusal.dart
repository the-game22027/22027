/// Why a room could not be joined (`ROOM_FULL`, `ROOM_NOT_FOUND`, `ROOM_NOT_IN_LOBBY`,
/// `PLAYER_BUSY`), one screen each (artboard `RoomLinkFailed`).
enum RoomJoinRefusal { full, notFound, started, busy }

/// The refusal behind a server error [code]; null for anything else (a network failure).
RoomJoinRefusal? findRoomJoinRefusalByCode(String? code) => switch (code) {
  'ROOM_FULL' => RoomJoinRefusal.full,
  'ROOM_NOT_FOUND' => RoomJoinRefusal.notFound,
  'ROOM_NOT_IN_LOBBY' => RoomJoinRefusal.started,
  'PLAYER_BUSY' => RoomJoinRefusal.busy,
  _ => null,
};
