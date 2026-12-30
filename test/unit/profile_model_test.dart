/// Mimo — Unit test: Profile model.
import 'package:flutter_test/flutter_test.dart';
import 'package:mimo/data/models/profile.dart';

void main() {
  group('Profile', () {
    const json = {
      'id': 'u123',
      'nickname': 'ismail',
      'avatar_url': null,
      'avatar_emoji': null,
      'created_at': '2026-01-01T00:00:00.000Z',
      'updated_at': '2026-01-02T00:00:00.000Z',
      'onboarding_completed': false,
    };

    test('fromJson reads all fields', () {
      final p = Profile.fromJson(json);
      expect(p.id, 'u123');
      expect(p.nickname, 'ismail');
      expect(p.avatarUrl, isNull);
      expect(p.createdAt, DateTime.parse('2026-01-01T00:00:00.000Z'));
      expect(p.updatedAt, DateTime.parse('2026-01-02T00:00:00.000Z'));
      expect(p.onboardingCompleted, isFalse);
    });

    test('toJson round-trips to the original map', () {
      final p = Profile.fromJson(json);
      expect(p.toJson(), json);
    });

    test('copyWith updates only provided fields', () {
      final p = Profile.fromJson(json);
      final p2 = p.copyWith(nickname: 'yeni', onboardingCompleted: true);
      expect(p2.nickname, 'yeni');
      expect(p2.onboardingCompleted, isTrue);
      expect(p2.id, 'u123');
      expect(p2.avatarUrl, isNull);
      expect(p2.createdAt, p.createdAt);
    });
  });
}
