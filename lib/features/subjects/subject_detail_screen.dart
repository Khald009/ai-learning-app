import 'package:flutter/material.dart';
import '../../theme/nova_theme.dart';
import 'widgets/lecture_card.dart';
import '../study/study_screen.dart';
import '../learning_flow/typing_test_screen.dart';

class SubjectDetailScreen extends StatelessWidget {
  final String subjectTitle;

  const SubjectDetailScreen({
    super.key,
    required this.subjectTitle,
  });

  @override
  Widget build(BuildContext context) {
    final List<Map<String, String>> _mockLectures = [
      {
        'title': 'Introduction to Quantum States',
        'date': 'Oct 12, 2026',
        'duration': '45 min',
      },
      {
        'title': 'Wave-Particle Duality',
        'date': 'Oct 15, 2026',
        'duration': '62 min',
      },
      {
        'title': 'The Schrödinger Equation',
        'date': 'Oct 18, 2026',
        'duration': '55 min',
      },
      {
        'title': 'Quantum Entanglement',
        'date': 'Oct 21, 2026',
        'duration': '70 min',
      },
    ];

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hero Header Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20, color: Colors.white),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  const SizedBox(height: 32),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'CURRICULUM OVERVIEW',
                        style: TextStyle(
                          color: NovaColors.accentLavender,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 2.5,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const TypingTestScreen()),
                          );
                        },
                        icon: const Icon(Icons.keyboard_outlined, size: 16, color: NovaColors.accentLavender),
                        label: const Text(
                          'ACTIVE RECALL',
                          style: TextStyle(
                            color: NovaColors.accentLavender,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Hero(
                    tag: 'subject_title_$subjectTitle',
                    child: Material(
                      color: Colors.transparent,
                      child: Text(
                        subjectTitle,
                        style: Theme.of(context).textTheme.displaySmall?.copyWith(
                          fontSize: 36,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            // Staggered Lecture List
            Expanded(
              child: ListView.builder(
                physics: const BouncingScrollPhysics(),
                itemCount: _mockLectures.length,
                itemBuilder: (context, index) {
                  final lecture = _mockLectures[index];
                  return LectureCard(
                    title: lecture['title']!,
                    date: lecture['date']!,
                    duration: lecture['duration']!,
                    index: index,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const StudyScreen()),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
