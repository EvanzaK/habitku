/// Entitas Profil Pengguna & Pengaturan Lokal (Clean Fresh Account)
class UserProfileEntity {
  final String name;
  final String fullName;
  final String bio;
  final String? avatarUrl;
  final int totalXp;
  final int currentLevel;
  final int streakFreezesAvailable;
  final List<String> unlockedBadgeIds;

  // Jadwal Notifikasi Lokal
  final bool isMorningBriefingActive;
  final String morningBriefingTime; // e.g. "07:00"
  final bool isEveningReviewActive;
  final String eveningReviewTime;   // e.g. "21:30"

  const UserProfileEntity({
    this.name = 'Kamu',
    this.fullName = 'Pengguna Baru',
    this.bio = 'Membangun kebiasaan dengan tenang',
    this.avatarUrl,
    this.totalXp = 0,
    this.currentLevel = 1,
    this.streakFreezesAvailable = 2,
    this.unlockedBadgeIds = const [
      'badge_first_step',
    ],
    this.isMorningBriefingActive = true,
    this.morningBriefingTime = '07:00',
    this.isEveningReviewActive = true,
    this.eveningReviewTime = '21:30',
  });

  UserProfileEntity copyWith({
    String? name,
    String? fullName,
    String? bio,
    String? avatarUrl,
    int? totalXp,
    int? currentLevel,
    int? streakFreezesAvailable,
    List<String>? unlockedBadgeIds,
    bool? isMorningBriefingActive,
    String? morningBriefingTime,
    bool? isEveningReviewActive,
    String? eveningReviewTime,
  }) {
    return UserProfileEntity(
      name: name ?? this.name,
      fullName: fullName ?? this.fullName,
      bio: bio ?? this.bio,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      totalXp: totalXp ?? this.totalXp,
      currentLevel: currentLevel ?? this.currentLevel,
      streakFreezesAvailable:
          streakFreezesAvailable ?? this.streakFreezesAvailable,
      unlockedBadgeIds: unlockedBadgeIds ?? this.unlockedBadgeIds,
      isMorningBriefingActive:
          isMorningBriefingActive ?? this.isMorningBriefingActive,
      morningBriefingTime: morningBriefingTime ?? this.morningBriefingTime,
      isEveningReviewActive:
          isEveningReviewActive ?? this.isEveningReviewActive,
      eveningReviewTime: eveningReviewTime ?? this.eveningReviewTime,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'fullName': fullName,
      'bio': bio,
      'avatarUrl': avatarUrl,
      'totalXp': totalXp,
      'currentLevel': currentLevel,
      'streakFreezesAvailable': streakFreezesAvailable,
      'unlockedBadgeIds': unlockedBadgeIds,
      'isMorningBriefingActive': isMorningBriefingActive,
      'morningBriefingTime': morningBriefingTime,
      'isEveningReviewActive': isEveningReviewActive,
      'eveningReviewTime': eveningReviewTime,
    };
  }

  factory UserProfileEntity.fromJson(Map<String, dynamic> json) {
    return UserProfileEntity(
      name: json['name'] as String? ?? 'Kamu',
      fullName: json['fullName'] as String? ?? 'Pengguna Baru',
      bio: json['bio'] as String? ?? 'Membangun kebiasaan dengan tenang',
      avatarUrl: json['avatarUrl'] as String?,
      totalXp: json['totalXp'] as int? ?? 0,
      currentLevel: json['currentLevel'] as int? ?? 1,
      streakFreezesAvailable: json['streakFreezesAvailable'] as int? ?? 2,
      unlockedBadgeIds: (json['unlockedBadgeIds'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [
            'badge_first_step',
          ],
      isMorningBriefingActive:
          json['isMorningBriefingActive'] as bool? ?? true,
      morningBriefingTime:
          json['morningBriefingTime'] as String? ?? '07:00',
      isEveningReviewActive:
          json['isEveningReviewActive'] as bool? ?? true,
      eveningReviewTime:
          json['eveningReviewTime'] as String? ?? '21:30',
    );
  }
}
