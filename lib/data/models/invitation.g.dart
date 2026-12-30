// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'invitation.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Invitation _$InvitationFromJson(Map<String, dynamic> json) => Invitation(
      id: json['id'] as String,
      code: json['code'] as String,
      inviterId: json['inviter_id'] as String,
      inviteeId: json['invitee_id'] as String?,
      status: $enumDecode(_$InvitationStatusEnumMap, json['status']),
      expiresAt: DateTime.parse(json['expires_at'] as String),
      createdAt: DateTime.parse(json['created_at'] as String),
      acceptedAt: json['accepted_at'] == null
          ? null
          : DateTime.parse(json['accepted_at'] as String),
      relationshipId: json['relationship_id'] as String?,
      inviterNickname: json['inviter_nickname'] as String?,
    );

Map<String, dynamic> _$InvitationToJson(Invitation instance) =>
    <String, dynamic>{
      'id': instance.id,
      'code': instance.code,
      'inviter_id': instance.inviterId,
      'invitee_id': instance.inviteeId,
      'status': _$InvitationStatusEnumMap[instance.status]!,
      'expires_at': instance.expiresAt.toIso8601String(),
      'created_at': instance.createdAt.toIso8601String(),
      'accepted_at': instance.acceptedAt?.toIso8601String(),
      'relationship_id': instance.relationshipId,
      'inviter_nickname': instance.inviterNickname,
    };

const _$InvitationStatusEnumMap = {
  InvitationStatus.pending: 'pending',
  InvitationStatus.accepted: 'accepted',
  InvitationStatus.rejected: 'rejected',
  InvitationStatus.expired: 'expired',
};
