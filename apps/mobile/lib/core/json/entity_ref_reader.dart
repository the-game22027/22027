import 'package:the_game/core/json/json_object_reader.dart';
import 'package:the_game/core/models/entity_ref.dart';

/// `{ entityId, name }` as the server sends a player, club or country.
EntityRef readEntityRef(JsonObjectReader entity) => EntityRef(
  entityId: entity.readString('entityId'),
  name: entity.readString('name'),
  logoUrl: _readHttpsUrl(entity.readOptionalString('logoUrl')),
);

/// Only an https URL is kept: anything else never reaches an image loader.
String? _readHttpsUrl(String? text) {
  final uri = text == null ? null : Uri.tryParse(text);
  return uri != null && uri.scheme == 'https' && uri.host.isNotEmpty
      ? text
      : null;
}
