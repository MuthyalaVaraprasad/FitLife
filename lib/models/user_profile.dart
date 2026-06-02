import 'dart:convert';

class UserProfile {
  final String name;
  final String email;
  final String avatarUrl;
  final String fitnessLevel; // 'Beginner', 'Intermediate', 'Advanced'
  final int dailyWaterGoalMl;
  final int dailyCalorieGoal;
  final int dailyStepGoal;
  final int streakDays;
  final List<String> achievements;
  final bool remindersEnabled;

  UserProfile({
    required this.name,
    required this.email,
    required this.avatarUrl,
    required this.fitnessLevel,
    required this.dailyWaterGoalMl,
    required this.dailyCalorieGoal,
    required this.dailyStepGoal,
    required this.streakDays,
    required this.achievements,
    required this.remindersEnabled,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'avatarUrl': avatarUrl,
      'fitnessLevel': fitnessLevel,
      'dailyWaterGoalMl': dailyWaterGoalMl,
      'dailyCalorieGoal': dailyCalorieGoal,
      'dailyStepGoal': dailyStepGoal,
      'streakDays': streakDays,
      'achievements': jsonEncode(achievements),
      'remindersEnabled': remindersEnabled ? 1 : 0,
    };
  }

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    List<String> ach = [];
    if (map['achievements'] != null) {
      try {
        final decoded = jsonDecode(map['achievements']);
        if (decoded is List) {
          ach = decoded.map((e) => e.toString()).toList();
        }
      } catch (_) {
        ach = [];
      }
    }
    return UserProfile(
      name: map['name'] ?? 'Alex Johnson',
      email: map['email'] ?? 'alex@example.com',
      avatarUrl: map['avatarUrl'] ?? '',
      fitnessLevel: map['fitnessLevel'] ?? 'Intermediate',
      dailyWaterGoalMl: map['dailyWaterGoalMl'] ?? 3000,
      dailyCalorieGoal: map['dailyCalorieGoal'] ?? 2000,
      dailyStepGoal: map['dailyStepGoal'] ?? 10000,
      streakDays: map['streakDays'] ?? 5,
      achievements: ach,
      remindersEnabled: (map['remindersEnabled'] ?? 1) == 1,
    );
  }

  UserProfile copyWith({
    String? name,
    String? email,
    String? avatarUrl,
    String? fitnessLevel,
    int? dailyWaterGoalMl,
    int? dailyCalorieGoal,
    int? dailyStepGoal,
    int? streakDays,
    List<String>? achievements,
    bool? remindersEnabled,
  }) {
    return UserProfile(
      name: name ?? this.name,
      email: email ?? this.email,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      fitnessLevel: fitnessLevel ?? this.fitnessLevel,
      dailyWaterGoalMl: dailyWaterGoalMl ?? this.dailyWaterGoalMl,
      dailyCalorieGoal: dailyCalorieGoal ?? this.dailyCalorieGoal,
      dailyStepGoal: dailyStepGoal ?? this.dailyStepGoal,
      streakDays: streakDays ?? this.streakDays,
      achievements: achievements ?? this.achievements,
      remindersEnabled: remindersEnabled ?? this.remindersEnabled,
    );
  }
}
