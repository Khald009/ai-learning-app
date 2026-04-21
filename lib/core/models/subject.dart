import 'package:hive/hive.dart';

@HiveType(typeId: 0)
class Subject extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String subtitle;

  @HiveField(3)
  final int iconCodePoint;

  @HiveField(4)
  final double progress;

  Subject({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.iconCodePoint,
    this.progress = 0.0,
  });
}
