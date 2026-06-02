import 'package:flutter/material.dart';
import '../models/workout.dart';
import '../models/activity.dart';
import '../models/water_log.dart';
import '../models/body_stats.dart';
import '../models/user_profile.dart';
import '../services/database_service.dart';
import '../themes/app_theme.dart';

class FitnessProvider extends ChangeNotifier {
  final DatabaseService _dbService = DatabaseService();

  List<Workout> _workouts = [];
  List<Activity> _activities = [];
  List<WaterLog> _waterLogs = [];
  List<BodyStats> _bodyStatsList = [];
  UserProfile? _profile;
  
  bool _isInitialized = false;
  int _selectedNavIndex = 0;
  bool _isDarkMode = true;

  // Getters
  List<Workout> get workouts => _workouts;
  List<Activity> get activities => _activities;
  List<WaterLog> get waterLogs => _waterLogs;
  List<BodyStats> get bodyStatsList => _bodyStatsList;
  UserProfile? get profile => _profile;
  bool get isInitialized => _isInitialized;
  int get selectedNavIndex => _selectedNavIndex;
  bool get isDarkMode => _isDarkMode;

  // Initialize and load all data
  Future<void> init() async {
    if (_isInitialized) return;

    _workouts = await _dbService.getWorkouts();
    _activities = await _dbService.getActivities();
    _waterLogs = await _dbService.getWaterLogs();
    _bodyStatsList = await _dbService.getBodyStats();
    _profile = await _dbService.getUserProfile();
    
    // Sort items chronologically (latest first)
    _workouts.sort((a, b) => b.date.compareTo(a.date));
    _activities.sort((a, b) => b.date.compareTo(a.date));
    _waterLogs.sort((a, b) => b.date.compareTo(a.date));
    _bodyStatsList.sort((a, b) => b.date.compareTo(a.date));

    _isInitialized = true;
    notifyListeners();
  }

  // Navigation
  void setNavIndex(int index) {
    _selectedNavIndex = index;
    notifyListeners();
  }

  // Theme Toggle
  void toggleDarkMode() {
    _isDarkMode = !_isDarkMode;
    AppTheme.isDarkMode = _isDarkMode;
    notifyListeners();
  }

  // Calculated Metrics
  int get todaySteps {
    final today = DateTime.now();
    return _activities
        .where((a) => a.date.year == today.year && a.date.month == today.month && a.date.day == today.day)
        .fold(0, (sum, a) => sum + a.steps);
  }

  int get todayCaloriesBurned {
    final today = DateTime.now();
    // Sum from recorded workouts + standard activity logs today
    int workoutCals = _workouts
        .where((w) => w.date.year == today.year && w.date.month == today.month && w.date.day == today.day)
        .fold(0, (sum, w) => sum + w.caloriesBurned);
        
    int activityCals = _activities
        .where((a) => a.date.year == today.year && a.date.month == today.month && a.date.day == today.day && a.type != 'Running') // avoid double counting if duplicate logged
        .fold(0, (sum, a) => sum + a.caloriesBurned);

    return workoutCals + activityCals;
  }

  int get todayWorkoutDuration {
    final today = DateTime.now();
    return _workouts
        .where((w) => w.date.year == today.year && w.date.month == today.month && w.date.day == today.day)
        .fold(0, (sum, w) => sum + w.durationMinutes);
  }

  int get todayWaterIntakeMl {
    final today = DateTime.now();
    return _waterLogs
        .where((wl) => wl.date.year == today.year && wl.date.month == today.month && wl.date.day == today.day)
        .fold(0, (sum, wl) => sum + wl.amountMl);
  }

  BodyStats get latestBodyStats {
    if (_bodyStatsList.isEmpty) {
      return BodyStats(
        weightKg: 72.5,
        heightCm: 175,
        bodyFatPercentage: 18.5,
        muscleMassKg: 56.3,
        waterIntakeLiters: 2.1,
        date: DateTime.now(),
      );
    }
    return _bodyStatsList.first;
  }

