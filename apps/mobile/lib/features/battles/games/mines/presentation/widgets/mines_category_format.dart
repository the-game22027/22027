import 'package:the_game/features/battles/games/mines/domain/models/mines_round.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Joins a `MINES` round's criteria into the display title (e.g. "ريال مدريد × فرنسا").
String formatMinesCategory(
  List<MinesCriterion> criteria,
  AppLocalizations l10n,
) {
  final parts = <String>[];
  for (final criterion in criteria) {
    final label = switch (criterion.kind) {
      MinesCriterionKind.club ||
      MinesCriterionKind.nationality => criterion.entity?.name ?? '',
      MinesCriterionKind.decade =>
        criterion.fromYear == null ? '' : l10n.minesDecade(criterion.fromYear!),
      MinesCriterionKind.unknown => criterion.entity?.name ?? '',
    };
    if (label.isNotEmpty) parts.add(label);
  }
  return parts.join(' × ');
}

/// Reads optional `MINES` config fields from `battle.config` without inventing
/// missing gameplay results.
class MinesDisplayConfig {
  const MinesDisplayConfig({
    required this.minesPerPlayer,
    required this.maxHearts,
    required this.buryDuration,
    required this.turnDuration,
    required this.detectorUsesPerBattle,
    required this.detectorCostSeconds,
  });

  final int minesPerPlayer;
  final int maxHearts;
  final Duration buryDuration;
  final Duration turnDuration;
  final int detectorUsesPerBattle;
  final int detectorCostSeconds;

  factory MinesDisplayConfig.fromBattleConfig(Map<String, Object?> config) {
    final mines = config['MINES'] is Map
        ? (config['MINES']! as Map).cast<String, Object?>()
        : config;
    final burying = mines['burying'] is Map
        ? (mines['burying']! as Map).cast<String, Object?>()
        : const <String, Object?>{};
    final detector = mines['detector'] is Map
        ? (mines['detector']! as Map).cast<String, Object?>()
        : const <String, Object?>{};
    return MinesDisplayConfig(
      minesPerPlayer: _int(burying['minesPerPlayer'], 3),
      maxHearts: _int(mines['hearts'], 3),
      buryDuration: Duration(milliseconds: _int(burying['ms'], 20000)),
      turnDuration: Duration(milliseconds: _int(mines['turnMs'], 10000)),
      detectorUsesPerBattle: _int(detector['usesPerBattle'], 1),
      detectorCostSeconds: (_int(detector['costMs'], 3000) / 1000).round(),
    );
  }

  static int _int(Object? value, int fallback) =>
      value is num ? value.toInt() : fallback;
}
