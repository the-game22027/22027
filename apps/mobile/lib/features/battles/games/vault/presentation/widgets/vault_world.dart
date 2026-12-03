import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/game_world.dart';
import 'package:the_game/core/design/worlds/world_look.dart';
import 'package:the_game/features/battles/games/vault/presentation/widgets/vault_painter.dart';

/// What the vault door behind الخزنة is reacting to (`Vault.dc.html`).
enum VaultMode { play, locked, open }

/// The steel vault door world (`design/preview/project/Vault.dc.html`).
class VaultWorld extends StatelessWidget {
  const VaultWorld({
    super.key,
    this.mode = VaultMode.play,
    this.presence = WorldPresence.full,
    this.child,
  });

  final VaultMode mode;
  final WorldPresence presence;
  final Widget? child;

  @override
  Widget build(BuildContext context) => GameWorld<VaultLook>(
    look: VaultLook.forMode(mode),
    baseColor: NightMatchColors.pitchNight,
    paintLook: VaultPainter.new,
    presence: presence,
    child: child,
  );
}

@immutable
class VaultLook implements WorldLook<VaultLook> {
  const VaultLook({
    required this.steel,
    required this.tick,
    required this.glow,
    required this.haze,
    required this.tint,
  });

  factory VaultLook.forMode(VaultMode mode) => switch (mode) {
    VaultMode.play => VaultLook(
      steel: NightMatchColors.chalk.withValues(alpha: 0.14),
      tick: NightMatchColors.chalk.withValues(alpha: 0.12),
      glow: NightMatchColors.chalk.withValues(alpha: 0.05),
      haze: NightMatchColors.accent.withValues(alpha: 0),
      tint: NightMatchColors.wrong.withValues(alpha: 0),
    ),
    VaultMode.locked => VaultLook(
      steel: NightMatchColors.wrong.withValues(alpha: 0.40),
      tick: NightMatchColors.wrong.withValues(alpha: 0.22),
      glow: NightMatchColors.wrong.withValues(alpha: 0.10),
      haze: NightMatchColors.accent.withValues(alpha: 0),
      tint: NightMatchColors.wrong.withValues(alpha: 0.05),
    ),
    VaultMode.open => VaultLook(
      steel: NightMatchColors.accent.withValues(alpha: 0.55),
      tick: NightMatchColors.accent.withValues(alpha: 0.30),
      glow: NightMatchColors.accent.withValues(alpha: 0.22),
      haze: NightMatchColors.floodlight.withValues(alpha: 0.10),
      tint: NightMatchColors.wrong.withValues(alpha: 0),
    ),
  };

  final Color steel;
  final Color tick;
  final Color glow;
  final Color haze;
  final Color tint;

  @override
  VaultLook blendTowards(VaultLook target, double progress) => VaultLook(
    steel: blendColor(steel, target.steel, progress),
    tick: blendColor(tick, target.tick, progress),
    glow: blendColor(glow, target.glow, progress),
    haze: blendColor(haze, target.haze, progress),
    tint: blendColor(tint, target.tint, progress),
  );

  @override
  bool operator ==(Object other) =>
      other is VaultLook &&
      other.steel == steel &&
      other.tick == tick &&
      other.glow == glow &&
      other.haze == haze &&
      other.tint == tint;

  @override
  int get hashCode => Object.hash(steel, tick, glow, haze, tint);
}
