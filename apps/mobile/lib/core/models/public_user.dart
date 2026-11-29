/// Another player as everyone may see them: no email, no private fields (API §5).
class PublicUser {
  const PublicUser({
    required this.id,
    required this.displayName,
    this.username,
    this.avatarUrl,
  });

  final String id;
  final String displayName;
  final String? username;
  final String? avatarUrl;
}
