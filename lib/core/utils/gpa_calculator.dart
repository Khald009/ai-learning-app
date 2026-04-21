class GPACalculator {
  /// Calculates the GPA on a 4.0 scale based on Quiz and Typing performance.
  /// Weights: Quiz (70%), Typing (30%).
  static double calculate({
    required double quizPercentage, // 0.0 to 100.0
    required double typingAccuracy, // 0.0 to 100.0
    required int wpm,
  }) {
    // 1. Map Quiz to 4.0 Scale
    double quizGPA = _mapToFourPoint(quizPercentage);

    // 2. Map Typing to 4.0 Scale (Accuracy + WPM threshold)
    // We treat 60 WPM as a 'perfect' baseline for student speed
    double wpmFactor = (wpm / 60).clamp(0.0, 1.0);
    double typingScore = (typingAccuracy * 0.7) + (wpmFactor * 30.0);
    double typingGPA = _mapToFourPoint(typingScore);

    // 3. Weighted Average (70/30)
    double finalGPA = (quizGPA * 0.7) + (typingGPA * 0.3);
    
    return double.parse(finalGPA.toStringAsFixed(2));
  }

  static double _mapToFourPoint(double percentage) {
    if (percentage >= 90) return 4.0;
    if (percentage >= 80) return 3.0;
    if (percentage >= 70) return 2.0;
    if (percentage >= 60) return 1.0;
    return 0.0;
  }
  
  static String getGradeLabel(double gpa) {
    if (gpa >= 3.5) return 'Distinction';
    if (gpa >= 3.0) return 'High Pass';
    if (gpa >= 2.0) return 'Pass';
    return 'Re-Study Advised';
  }
}
