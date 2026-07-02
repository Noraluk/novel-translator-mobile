import 'package:novel_translator_mobile/features/profile/domain/entities/profile_user.dart';

class ProfileUserModel {
  const ProfileUserModel({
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

  factory ProfileUserModel.fromJson(Map<String, dynamic> json) {
    return ProfileUserModel(
      userId: json['user_id'] as String? ?? '',
      email: json['email'] as String? ?? '',
      displayName: json['display_name'] as String? ?? '',
      username: json['username'] as String? ?? '',
      avatarInitial: json['avatar_initial'] as String? ?? '',
      photoUrl: json['photo_url'] as String? ?? '',
      provider: json['provider'] as String? ?? '',
      memberSince: DateTime.tryParse(json['member_since'] as String? ?? ''),
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? ''),
    );
  }

  ProfileUser toEntity() => ProfileUser(
    userId: userId,
    email: email,
    displayName: displayName,
    username: username,
    avatarInitial: avatarInitial,
    photoUrl: photoUrl,
    provider: provider,
    memberSince: memberSince,
    createdAt: createdAt,
  );
}
