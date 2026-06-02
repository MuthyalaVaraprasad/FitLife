class Activity {
  final String id;
  final int steps;
  final int caloriesBurned;
  final int durationMinutes;
  final String type; // 'Walking', 'Running', 'Cycling', 'Hiking', 'Gym'
  final DateTime date;

  Activity({
    required this.id,
    required this.steps,
    required this.caloriesBurned,
    required this.durationMinutes,
    required this.type,
    required this.date,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'steps': steps,
      'caloriesBurned': caloriesBurned,
      'durationMinutes': durationMinutes,
      'type': type,
      'date': date.toIso8601String(),
    };
  }

  factory Activity.fromMap(Map<String, dynamic> map) {
    return Activity(
      id: map['id'] ?? '',
      steps: map['steps'] ?? 0,
      caloriesBurned: map['caloriesBurned'] ?? 0,
      durationMinutes: map['durationMinutes'] ?? 0,
      type: map['type'] ?? 'Walking',
      date: DateTime.parse(map['date'] ?? DateTime.now().toIso8601String()),
    );
  }
}
