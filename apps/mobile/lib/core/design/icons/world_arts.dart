import 'package:flutter/painting.dart';

/// Every world: one SVG each in `assets/worlds/`. The game worlds are scenery drawn from their
/// artboards by `tool/svg/build_world_art.py`; the six tab worlds (`dugout`, `locker`, `stadium`,
/// `stands`, `trophyRoom`, `tunnel`) are the canvas drawings converted by `build_tab_world_art.py`
/// and are complete, with their own sky and glows. The file is only what is always there (pitch lines, rings, doors);
/// what changes with the game state (glows, tint, lamps, players, per-mode colours) is the world
/// engine's, and `tool/svg/worlds.md` lists it per world.
enum WorldArts {
  auctionHall('auction-hall', Color(0xFF07110C)),
  dressingRoom('dressing-room', Color(0xFF07110C)),
  dugout('dugout', Color(0xFF060E0A)),
  forgedDesk('forged-desk', Color(0xFF07110C)),
  hexField('hex-field', Color(0xFF07110C)),
  highPress('high-press', Color(0xFF07110C)),
  locker('locker', Color(0xFF070E0B)),
  minefield('minefield', Color(0xFF07110C)),
  pitch('pitch', Color(0xFF07110C)),
  rallyPitch('rally-pitch', Color(0xFF07110C)),
  spotlight('spotlight', Color(0xFF07110C)),
  stadium('stadium', Color(0xFF050D09)),
  stands('stands', Color(0xFF060E0A)),
  studio('studio', Color(0xFF060F0B)),
  syncRadar('sync-radar', Color(0xFF07110C)),
  tacticsBoard('tactics-board', Color(0xFF0A1712)),
  threadLine('thread-line', Color(0xFF07110C)),
  trophyRoom('trophy-room', Color(0xFF070C0A)),
  tunnel('tunnel', Color(0xFF060B09)),
  vault('vault', Color(0xFF0A120F));

  const WorldArts(this.fileName, this.baseColor);

  /// The file under `assets/worlds/`, without `.svg`.
  final String fileName;

  /// The colour behind the scenery, as the artboard's background.
  final Color baseColor;

  String get assetPath => 'assets/worlds/$fileName.svg';
}
