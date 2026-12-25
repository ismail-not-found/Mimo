// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'note.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Note _$NoteFromJson(Map<String, dynamic> json) => Note(
  id: json['id'] as String,
  senderId: json['senderId'] as String,
  recipientId: json['recipientId'] as String,
  type: $enumDecode(_$NoteTypeEnumMap, json['type']),
  content: json['content'] as String?,
  imageUrl: json['imageUrl'] as String?,
  expirationDate: json['expirationDate'] == null
      ? null
      : DateTime.parse(json['expirationDate'] as String),
  deliveryStatus: $enumDecode(_$DeliveryStatusEnumMap, json['deliveryStatus']),
  createdAt: DateTime.parse(json['createdAt'] as String),
  deliveredAt: json['deliveredAt'] == null
      ? null
      : DateTime.parse(json['deliveredAt'] as String),
  seenAt: json['seenAt'] == null
      ? null
      : DateTime.parse(json['seenAt'] as String),
);

Map<String, dynamic> _$NoteToJson(Note instance) => <String, dynamic>{
  'id': instance.id,
  'senderId': instance.senderId,
  'recipientId': instance.recipientId,
  'type': _$NoteTypeEnumMap[instance.type]!,
  'content': instance.content,
  'imageUrl': instance.imageUrl,
  'expirationDate': instance.expirationDate?.toIso8601String(),
  'deliveryStatus': _$DeliveryStatusEnumMap[instance.deliveryStatus]!,
  'createdAt': instance.createdAt.toIso8601String(),
  'deliveredAt': instance.deliveredAt?.toIso8601String(),
  'seenAt': instance.seenAt?.toIso8601String(),
};

const _$NoteTypeEnumMap = {
  NoteType.text: 'text',
  NoteType.drawing: 'drawing',
  NoteType.mixed: 'mixed',
};

const _$DeliveryStatusEnumMap = {
  DeliveryStatus.sent: 'sent',
  DeliveryStatus.delivered: 'delivered',
  DeliveryStatus.seen: 'seen',
};
