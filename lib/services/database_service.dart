import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/workout.dart';
import '../models/activity.dart';
import '../models/water_log.dart';
import '../models/body_stats.dart';
import '../models/user_profile.dart';

class DatabaseService {
  static const String _workoutsKey = 'fitlife_workouts';
  static const String _activitiesKey = 'fitlife_activities';
  static const String _waterLogsKey = 'fitlife_water_logs';
  static const String _bodyStatsKey = 'fitlife_body_stats';
  static const String _profileKey = 'fitlife_profile';

  // Get shared preferences instance
  Future<SharedPreferences> _getPrefs() async {
    return await SharedPreferences.getInstance();
  }

  // Workouts
  Future<List<Workout>> getWorkouts() async {
    final prefs = await _getPrefs();
    final jsonStr = prefs.getString(_workoutsKey);
    if (jsonStr == null) return _getMockWorkouts();
    
    try {
      final List decoded = jsonDecode(jsonStr);
      return decoded.map((item) => Workout.fromMap(item)).toList();
    } catch (_) {
      return _getMockWorkouts();
    }
  }

  Future<void> saveWorkouts(List<Workout> workouts) async {
    final prefs = await _getPrefs();
    final data = workouts.map((w) => w.toMap()).toList();
    await prefs.setString(_workoutsKey, jsonEncode(data));
  }

  // Activities
  Future<List<Activity>> getActivities() async {
    final prefs = await _getPrefs();
    final jsonStr = prefs.getString(_activitiesKey);
    if (jsonStr == null) return _getMockActivities();

    try {
      final List decoded = jsonDecode(jsonStr);
      return decoded.map((item) => Activity.fromMap(item)).toList();
    } catch (_) {
      return _getMockActivities();
    }
  }

  Future<void> saveActivities(List<Activity> activities) async {
    final prefs = await _getPrefs();
    final data = activities.map((a) => a.toMap()).toList();
    await prefs.setString(_activitiesKey, jsonEncode(data));
  }

  // Water Logs
  Future<List<WaterLog>> getWaterLogs() async {
    final prefs = await _getPrefs();
    final jsonStr = prefs.getString(_waterLogsKey);
    if (jsonStr == null) return _getMockWaterLogs();

    try {
      final List decoded = jsonDecode(jsonStr);
      return decoded.map((item) => WaterLog.fromMap(item)).toList();
    } catch (_) {
      return _getMockWaterLogs();
    }
  }

  Future<void> saveWaterLogs(List<WaterLog> logs) async {
    final prefs = await _getPrefs();
    final data = logs.map((l) => l.toMap()).toList();
    await prefs.setString(_waterLogsKey, jsonEncode(data));
  }

  // Body Stats
  Future<List<BodyStats>> getBodyStats() async {
    final prefs = await _getPrefs();
    final jsonStr = prefs.getString(_bodyStatsKey);
    if (jsonStr == null) return _getMockBodyStats();

    try {
      final List decoded = jsonDecode(jsonStr);
      return decoded.map((item) => BodyStats.fromMap(item)).toList();
    } catch (_) {
      return _getMockBodyStats();
    }
  }

  Future<void> saveBodyStats(List<BodyStats> stats) async {
    final prefs = await _getPrefs();
    final data = stats.map((s) => s.toMap()).toList();
    await prefs.setString(_bodyStatsKey, jsonEncode(data));
  }

  // Profile
  Future<UserProfile> getUserProfile() async {
    final prefs = await _getPrefs();
    final jsonStr = prefs.getString(_profileKey);
    if (jsonStr == null) return _getMockProfile();

    try {
      return UserProfile.fromMap(jsonDecode(jsonStr));
    } catch (_) {
      return _getMockProfile();
    }
  }

  Future<void> saveUserProfile(UserProfile profile) async {
    final prefs = await _getPrefs();
    await prefs.setString(_profileKey, jsonEncode(profile.toMap()));
  }

  // ----------------------------------------------------
  // Mock Data Seeders (For premium first-launch experience)
  // ----------------------------------------------------

