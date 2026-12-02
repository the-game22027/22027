import 'package:flutter/painting.dart';

/// Every world: one SVG each in `assets/worlds/`. The game worlds are scenery drawn from their
/// artboards by `tool/svg/build_world_art.py`; the six tab worlds (`dugout`, `locker`, `stadium`,
/// `stands`, `trophyRoom`, `tunnel`) are the canvas drawings converted by `build_tab_world_art.py`
/// and are complete, with their own sky and glows. The file is only what is always there (pitch lines, rings, doors);
/// what changes with the game state (glows, tint, lamps, players, per-mode colours) is the world
/// engine's, and `tool/svg/worlds.md` lists it per world.
enum WorldArts {
  auctionHall('auction-hall', Color(0xFF080D1C)),
  dressingRoom('dressing-room', Color(0xFF080D1C)),
  dugout('dugout', Color(0xFF070A15)),
  forgedDesk('forged-desk', Color(0xFF080D1C)),
  hexField('hex-field', Color(0xFF080D1C)),
  highPress('high-press', Color(0xFF080D1C)),
  locker('locker', Color(0xFF070B16)),
  minefield('minefield', Color(0xFF080D1C)),
  pitch('pitch', Color(0xFF080D1C)),
  rallyPitch('rally-pitch', Color(0xFF080D1C)),
  spotlight('spotlight', Color(0xFF080D1C)),
  stadium('stadium', Color(0xFF060A17)),
  stands('stands', Color(0xFF070A15)),
  studio('studio', Color(0xFF070C1A)),
  syncRadar('sync-radar', Color(0xFF080D1C)),
  tacticsBoard('tactics-board', Color(0xFF0B1022)),
  threadLine('thread-line', Color(0xFF080D1C)),
  trophyRoom('trophy-room', Color(0xFF070A14)),
  tunnel('tunnel', Color(0xFF060912)),
  vault('vault', Color(0xFF0A0E1D));

  const WorldArts(this.fileName, this.baseColor);

  /// The file under `assets/worlds/`, without `.svg`.
  final String fileName;

  /// The colour behind the scenery, as the artboard's background.
  final Color baseColor;

  String get assetPath => 'assets/worlds/$fileName.svg';
}
