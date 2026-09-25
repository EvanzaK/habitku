import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/database/initial_seed_data.dart';
import '../../../../core/notifications/reminder_scheduler.dart';
import '../../../../core/services/storage_service.dart';
import '../../domain/models/user_profile_entity.dart';

class ProfileNotifier extends StateNotifier<UserProfileEntity> {
  ProfileNotifier({UserProfileEntity? initialProfile})
      : super(initialProfile ?? InitialSeedData.defaultProfile) {
    _loadFromStorage();
  }

  Future<void> _loadFromStorage() async {
    final savedProfile = await StorageService.loadProfile();
    if (savedProfile != null) {
      state = savedProfile;
    }
  }

  void _saveToStorage() {
    StorageService.saveProfile(state);
  }

  void addXp(int amount) {
    final nextXp = state.totalXp + amount;
    final nextLevel = (nextXp ~/ 250) + 1;
    state = state.copyWith(
      totalXp: nextXp,
      currentLevel: nextLevel,
    );
    _saveToStorage();
  }

  void toggleMorningBriefing() {
    final nextState = !state.isMorningBriefingActive;
    state = state.copyWith(isMorningBriefingActive: nextState);
    _saveToStorage();
    if (nextState) {
      ReminderScheduler.scheduleMorningBriefing(state.morningBriefingTime);
    }
  }

  void toggleEveningReview() {
    final nextState = !state.isEveningReviewActive;
    state = state.copyWith(isEveningReviewActive: nextState);
    _saveToStorage();
    if (nextState) {
      ReminderScheduler.scheduleEveningReview(state.eveningReviewTime);
    }
  }

  void updateMorningBriefingTime(String timeStr) {
    state = state.copyWith(morningBriefingTime: timeStr);
    _saveToStorage();
    if (state.isMorningBriefingActive) {
      ReminderScheduler.scheduleMorningBriefing(timeStr);
    }
  }

  void updateEveningReviewTime(String timeStr) {
    state = state.copyWith(eveningReviewTime: timeStr);
    _saveToStorage();
    if (state.isEveningReviewActive) {
      ReminderScheduler.scheduleEveningReview(timeStr);
    }
  }

  /// Kustomisasi / Ubah Profil Pengguna
  void updateProfile({
    required String name,
    required String fullName,
    required String bio,
    required String avatarUrl,
  }) {
    state = state.copyWith(
      name: name,
      fullName: fullName,
      bio: bio,
      avatarUrl: avatarUrl,
    );
    _saveToStorage();
  }
}

final profileProvider =
    StateNotifierProvider<ProfileNotifier, UserProfileEntity>((ref) {
  return ProfileNotifier();
});
