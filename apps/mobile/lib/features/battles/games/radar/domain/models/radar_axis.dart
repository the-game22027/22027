/// The six things a reading compares (`08` §22.2), in the order the server sends them.
enum RadarAxis { nation, position, born, ucl, worldCup, ballonDor, unknown }

/// The axes of `RADAR` as the server's config lists them (`axes`), used while a payload does not
/// repeat them: a rival's tile may come without its axis, then its place in the row says which.
const defaultRadarAxes = <RadarAxis>[
  RadarAxis.nation,
  RadarAxis.position,
  RadarAxis.born,
  RadarAxis.ucl,
  RadarAxis.worldCup,
  RadarAxis.ballonDor,
];

RadarAxis findRadarAxisByCode(String code) => switch (code) {
  'NATION' => RadarAxis.nation,
  'POSITION' => RadarAxis.position,
  'BORN' => RadarAxis.born,
  'UCL' => RadarAxis.ucl,
  'WORLD_CUP' => RadarAxis.worldCup,
  'BALLON_DOR' => RadarAxis.ballonDor,
  _ => RadarAxis.unknown,
};
