/// Mimo — Davet modeli.
import 'package:json_annotation/json_annotation.dart';

part 'invitation.g.dart';

enum InvitationStatus { pending, accepted, rejected, expired }

@JsonSerializable()
class Invitation {
  final String id;
  final String code;
  @JsonKey(name: 'inviter_id')
  final String inviterId;
  @JsonKey(name: 'invitee_id')
  final String? inviteeId;
  final InvitationStatus status;
  @JsonKey(name: 'expires_at')
  final DateTime expiresAt;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  @JsonKey(name: 'accepted_at')
  final DateTime? acceptedAt;
  @JsonKey(name: 'relationship_id')
  final String? relationshipId;
  @JsonKey(name: 'inviter_nickname')
  final String? inviterNickname;

  Invitation({
    required this.id,
    required this.code,
    required this.inviterId,
    this.inviteeId,
    required this.status,
    required this.expiresAt,
    required this.createdAt,
    this.acceptedAt,
    this.relationshipId,
    this.inviterNickname,
  });

  factory Invitation.fromJson(Map<String, dynamic> json) =>
      _$InvitationFromJson(json);
  Map<String, dynamic> toJson() => _$InvitationToJson(this);

  bool get isPending => status == InvitationStatus.pending;
  bool get isExpired =>
      status == InvitationStatus.expired || DateTime.now().isAfter(expiresAt);
}
