/// An entity named in the viewer's language, for example a wrong answer or a claimed player.
class EntityRef {
  const EntityRef({required this.entityId, required this.name, this.logoUrl});

  final String entityId;
  final String name;

  /// A club's crest, or a national team's or country's flag (`EntityRef.logoUrl`, 07 §5.11):
  /// an https URL, only when the server has one.
  final String? logoUrl;
}
