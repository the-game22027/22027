/// An entity named in the viewer's language, for example a wrong answer or a claimed player.
class EntityRef {
  const EntityRef({required this.entityId, required this.name});

  final String entityId;
  final String name;
}
