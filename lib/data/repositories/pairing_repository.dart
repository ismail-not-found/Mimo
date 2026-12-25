library pairing_repository;

/// Mimo — Pairing repository (relationships + invitations).
import 'package:mimo/data/datasources/invitation_remote.dart';
import 'package:mimo/data/datasources/relationship_remote.dart';
import 'package:mimo/data/models/invitation.dart';
import 'package:mimo/data/models/relationship.dart';

class PairingRepository {
  final RelationshipRemoteDataSource _relationshipRemote;
  final InvitationRemoteDataSource _invitationRemote;

  PairingRepository({
    required RelationshipRemoteDataSource relationshipRemote,
    required InvitationRemoteDataSource invitationRemote,
  })  : _relationshipRemote = relationshipRemote,
        _invitationRemote = invitationRemote;

  // --- Relationships ---

  Future<List<Relationship>> getRelationships(String userId) async {
    return await _relationshipRemote.getRelationships(userId);
  }

  Future<Relationship?> getActiveRelationship(String userAId, String userBId) async {
    return await _relationshipRemote.getActiveRelationship(userAId, userBId);
  }

  Future<Relationship> createRelationship({
    required String userAId,
    required String userBId,
  }) async {
    return await _relationshipRemote.createRelationship(
      userAId: userAId,
      userBId: userBId,
    );
  }

  Future<void> disconnect(String relationshipId) async {
    await _relationshipRemote.disconnect(relationshipId);
  }

  Future<void> block(String relationshipId) async {
    await _relationshipRemote.block(relationshipId);
  }

  // --- Invitations ---

  Future<Invitation> createInvitation({
    required String inviterId,
    required String code,
    required DateTime expiresAt,
  }) async {
    return await _invitationRemote.createInvitation(
      inviterId: inviterId,
      code: code,
      expiresAt: expiresAt,
    );
  }

  Future<Invitation?> getInvitationByCode(String code) async {
    return await _invitationRemote.getInvitationByCode(code);
  }

  Future<List<Invitation>> getInvitationsByInviter(String inviterId) async {
    return await _invitationRemote.getInvitationsByInviter(inviterId);
  }

  Future<List<Invitation>> getPendingInvitationsForInvitee() async {
    return await _invitationRemote.getPendingInvitationsForInvitee();
  }

  Future<void> acceptInvitation({
    required String invitationId,
    required String inviteeId,
  }) async {
    await _invitationRemote.acceptInvitation(
      invitationId: invitationId,
      inviteeId: inviteeId,
    );
  }

  Future<void> rejectInvitation(String invitationId) async {
    await _invitationRemote.rejectInvitation(invitationId);
  }
}
