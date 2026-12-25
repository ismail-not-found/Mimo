/// Mimo — Relationship status extension.
import 'package:mimo/data/models/relationship.dart';

extension RelationshipStatusX on RelationshipStatus {
  String get value {
    switch (this) {
      case RelationshipStatus.pending:
        return 'pending';
      case RelationshipStatus.active:
        return 'active';
      case RelationshipStatus.disconnected:
        return 'disconnected';
      case RelationshipStatus.blocked:
        return 'blocked';
    }
  }
}

RelationshipStatus relationshipStatusFromString(String s) {
  switch (s) {
    case 'pending':
      return RelationshipStatus.pending;
    case 'active':
      return RelationshipStatus.active;
    case 'disconnected':
      return RelationshipStatus.disconnected;
    case 'blocked':
      return RelationshipStatus.blocked;
    default:
      return RelationshipStatus.pending;
  }
}
