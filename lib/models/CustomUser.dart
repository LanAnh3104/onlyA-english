class CustomUser {
  final String uid;
  final String? displayName;
  final String email;
  final String? dateOfBirth;
  final String? sex;
  final int points;
  final int streak;
  final int level;
  final List<String> completedCourses;
  final List<String> unlockedBadges;
  final String role;
  final bool isVip;

  CustomUser({
    required this.uid,
    this.displayName,
    required this.email,
    this.dateOfBirth,
    this.sex,
    this.points = 0,
    this.streak = 0,
    this.level = 1,
    this.completedCourses = const [],
    this.unlockedBadges = const [],
    this.role = 'user',
    this.isVip = false,
  });

  factory CustomUser.fromMap(Map<String, dynamic> data, String uid) {
    return CustomUser(
      uid: uid,
      displayName: data['displayName'],
      email: data['email'] ?? 'Email not found',
      sex: data['sex'] ?? 'Not specified',
      dateOfBirth: data['dateOfBirth'] ?? 'Not specified',
      points: data['points'] ?? 0,
      streak: data['streak'] ?? 0,
      level: data['level'] ?? 1,
      completedCourses: List<String>.from(data['completedCourses'] ?? []),
      unlockedBadges: List<String>.from(data['unlocked_badges'] ?? []),
      role: data['role'] ?? 'user',
      isVip: data['isVip'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'displayName': displayName,
      'email': email,
      'sex': sex,
      'dateOfBirth': dateOfBirth,
      'points': points,
      'streak': streak,
      'level': level,
      'completedCourses': completedCourses,
      'unlocked_badges': unlockedBadges,
      'role': role,
      'isVip': isVip,
    };
  }
}

