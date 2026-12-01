import 'package:the_game/core/models/entity_ref.dart';
import 'package:the_game/features/battles/games/radar/domain/models/radar_axis.dart';

/// One fact value as the server writes it in the viewer's language: a [label] (a nation, a line,
/// a World Cup status) or a [number] (a year or a count). The app never turns one into the other.
class RadarValue {
  const RadarValue.label(String this.label) : number = null;
  const RadarValue.number(int this.number) : label = null;

  final String? label;
  final int? number;

  /// What a tile or a card prints.
  String get text => label ?? '${number ?? ''}';
}

class RadarFact {
  const RadarFact({required this.axis, required this.value});

  final RadarAxis axis;
  final RadarValue value;
}

/// A dealt or a hidden player with the six facts the server shows (`WEBSOCKET.md` §8d).
class RadarCard {
  const RadarCard({required this.entity, required this.facts});

  final EntityRef entity;
  final List<RadarFact> facts;

  RadarValue? valueOf(RadarAxis axis) =>
      facts.where((fact) => fact.axis == axis).firstOrNull?.value;
}