  // Workouts Actions
  Future<void> addWorkout(Workout workout) async {
    _workouts.insert(0, workout);
    await _dbService.saveWorkouts(_workouts);
    
    // Auto log corresponding activity
    final correspondingActivity = Activity(
      id: 'act_${workout.id}',
      steps: workout.category == 'Running' ? (workout.durationMinutes * 150) : 0, // estimate steps
      caloriesBurned: workout.caloriesBurned,
      durationMinutes: workout.durationMinutes,
      type: workout.category,
      date: workout.date,
    );
    await addActivity(correspondingActivity);
    
    _checkAchievements();
    notifyListeners();
  }

  Future<void> deleteWorkout(String workoutId) async {
    _workouts.removeWhere((w) => w.id == workoutId);
    _activities.removeWhere((a) => a.id == 'act_$workoutId');
    await _dbService.saveWorkouts(_workouts);
    await _dbService.saveActivities(_activities);
    notifyListeners();
  }

  // Activities Actions
  Future<void> addActivity(Activity activity) async {
    _activities.insert(0, activity);
    await _dbService.saveActivities(_activities);
    _checkAchievements();
    notifyListeners();
  }

  // Water Actions
  Future<void> addWater(int amountMl) async {
    final log = WaterLog(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      amountMl: amountMl,
      date: DateTime.now(),
    );
    _waterLogs.insert(0, log);
    await _dbService.saveWaterLogs(_waterLogs);
    _checkAchievements();
    notifyListeners();
  }

  Future<void> removeLastWaterLog() async {
    if (_waterLogs.isNotEmpty) {
      _waterLogs.removeAt(0);
      await _dbService.saveWaterLogs(_waterLogs);
      notifyListeners();
    }
  }

  // Body Stats Actions
  Future<void> updateBodyStats(double weight, double height, double fat, double muscle, double water) async {
    final newStats = BodyStats(
      weightKg: weight,
      heightCm: height,
      bodyFatPercentage: fat,
      muscleMassKg: muscle,
      waterIntakeLiters: water,
      date: DateTime.now(),
    );
    _bodyStatsList.insert(0, newStats);
    await _dbService.saveBodyStats(_bodyStatsList);
    notifyListeners();
  }

  // Profile Actions
  Future<void> updateProfile(UserProfile newProfile) async {
    _profile = newProfile;
    await _dbService.saveUserProfile(_profile!);
    notifyListeners();
  }

  Future<void> toggleReminders() async {
    if (_profile != null) {
      _profile = _profile!.copyWith(remindersEnabled: !_profile!.remindersEnabled);
      await _dbService.saveUserProfile(_profile!);
      notifyListeners();
    }
  }

  // Achievement Check Engine
  void _checkAchievements() {
    if (_profile == null) return;

    List<String> currentAch = List.from(_profile!.achievements);
    bool updated = false;

    // First Workout Achievement
    if (_workouts.isNotEmpty && !currentAch.contains('First Workout')) {
      currentAch.add('First Workout');
      updated = true;
    }

    // Hydration Hero Achievement
    if (todayWaterIntakeMl >= (_profile?.dailyWaterGoalMl ?? 3000) && !currentAch.contains('Hydration Hero')) {
      currentAch.add('Hydration Hero');
      updated = true;
    }

    // Step Master
    if (todaySteps >= (_profile?.dailyStepGoal ?? 10000) && !currentAch.contains('Step Master')) {
      currentAch.add('Step Master');
      updated = true;
    }

    // Workout Beast (5 workouts logged)
    if (_workouts.length >= 5 && !currentAch.contains('Workout Beast')) {
      currentAch.add('Workout Beast');
      updated = true;
    }

    if (updated) {
      _profile = _profile!.copyWith(achievements: currentAch);
      _dbService.saveUserProfile(_profile!);
    }
  }
}
