import 'package:flutter/material.dart';
import '../../theme/nova_theme.dart';
import 'widgets/glass_subject_card.dart';
import 'widgets/glowing_circular_progress.dart';
import '../lectures/add_lecture_screen.dart';
import '../quizzes/quiz_screen.dart';
import '../subjects/subject_detail_screen.dart';

import '../../core/services/database_service.dart';
import '../../core/models/subject.dart';

class NovaDashboard extends StatefulWidget {
  const NovaDashboard({super.key});

  @override
  State<NovaDashboard> createState() => _NovaDashboardState();
}

class _NovaDashboardState extends State<NovaDashboard> {
  final DatabaseService _db = DatabaseService();
  List<Subject> _subjects = [];

  @override
  void initState() {
    super.initState();
    _loadSubjects();
  }

  void _loadSubjects() {
    setState(() {
      _subjects = _db.getSubjects();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent, // Background handled by scaffold container
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              _buildHeader(context),
              const SizedBox(height: 40),

              // Top Section: Horizontal circular indicators
              const Text(
                'STUDY OVERVIEW',
                style: TextStyle(
                  color: NovaColors.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                height: 200,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  children: const [
                    GlowingCircularProgress(
                      progress: 0.72,
                      stat: '12h',
                      label: 'STUDY TIME',
                      icon: Icons.auto_stories_rounded,
                    ),
                    GlowingCircularProgress(
                      progress: 0.45,
                      stat: '18',
                      label: 'TASKS DONE',
                      icon: Icons.task_alt_rounded,
                    ),
                    GlowingCircularProgress(
                      progress: 0.90,
                      stat: '3d',
                      label: 'EXAM SLIDE',
                      icon: Icons.event_note_rounded,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 48),

              // Middle Section: Subject list
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'ACADEMIC SUBJECTS',
                    style: TextStyle(
                      color: NovaColors.textSecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                    ),
                  ),
                  TextButton(
                    onPressed: () {},
                    child: const Text('View All', style: TextStyle(color: NovaColors.accentLavender)),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              
              // Dynamic list of subjects from Hive
              ..._subjects.map((subject) => GlassSubjectCard(
                title: subject.title,
                subtitle: subject.subtitle,
                icon: IconData(subject.iconCodePoint, fontFamily: 'MaterialIcons'),
                progress: subject.progress,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => SubjectDetailScreen(subjectTitle: subject.title),
                    ),
                  ).then((_) => _loadSubjects()); // Refresh progress on return
                },
              )),

              const SizedBox(height: 40),

              // Quiz Section
              const Text(
                'DAILY PRACTICE',
                style: TextStyle(
                  color: NovaColors.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 16),
              InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const QuizScreen()),
                  );
                },
                borderRadius: BorderRadius.circular(24),
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: NovaTheme.tonalDecoration(opacity: 0.05),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: NovaColors.accentLavender.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.bolt_rounded, color: NovaColors.accentLavender),
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text(
                              'Knowledge Check',
                              style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Test your recall on recent lectures',
                              style: TextStyle(color: NovaColors.textSecondary, fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded, color: NovaColors.textSecondary),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 100), // Bottom padding
            ],
          ),
        ),
      ),
      floatingActionButton: Container(
        width: 64,
        height: 64,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            colors: [NovaColors.accentLavender, NovaColors.accentPurple],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: NovaColors.accentLavender.withOpacity(0.3),
              blurRadius: 20,
              spreadRadius: 2,
            ),
          ],
        ),
        child: FloatingActionButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AddLectureScreen()),
            );
          },
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: const Icon(Icons.add_rounded, color: NovaColors.background, size: 32),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Nova Academy',
              style: TextStyle(
                color: NovaColors.accentLavender,
                fontSize: 14,
                fontWeight: FontWeight.bold,
                letterSpacing: 2.0,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Welcome Back, Explorer',
              style: Theme.of(context).textTheme.displaySmall?.copyWith(fontSize: 22),
            ),
          ],
        ),
        // Decorative Profile Avatar with Glow
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: NovaColors.surface,
            image: const DecorationImage(
              image: NetworkImage('https://i.pravatar.cc/150?u=nova'),
              fit: BoxFit.cover,
            ),
            boxShadow: [
              BoxShadow(
                color: NovaColors.accentLavender.withOpacity(0.2),
                blurRadius: 15,
                spreadRadius: 2,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
