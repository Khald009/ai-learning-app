import 'package:flutter/material.dart';
import '../../theme/nova_theme.dart';
import 'widgets/study_content_card.dart';

class StudyScreen extends StatefulWidget {
  const StudyScreen({super.key});

  @override
  State<StudyScreen> createState() => _StudyScreenState();
}

class _StudyScreenState extends State<StudyScreen> with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  final List<Map<String, String>> _biologyCards = [
    {
      'title': 'Mitochondria',
      'definition': 'Specialized double-membraned organelles found in most eukaryotic organisms responsible for generating most of the cell\'s supply of ATP.',
      'example': 'In muscle cells, higher concentrations of mitochondria are found to support the energy-intensive process of physical contraction.',
    },
    {
      'title': 'Binary Fission',
      'definition': 'The primary method of asexual reproduction for prokaryotic organisms, where a single cell divides into two identical daughter cells.',
      'example': 'Escherichia coli bacteria can undergo binary fission every 20 minutes under optimal laboratory conditions.',
    },
    {
      'title': 'Reverse Transcriptase',
      'definition': 'An enzyme used to generate complementary DNA from an RNA template, a process primarily observed in retroviruses.',
      'example': 'Human Immunodeficiency Virus (HIV) utilizes reverse transcriptase to integrate its viral genome into the host cell\'s DNA.',
    },
    {
      'title': 'Gram-Staining',
      'definition': 'A common laboratory technique used to differentiate bacterial species into two large groups based on their cell wall chemistry.',
      'example': 'Staphylococcus aureus stains purple (Gram-positive) due to its thick peptidoglycan layer that retains the crystal violet dye.',
    },
  ];

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Subtle Focus Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
                      padding: EdgeInsets.zero,
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'MICROBIOLOGY FOCUS',
                      style: TextStyle(
                        color: NovaColors.accentLavender,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Cellular Foundations',
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(fontSize: 28),
                    ),
                  ],
                ),
              ),
              
              // Asymmetric Content Cards
              ...List.generate(
                _biologyCards.length,
                (index) => StudyContentCard(
                  title: _biologyCards[index]['title']!,
                  definition: _biologyCards[index]['definition']!,
                  example: _biologyCards[index]['example']!,
                  index: index,
                ),
              ),
              
              const SizedBox(height: 120),
            ],
          ),
        ),
      ),
      
      // Pulsing AI FAB
      floatingActionButton: AnimatedBuilder(
        animation: _pulseAnimation,
        builder: (context, child) {
          return Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: NovaColors.accentLavender.withOpacity(0.3 * _pulseController.value),
                  blurRadius: 20 * _pulseAnimation.value,
                  spreadRadius: 4 * _pulseAnimation.value,
                ),
              ],
            ),
            child: FloatingActionButton(
              onPressed: () {},
              backgroundColor: NovaColors.accentLavender,
              elevation: 0,
              child: const Icon(Icons.smart_toy_rounded, color: NovaColors.background, size: 30),
            ),
          );
        },
      ),
    );
  }
}
