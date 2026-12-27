/// Mimo — Kullanıcı profili modeli.
import 'package:json_annotation/json_annotation.dart';

part 'profile.g.dart';

@JsonSerializable()
class Profile {
  final String id;
  final String nickname;
  @JsonKey(name: 'avatar_url')
  final String? avatarUrl;
  @JsonKey(name: 'avatar_emoji')
  final String? avatarEmoji;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  @JsonKey(name: 'updated_at')
  final DateTime updatedAt;
  @JsonKey(name: 'onboarding_completed')
  final bool onboardingCompleted;

  Profile({
    required this.id,
    required this.nickname,
    this.avatarUrl,
    this.avatarEmoji,
    required this.createdAt,
    required this.updatedAt,
    this.onboardingCompleted = false,
  });

  factory Profile.fromJson(Map<String, dynamic> json) =>
      _$ProfileFromJson(json);
  Map<String, dynamic> toJson() => _$ProfileToJson(this);

  Profile copyWith({
    String? id,
    String? nickname,
    String? avatarUrl,
    String? avatarEmoji,
    bool clearAvatarEmoji = false,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? onboardingCompleted,
  }) {
    return Profile(
      id: id ?? this.id,
      nickname: nickname ?? this.nickname,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      avatarEmoji: clearAvatarEmoji ? null : avatarEmoji ?? this.avatarEmoji,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
    );
  }
}
