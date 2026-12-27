/// Mimo — İki kullanıcı arasındaki bağlantı modeli.
import 'package:json_annotation/json_annotation.dart';

part 'relationship.g.dart';

enum RelationshipStatus { pending, active, disconnected, blocked }

@JsonSerializable()
class Relationship {
  final String id;
  @JsonKey(name: 'user_a_id')
  final String userAId;
  @JsonKey(name: 'user_b_id')
  final String userBId;
  final RelationshipStatus status;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  @JsonKey(name: 'updated_at')
  final DateTime updatedAt;

  Relationship({
    required this.id,
    required this.userAId,
    required this.userBId,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Relationship.fromJson(Map<String, dynamic> json) =>
      _$RelationshipFromJson(json);
  Map<String, dynamic> toJson() => _$RelationshipToJson(this);

  /// Karşı tarafın kullanıcı ID'sini döndürür (verilen kullanıcı hariç).
  String otherUserId(String currentUserId) {
    return userAId == currentUserId ? userBId : userAId;
  }

  bool get isActive => status == RelationshipStatus.active;
  bool get isPending => status == RelationshipStatus.pending;
}
