import 'package:flutter_test/flutter_test.dart';
import 'package:habitku/features/profile/presentation/controllers/profile_controller.dart';

void main() {
  group('Profile Customization Tests', () {
    test('State awal profil memiliki nilai bawaan yang valid', () {
      final notifier = ProfileNotifier();
      expect(notifier.state.name, 'Kamu');
      expect(notifier.state.fullName, 'Pengguna Baru');
      expect(notifier.state.currentLevel, 1);
    });

    test('updateProfile berhasil mengubah nama, bio, dan avatar secara reaktif', () {
      final notifier = ProfileNotifier();

      notifier.updateProfile(
        name: 'Rayhan',
        fullName: 'Rayhan Kusuma',
        bio: 'Fokus pada konsistensi 1% tiap hari',
        avatarUrl: 'https://images.unsplash.com/photo-1539571696357-5a69c17a67c6',
      );

      expect(notifier.state.name, 'Rayhan');
      expect(notifier.state.fullName, 'Rayhan Kusuma');
      expect(notifier.state.bio, 'Fokus pada konsistensi 1% tiap hari');
      expect(notifier.state.avatarUrl, 'https://images.unsplash.com/photo-1539571696357-5a69c17a67c6');
    });

    test('addXp berhasil menaikkan XP dan Level pengguna', () {
      final notifier = ProfileNotifier();
      final initialXp = notifier.state.totalXp;

      notifier.addXp(200);

      expect(notifier.state.totalXp, initialXp + 200);
      expect(notifier.state.currentLevel, (notifier.state.totalXp ~/ 250) + 1);
    });

    test('Toggle reminder briefing berhasil mengubah status boolean', () {
      final notifier = ProfileNotifier();
      final initialMorning = notifier.state.isMorningBriefingActive;

      notifier.toggleMorningBriefing();
      expect(notifier.state.isMorningBriefingActive, !initialMorning);

      notifier.toggleEveningReview();
      expect(notifier.state.isEveningReviewActive, false);
    });
  });
}
