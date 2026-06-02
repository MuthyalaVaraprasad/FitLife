class AiService {
  // Generate intelligent suggestions based on profile goals & activity levels
  static Map<String, dynamic> generateSuggestions({
    required double weightKg,
    required double heightCm,
    required String fitnessGoal, // 'Weight Loss', 'Muscle Gain', 'Fitness Maintenance'
    required int streakDays,
  }) {
    double heightM = heightCm / 100.0;
    double bmi = weightKg / (heightM * heightM);

    // AI Heuristics
    String workoutRecommendation = '';
    int recommendedCalories = 2000;
    int recommendedWaterMl = 3000;
    String healthTip = '';

    if (fitnessGoal == 'Weight Loss') {
      workoutRecommendation = '30 min HIIT Cardio + 15 min Core Workout';
      recommendedCalories = (weightKg * 24).toInt(); // calorie deficit target
      recommendedWaterMl = 3200;
      healthTip = 'Focus on complex carbohydrates and high-fiber foods to sustain longer fullness levels.';
    } else if (fitnessGoal == 'Muscle Gain') {
      workoutRecommendation = '45 min Dumbbell Push/Pull Session + 10 min Hypertrophy Cooldown';
      recommendedCalories = (weightKg * 34).toInt(); // surplus target
      recommendedWaterMl = 3500;
      healthTip = 'Ensure a protein intake of approximately 1.6g to 2g per kilogram of body weight to support muscle fiber repair.';
    } else {
      workoutRecommendation = '20 min Outdoor Jogging + 20 min Flexibility Stretching';
      recommendedCalories = (weightKg * 30).toInt(); // maintenance target
      recommendedWaterMl = 3000;
      healthTip = 'Consistency is key. Active recovery days like walking or stretching prevent long-term stress fatigue.';
    }

    // Adapt to BMI levels
    if (bmi >= 25.0) {
      healthTip += ' Additionally, introducing brisk walking sessions before breakfast aids fat oxidation.';
    }

    // Adapt to streaks
    if (streakDays >= 5) {
      healthTip += ' Awesome job on your $streakDays-day streak! Ensure adequate sleep hours (7-8 hours) for optimal nervous system recovery.';
    }

    return {
      'workout': workoutRecommendation,
      'calories': recommendedCalories,
      'water': recommendedWaterMl,
      'tip': healthTip,
    };
  }

  // Retrieve a motivational quote
  static String getDailyQuote(int dayOfYear) {
    final List<String> quotes = [
      "The only bad workout is the one that didn't happen.",
      "Energy flows where attention goes. Focus on your strength.",
      "Hydration is key. Your muscles are 75% water.",
      "Consistency is the compound interest of self-improvement.",
      "Your body can stand almost anything. It's your mind that you have to convince.",
      "Small daily logs accumulate into massive lifestyle transformations.",
      "Success isn't always about greatness. It's about consistency.",
      "You don't have to be extreme, just consistent."
    ];
    return quotes[dayOfYear % quotes.length];
  }
}
