class WaterLog {
  final String id;
  final int amountMl;
  final DateTime date;

  WaterLog({
    required this.id,
    required this.amountMl,
    required this.date,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'amountMl': amountMl,
      'date': date.toIso8601String(),
    };
  }

  factory WaterLog.fromMap(Map<String, dynamic> map) {
    return WaterLog(
      id: map['id'] ?? '',
      amountMl: map['amountMl'] ?? 0,
      date: DateTime.parse(map['date'] ?? DateTime.now().toIso8601String()),
    );
  }
}