  List<Workout> _getMockWorkouts() {
    final today = DateTime.now();
    return [
      Workout(
        id: 'w1',
        name: 'Morning Run',
        durationMinutes: 45,
        caloriesBurned: 450,
        category: 'Running',
        date: today.subtract(const Duration(days: 0)),
        heartRateHistory: [110, 115, 125, 130, 135, 128, 132, 140, 135, 128, 120],
      ),
      Workout(
        id: 'w2',
        name: 'Evening Yoga',
        durationMinutes: 30,
        caloriesBurned: 150,
        category: 'Yoga',
        date: today.subtract(const Duration(days: 1)),
        heartRateHistory: [85, 90, 95, 92, 88, 90, 85, 87, 89, 90, 85],
      ),
      Workout(
        id: 'w3',
        name: 'Power Gym Session',
        durationMinutes: 60,
        caloriesBurned: 520,
        category: 'Gym',
        date: today.subtract(const Duration(days: 2)),
        heartRateHistory: [95, 110, 128, 135, 142, 138, 145, 140, 132, 120, 105],
      ),
      Workout(
        id: 'w4',
        name: 'Afternoon Cycling',
        durationMinutes: 50,
        caloriesBurned: 380,
        category: 'Cycling',
        date: today.subtract(const Duration(days: 3)),
        heartRateHistory: [100, 108, 115, 122, 128, 130, 125, 120, 118, 110, 102],
      ),
      Workout(
        id: 'w5',
        name: 'Trail Running',
        durationMinutes: 55,
        caloriesBurned: 580,
        category: 'Running',
        date: today.subtract(const Duration(days: 4)),
        heartRateHistory: [115, 122, 130, 138, 145, 142, 148, 140, 135, 128, 118],
      ),
    ];
  }

  List<Activity> _getMockActivities() {
    final today = DateTime.now();
    return [
      Activity(id: 'a1', steps: 7245, caloriesBurned: 350, durationMinutes: 45, type: 'Running', date: today),
      Activity(id: 'a2', steps: 10450, caloriesBurned: 480, durationMinutes: 80, type: 'Walking', date: today.subtract(const Duration(days: 1))),
      Activity(id: 'a3', steps: 8900, caloriesBurned: 420, durationMinutes: 60, type: 'Cycling', date: today.subtract(const Duration(days: 2))),
      Activity(id: 'a4', steps: 6100, caloriesBurned: 290, durationMinutes: 45, type: 'Walking', date: today.subtract(const Duration(days: 3))),
      Activity(id: 'a5', steps: 11200, caloriesBurned: 530, durationMinutes: 90, type: 'Hiking', date: today.subtract(const Duration(days: 4))),
      Activity(id: 'a6', steps: 9400, caloriesBurned: 410, durationMinutes: 70, type: 'Running', date: today.subtract(const Duration(days: 5))),
      Activity(id: 'a7', steps: 8000, caloriesBurned: 380, durationMinutes: 65, type: 'Walking', date: today.subtract(const Duration(days: 6))),
    ];
  }

  List<WaterLog> _getMockWaterLogs() {
    final today = DateTime.now();
    return [
      WaterLog(id: 'wl1', amountMl: 250, date: today.subtract(const Duration(hours: 7))),
      WaterLog(id: 'wl2', amountMl: 500, date: today.subtract(const Duration(hours: 4))),
      WaterLog(id: 'wl3', amountMl: 250, date: today.subtract(const Duration(hours: 2))),
      WaterLog(id: 'wl4', amountMl: 600, date: today.subtract(const Duration(hours: 1))),
      WaterLog(id: 'wl5', amountMl: 500, date: today.subtract(const Duration(minutes: 15))),
    ];
  }

  List<BodyStats> _getMockBodyStats() {
    final today = DateTime.now();
    return [
      BodyStats(weightKg: 72.5, heightCm: 175, bodyFatPercentage: 18.5, muscleMassKg: 56.3, waterIntakeLiters: 2.1, date: today),
      BodyStats(weightKg: 72.8, heightCm: 175, bodyFatPercentage: 18.7, muscleMassKg: 56.1, waterIntakeLiters: 2.5, date: today.subtract(const Duration(days: 3))),
      BodyStats(weightKg: 73.2, heightCm: 175, bodyFatPercentage: 19.0, muscleMassKg: 55.8, waterIntakeLiters: 2.0, date: today.subtract(const Duration(days: 7))),
      BodyStats(weightKg: 73.5, heightCm: 175, bodyFatPercentage: 19.2, muscleMassKg: 55.5, waterIntakeLiters: 1.8, date: today.subtract(const Duration(days: 14))),
      BodyStats(weightKg: 74.0, heightCm: 175, bodyFatPercentage: 19.5, muscleMassKg: 55.0, waterIntakeLiters: 2.2, date: today.subtract(const Duration(days: 21))),
    ];
  }

  UserProfile _getMockProfile() {
    return UserProfile(
      name: 'Alex Johnson',
      email: 'alex@example.com',
      avatarUrl: '',
      fitnessLevel: 'Intermediate',
      dailyWaterGoalMl: 3000,
      dailyCalorieGoal: 2000,
      dailyStepGoal: 10000,
      streakDays: 5,
      achievements: ['First Workout', 'Hydration Hero', '5-Day Streak'],
      remindersEnabled: true,
    );
  }
}
