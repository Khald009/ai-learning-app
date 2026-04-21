import 'package:hive/hive.dart';

@HiveType(typeId: 2)
class Progress extends HiveObject {
  @HiveField(0)
  final String lectureId;

  @HiveField(1)
  final int quizScore; // Correct answers count

  @HiveField(2)
  final int quizTotal; // Total questions

  @HiveField(3)
  final int wpm;

  @HiveField(4)
  final double accuracy;

  @HiveField(5)
  final DateTime timestamp;

  Progress({
    required this.lectureId,
    required this.quizScore,
    required this.quizTotal,
    required this.wpm,
    required this.accuracy,
    required this.timestamp,
  });
}
