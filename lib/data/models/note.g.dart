// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'note.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Note _$NoteFromJson(Map<String, dynamic> json) => Note(
      id: json['id'] as String,
      senderId: json['sender_id'] as String,
      recipientId: json['recipient_id'] as String,
      type: $enumDecode(_$NoteTypeEnumMap, json['type']),
      content: json['content'] as String?,
      imageUrl: json['image_url'] as String?,
      backgroundColor: json['background_color'] as String? ?? '#FEFBF4',
      expirationDate: json['expiration_date'] == null
          ? null
          : DateTime.parse(json['expiration_date'] as String),
      deliveryStatus:
          $enumDecode(_$DeliveryStatusEnumMap, json['delivery_status']),
      createdAt: DateTime.parse(json['created_at'] as String),
      deliveredAt: json['delivered_at'] == null
          ? null
          : DateTime.parse(json['delivered_at'] as String),
      seenAt: json['seen_at'] == null
          ? null
          : DateTime.parse(json['seen_at'] as String),
    );

Map<String, dynamic> _$NoteToJson(Note instance) => <String, dynamic>{
      'id': instance.id,
      'sender_id': instance.senderId,
      'recipient_id': instance.recipientId,
      'type': _$NoteTypeEnumMap[instance.type]!,
      'content': instance.content,
      'image_url': instance.imageUrl,
      'background_color': instance.backgroundColor,
      'expiration_date': instance.expirationDate?.toIso8601String(),
      'delivery_status': _$DeliveryStatusEnumMap[instance.deliveryStatus]!,
      'created_at': instance.createdAt.toIso8601String(),
      'delivered_at': instance.deliveredAt?.toIso8601String(),
      'seen_at': instance.seenAt?.toIso8601String(),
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
