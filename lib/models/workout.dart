import 'dart:convert';

class Workout {
  final String id;
  final String name;
  final int durationMinutes;
  final int caloriesBurned;
  final String category; // 'Running', 'Cycling', 'Yoga', 'Gym', 'Other'
  final DateTime date;
  final List<int> heartRateHistory;

  Workout({
    required this.id,
    required this.name,
    required this.durationMinutes,
    required this.caloriesBurned,
    required this.category,
    required this.date,
    required this.heartRateHistory,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'durationMinutes': durationMinutes,
      'caloriesBurned': caloriesBurned,
      'category': category,
      'date': date.toIso8601String(),
      'heartRateHistory': jsonEncode(heartRateHistory),
    };
  }

  factory Workout.fromMap(Map<String, dynamic> map) {
    List<int> hrList = [];
    if (map['heartRateHistory'] != null) {
      try {
        final decoded = jsonDecode(map['heartRateHistory']);
        if (decoded is List) {
          hrList = decoded.map((e) => e as int).toList();
        }
      } catch (_) {
        hrList = [];
      }
    }
    return Workout(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      durationMinutes: map['durationMinutes'] ?? 0,
      caloriesBurned: map['caloriesBurned'] ?? 0,
      category: map['category'] ?? 'Other',
      date: DateTime.parse(map['date'] ?? DateTime.now().toIso8601String()),
      heartRateHistory: hrList,
    );
  }
}
