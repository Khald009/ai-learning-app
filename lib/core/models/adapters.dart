import 'package:hive/hive.dart';
import 'subject.dart';
import 'lecture.dart';
import 'progress.dart';

class SubjectAdapter extends TypeAdapter<Subject> {
  @override
  final int typeId = 0;

  @override
  Subject read(BinaryReader reader) {
    return Subject(
      id: reader.read(),
      title: reader.read(),
      subtitle: reader.read(),
      iconCodePoint: reader.read(),
      progress: reader.read(),
    );
  }

  @override
  void write(BinaryWriter writer, Subject obj) {
    writer.write(obj.id);
    writer.write(obj.title);
    writer.write(obj.subtitle);
    writer.write(obj.iconCodePoint);
    writer.write(obj.progress);
  }
}

class LectureAdapter extends TypeAdapter<Lecture> {
  @override
  final int typeId = 1;

  @override
  Lecture read(BinaryReader reader) {
    return Lecture(
      id: reader.read(),
      subjectId: reader.read(),
      title: reader.read(),
      date: reader.read(),
      duration: reader.read(),
      content: reader.read(),
    );
  }

  @override
  void write(BinaryWriter writer, Lecture obj) {
    writer.write(obj.id);
    writer.write(obj.subjectId);
    writer.write(obj.title);
    writer.write(obj.date);
    writer.write(obj.duration);
    writer.write(obj.content);
  }
}

class ProgressAdapter extends TypeAdapter<Progress> {
  @override
  final int typeId = 2;

  @override
  Progress read(BinaryReader reader) {
    return Progress(
      lectureId: reader.read(),
      quizScore: reader.read(),
      quizTotal: reader.read(),
      wpm: reader.read(),
      accuracy: reader.read(),
      timestamp: DateTime.fromMillisecondsSinceEpoch(reader.read()),
    );
  }

  @override
  void write(BinaryWriter writer, Progress obj) {
    writer.write(obj.lectureId);
    writer.write(obj.quizScore);
    writer.write(obj.quizTotal);
    writer.write(obj.wpm);
    writer.write(obj.accuracy);
    writer.write(obj.timestamp.millisecondsSinceEpoch);
  }
}
