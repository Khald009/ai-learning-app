import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/subject.dart';
import '../models/lecture.dart';
import '../models/progress.dart';
import '../models/adapters.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  late Box<Subject> _subjectBox;
  late Box<Lecture> _lectureBox;
  late Box<Progress> _progressBox;

  Future<void> init() async {
    await Hive.initFlutter();

    // Register Adapters (Generated via build_runner)
    Hive.registerAdapter(SubjectAdapter());
    Hive.registerAdapter(LectureAdapter());
    Hive.registerAdapter(ProgressAdapter());

    // Open Boxes
    _subjectBox = await Hive.openBox<Subject>('subjects');
    _lectureBox = await Hive.openBox<Lecture>('lectures');
    _progressBox = await Hive.openBox<Progress>('progress');

    // Pre-populate if empty
    if (_subjectBox.isEmpty) {
      await _prePopulate();
    }
  }

  Future<void> _prePopulate() async {
    final List<Subject> initialSubjects = [
      Subject(
        id: 'microbio_01',
        title: 'Microbiology',
        subtitle: 'Bacterial Staining & Fungi',
        iconCodePoint: Icons.biotech_rounded.codePoint,
        progress: 0.45,
      ),
      Subject(
        id: 'botany_02',
        title: 'Botany',
        subtitle: 'Plant Cell Wall & Photosynthesis',
        iconCodePoint: Icons.park_rounded.codePoint,
        progress: 0.85,
      ),
      Subject(
        id: 'histology_03',
        title: 'Histology',
        subtitle: 'Tissue Structures & Micro-Anatomy',
        iconCodePoint: Icons.waves_rounded.codePoint,
        progress: 0.12,
      ),
      Subject(
        id: 'chemistry_04',
        title: 'Analytical Chemistry',
        subtitle: 'Spectroscopy & Chromatography',
        iconCodePoint: Icons.opacity_rounded.codePoint,
        progress: 0.54,
      ),
    ];

    for (var subject in initialSubjects) {
      await _subjectBox.put(subject.id, subject);
    }
  }

  // Getters
  List<Subject> getSubjects() => _subjectBox.values.toList();
  
  List<Lecture> getLecturesForSubject(String subjectId) => 
      _lectureBox.values.where((l) => l.subjectId == subjectId).toList();

  Future<void> saveProgress(Progress progress) async {
    await _progressBox.add(progress);
  }

  List<Progress> getAllProgress() => _progressBox.values.toList();
}
