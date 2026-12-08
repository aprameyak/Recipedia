import 'package:flutter_test/flutter_test.dart';
import 'package:recipedia/models/user_profile.dart';

UserProfile sample() {
  return UserProfile(
    id: 'u1',
    email: 'sam@example.com',
    displayName: 'Sam',
    profileImageUrl: 'avatar.png',
    bio: 'Baker',
    about: 'Loves bread',
    createdAt: DateTime.utc(2024, 1, 2, 3, 4, 5),
    updatedAt: DateTime.utc(2024, 2, 3, 4, 5, 6),
    isPrivate: true,
    followerCount: 5,
    followingCount: 6,
    postCount: 7,
  );
}

void main() {
  group('UserProfile', () {
    test('toJson uses snake case columns', () {
      final json = sample().toJson();
      expect(json['display_name'], 'Sam');
      expect(json['profile_image_url'], 'avatar.png');
      expect(json['is_private'], true);
      expect(json['follower_count'], 5);
      expect(json['created_at'], '2024-01-02T03:04:05.000Z');
    });

    test('toJson and fromJson round trip', () {
      final original = sample();
      final copy = UserProfile.fromJson(original.toJson());
      expect(copy.toJson(), original.toJson());
    });

    test('fromJson applies defaults', () {
      final profile = UserProfile.fromJson({});
      expect(profile.id, '');
      expect(profile.email, '');
      expect(profile.displayName, '');
      expect(profile.profileImageUrl, isNull);
      expect(profile.isPrivate, false);
      expect(profile.followerCount, 0);
      expect(profile.followingCount, 0);
      expect(profile.postCount, 0);
    });

    test('copyWith keeps identity and creation date', () {
      final original = sample();
      final changed = original.copyWith(displayName: 'Alex', postCount: 9);
      expect(changed.displayName, 'Alex');
      expect(changed.postCount, 9);
      expect(changed.id, original.id);
      expect(changed.email, original.email);
      expect(changed.createdAt, original.createdAt);
      expect(changed.bio, original.bio);
    });

    test('copyWith refreshes updatedAt', () {
      final original = sample();
      expect(original.copyWith().updatedAt.isAfter(original.updatedAt), true);
    });
  });
}
