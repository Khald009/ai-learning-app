import 'package:hive/hive.dart';

@HiveType(typeId: 1)
class Lecture extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String subjectId;

  @HiveField(2)
  final String title;

  @HiveField(3)
  final String date;

  @HiveField(4)
  final String duration;

  @HiveField(5)
  final String content;

  Lecture({
    required this.id,
    required this.subjectId,
    required this.title,
    required this.date,
    required this.duration,
    required this.content,
  });
}
