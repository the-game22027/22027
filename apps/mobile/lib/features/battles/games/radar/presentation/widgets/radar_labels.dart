import 'package:the_game/features/battles/games/radar/domain/models/radar_axis.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The short name of an axis for a column head and the scout chip.
String describeRadarAxis(RadarAxis axis, AppLocalizations l10n) =>
    switch (axis) {
      RadarAxis.nation => l10n.radarAxisNation,
      RadarAxis.position => l10n.radarAxisPosition,
      RadarAxis.born => l10n.radarAxisBorn,
      RadarAxis.ucl => l10n.radarAxisUcl,
      RadarAxis.worldCup => l10n.radarAxisWorldCup,
      RadarAxis.ballonDor => l10n.radarAxisBallonDor,
      RadarAxis.unknown => '',
    };
