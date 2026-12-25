/// Mimo — Not modeli.
import 'package:json_annotation/json_annotation.dart';

part 'note.g.dart';

enum NoteType { text, drawing, mixed }

extension NoteTypeX on NoteType {
  String get value {
    switch (this) {
      case NoteType.text:
        return 'text';
      case NoteType.drawing:
        return 'drawing';
      case NoteType.mixed:
        return 'mixed';
    }
  }
}

NoteType noteTypeFromString(String s) {
  switch (s) {
    case 'text':
      return NoteType.text;
    case 'drawing':
      return NoteType.drawing;
    case 'mixed':
      return NoteType.mixed;
    default:
      return NoteType.drawing;
  }
}

enum DeliveryStatus { sent, delivered, seen }

extension DeliveryStatusX on DeliveryStatus {
  String get value {
    switch (this) {
      case DeliveryStatus.sent:
        return 'sent';
      case DeliveryStatus.delivered:
        return 'delivered';
      case DeliveryStatus.seen:
        return 'seen';
    }
  }
}

DeliveryStatus deliveryStatusFromString(String s) {
  switch (s) {
    case 'sent':
      return DeliveryStatus.sent;
    case 'delivered':
      return DeliveryStatus.delivered;
    case 'seen':
      return DeliveryStatus.seen;
    default:
      return DeliveryStatus.sent;
  }
}

@JsonSerializable()
class Note {
  final String id;
  final String senderId;
  final String recipientId;
  final NoteType type;
  final String? content;
  final String? imageUrl;
  final DateTime? expirationDate;
  final DeliveryStatus deliveryStatus;
  final DateTime createdAt;
  final DateTime? deliveredAt;
  final DateTime? seenAt;

  Note({
    required this.id,
    required this.senderId,
    required this.recipientId,
    required this.type,
    this.content,
    this.imageUrl,
    this.expirationDate,
    required this.deliveryStatus,
    required this.createdAt,
    this.deliveredAt,
    this.seenAt,
  });

  factory Note.fromJson(Map<String, dynamic> json) => _$NoteFromJson(json);
  Map<String, dynamic> toJson() => _$NoteToJson(this);

  bool get isSent => deliveryStatus == DeliveryStatus.sent;
  bool get isDelivered => deliveryStatus == DeliveryStatus.delivered;
  bool get isSeen => deliveryStatus == DeliveryStatus.seen;
  bool get isExpired {
    if (expirationDate == null) return false;
    return DateTime.now().isAfter(expirationDate!);
  }
}
