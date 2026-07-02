class ProfileUser {
  const ProfileUser({
    required this.userId,
    required this.email,
    required this.displayName,
    required this.username,
    required this.avatarInitial,
    required this.photoUrl,
    required this.provider,
    this.memberSince,
    this.createdAt,
  });

  final String userId;
  final String email;
  final String displayName;
  final String username;
  final String avatarInitial;
  final String photoUrl;
  final String provider;
  final DateTime? memberSince;
  final DateTime? createdAt;

  String get bestDisplayName {
    final name = displayName.trim();
    if (name.isNotEmpty) return name;
    final handle = username.trim();
    if (handle.isNotEmpty) return handle;
    return email.trim().isNotEmpty ? email.split('@').first : 'Reader';
  }

  String get handle {
    final value = username.trim();
    return value.isEmpty ? '@reader' : '@$value';
  }

  String get initial {
    final value = avatarInitial.trim();
    if (value.isNotEmpty) return value.substring(0, 1).toUpperCase();
    final name = bestDisplayName.trim();
    return name.isEmpty ? 'R' : name.substring(0, 1).toUpperCase();
  }
}
