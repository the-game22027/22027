/// Every icon of the app: one SVG each in `assets/icons/` (tool/svg/README.md).
///
/// Canvas icons are extracted by `tool/svg/extract_canvas_icons.py`, the rest come from Lucide
/// (`assets/LICENSES.md`). `test/core/design/icons/app_icons_test.dart` keeps this list and the
/// folder in step.
enum AppIcons {
  arcArrow('arc-arrow'),
  arrowEnd('arrow-end', isDirectional: true),
  arrowEndSmall('arrow-end-small', isDirectional: true),
  ball('ball'),
  ballHeavy('ball-heavy'),
  ballThin('ball-thin'),
  bell('bell'),
  calendar('calendar'),
  check('check'),
  checkHeavy('check-heavy'),
  chevronDown('chevron-down'),
  chevronDownHeavy('chevron-down-heavy'),
  chevronStart('chevron-start', isDirectional: true),
  chevronStartHeavy('chevron-start-heavy', isDirectional: true),
  circleAlert('circle-alert'),
  circleCheck('circle-check'),
  close('close'),
  closeThin('close-thin'),
  codeEntry('code-entry'),
  crossSmall('cross-small'),
  eye('eye'),
  filter('filter'),
  flag('flag'),
  gameAuction('game-auction'),
  gameBridge('game-bridge'),
  gameBuzzer('game-buzzer'),
  gameGrid('game-grid'),
  gameHex('game-hex'),
  gameHighPress('game-high-press'),
  gameImposter('game-imposter'),
  gameMines('game-mines'),
  gameOneTwo('game-one-two'),
  gameThread('game-thread'),
  gameVault('game-vault'),
  gameWhoHolds('game-who-holds'),
  gameWhoIsPlayer('game-who-is-player'),
  heart('heart'),
  heartFilled('heart-filled'),
  hexBlocked('hex-blocked'),
  info('info'),
  infoCircle('info-circle'),
  infoMark('info-mark'),
  lock('lock'),
  lockMini('lock-mini'),
  lockShort('lock-short'),
  logOut('log-out'),
  menuAccount('menu-account'),
  menuDevices('menu-devices'),
  menuLanguage('menu-language'),
  menuLeagues('menu-leagues'),
  menuSettings('menu-settings'),
  menuSignOut('menu-sign-out'),
  mine('mine'),
  minus('minus'),
  navMatches('nav-matches'),
  navNetwork('nav-network'),
  navRanking('nav-ranking'),
  navSquad('nav-squad'),
  pause('pause'),
  people('people'),
  plus('plus'),
  radar('radar'),
  rpsPaper('rps-paper'),
  rpsRock('rps-rock'),
  rpsScissors('rps-scissors'),
  search('search'),
  server('server'),
  settingsGear('settings-gear'),
  share('share'),
  shirt('shirt'),
  shirtSolid('shirt-solid'),
  smartphone('smartphone'),
  stadium('stadium'),
  tick('tick'),
  tickHeavy('tick-heavy'),
  trophy('trophy'),
  user('user'),
  userPlus('user-plus'),
  warning('warning'),
  wifiOff('wifi-off');

  const AppIcons(this.fileName, {this.isDirectional = false});

  /// The file under `assets/icons/`, without `.svg`.
  final String fileName;

  /// True for an icon that points along the reading direction (a back chevron, a send arrow).
  /// The canvas draws it for right-to-left; [AppIcon] mirrors it in left-to-right.
  final bool isDirectional;

  String get assetPath => 'assets/icons/$fileName.svg';
}
