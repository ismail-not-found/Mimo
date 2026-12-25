/// Mimo — Davet modeli.
import 'package:json_annotation/json_annotation.dart';

part 'invitation.g.dart';

enum InvitationStatus { pending, accepted, rejected, expired }

@JsonSerializable()
class Invitation {
  final String id;
  final String code;
  final String inviterId;
  final String? inviteeId;
  final InvitationStatus status;
  final DateTime expiresAt;
  final DateTime createdAt;
  final DateTime? acceptedAt;
  final String? relationshipId;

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
  });

  factory Invitation.fromJson(Map<String, dynamic> json) => _$InvitationFromJson(json);
  Map<String, dynamic> toJson() => _$InvitationToJson(this);

  bool get isPending => status == InvitationStatus.pending;
  bool get isExpired => status == InvitationStatus.expired || DateTime.now().isAfter(expiresAt);
}
