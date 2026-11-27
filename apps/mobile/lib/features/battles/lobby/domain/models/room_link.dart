/// Room links `https://<links host>/r/<code>` (`03` §3.6): the link holds only the room code.
library;

/// The server's code alphabet (6 symbols, no look-alikes); any case is accepted.
final _roomLinkPath = RegExp(
  r'^/r/([23456789ABCDEFGHJKMNPQRSTUVWXYZ]{6})/?$',
  caseSensitive: false,
);

/// The room code in [link], upper case, or null when [link] is not a room link.
String? findRoomCodeInLink(Uri link) =>
    _roomLinkPath.firstMatch(link.path)?.group(1)?.toUpperCase();

const roomCodeLength = 6;

/// One character a room code may hold: the server's alphabet, any case.
final roomCodeCharacter = RegExp('[23456789A-HJKMNP-Za-hjkmnp-z]');
