/// Mimo — Unit test: Invitation model.
import 'package:flutter_test/flutter_test.dart';
import 'package:mimo/data/models/invitation.dart';

void main() {
  group('Invitation', () {
    const json = {
      'id': 'i1',
      'code': 'ABC123',
      'inviter_id': 'u1',
      'invitee_id': null,
      'status': 'pending',
      'expires_at': '2026-12-31T23:59:59.999Z',
      'created_at': '2026-01-01T00:00:00.000Z',
      'accepted_at': null,
      'relationship_id': null,
      'inviter_nickname': null,
    };

    test('fromJson reads all fields', () {
      final inv = Invitation.fromJson(json);
      expect(inv.id, 'i1');
      expect(inv.code, 'ABC123');
      expect(inv.inviterId, 'u1');
      expect(inv.inviteeId, isNull);
      expect(inv.status, InvitationStatus.pending);
      expect(inv.expiresAt, DateTime.parse('2026-12-31T23:59:59.999Z'));
      expect(inv.createdAt, DateTime.parse('2026-01-01T00:00:00.000Z'));
      expect(inv.acceptedAt, isNull);
      expect(inv.relationshipId, isNull);
      expect(inv.isPending, isTrue);
      expect(inv.isExpired, isFalse);
    });

    test('toJson round-trips to the original map', () {
      final inv = Invitation.fromJson(json);
      expect(inv.toJson(), json);
    });

    test('accepted invitation is not pending', () {
      final inv = Invitation.fromJson({...json, 'status': 'accepted'});
      expect(inv.status, InvitationStatus.accepted);
      expect(inv.isPending, isFalse);
    });
  });
}
