import 'package:the_game/core/json/json_object_reader.dart';
import 'package:the_game/core/models/entity_ref.dart';

/// `{ entityId, name }` as the server sends a player, club or country.
EntityRef readEntityRef(JsonObjectReader entity) => EntityRef(
  entityId: entity.readString('entityId'),
  name: entity.readString('name'),
);
