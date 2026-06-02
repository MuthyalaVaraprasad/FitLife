class BodyStats {
  final double weightKg;
  final double heightCm;
  final double bodyFatPercentage;
  final double muscleMassKg;
  final double waterIntakeLiters;
  final DateTime date;

  BodyStats({
    required this.weightKg,
    required this.heightCm,
    required this.bodyFatPercentage,
    required this.muscleMassKg,
    required this.waterIntakeLiters,
    required this.date,
  });

  double get bmi {
    if (heightCm <= 0) return 0.0;
    double heightMeters = heightCm / 100.0;
    return weightKg / (heightMeters * heightMeters);
  }

  String get bmiCategory {
    double val = bmi;
    if (val < 18.5) return 'Underweight';
    if (val < 25.0) return 'Normal';
    if (val < 30.0) return 'Overweight';
    return 'Obese';
  }

  Map<String, dynamic> toMap() {
    return {
      'weightKg': weightKg,
      'heightCm': heightCm,
      'bodyFatPercentage': bodyFatPercentage,
      'muscleMassKg': muscleMassKg,
      'waterIntakeLiters': waterIntakeLiters,
      'date': date.toIso8601String(),
    };
  }

  factory BodyStats.fromMap(Map<String, dynamic> map) {
    return BodyStats(
      weightKg: (map['weightKg'] ?? 0.0) as double,
      heightCm: (map['heightCm'] ?? 0.0) as double,
      bodyFatPercentage: (map['bodyFatPercentage'] ?? 0.0) as double,
      muscleMassKg: (map['muscleMassKg'] ?? 0.0) as double,
      waterIntakeLiters: (map['waterIntakeLiters'] ?? 0.0) as double,
      date: DateTime.parse(map['date'] ?? DateTime.now().toIso8601String()),
    );
  }
}
