// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'relationship.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Relationship _$RelationshipFromJson(Map<String, dynamic> json) => Relationship(
  id: json['id'] as String,
  userAId: json['userAId'] as String,
  userBId: json['userBId'] as String,
  status: $enumDecode(_$RelationshipStatusEnumMap, json['status']),
  createdAt: DateTime.parse(json['createdAt'] as String),
  updatedAt: DateTime.parse(json['updatedAt'] as String),
);

Map<String, dynamic> _$RelationshipToJson(Relationship instance) =>
    <String, dynamic>{
      'id': instance.id,
      'userAId': instance.userAId,
      'userBId': instance.userBId,
      'status': _$RelationshipStatusEnumMap[instance.status]!,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
    };

const _$RelationshipStatusEnumMap = {
  RelationshipStatus.pending: 'pending',
  RelationshipStatus.active: 'active',
  RelationshipStatus.disconnected: 'disconnected',
  RelationshipStatus.blocked: 'blocked',
};
