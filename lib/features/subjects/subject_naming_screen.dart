import 'dart:ui';
import 'package:flutter/material.dart';
import '../../theme/nova_theme.dart';
import '../lectures/widgets/nova_text_field.dart';
import '../lectures/widgets/nova_action_button.dart';

class SubjectNamingScreen extends StatefulWidget {
  const SubjectNamingScreen({super.key});

  @override
  State<SubjectNamingScreen> createState() => _SubjectNamingScreenState();
}

class _SubjectNamingScreenState extends State<SubjectNamingScreen> {
  // Initial list with 3 empty controllers as requested
  final List<TextEditingController> _controllers = [
    TextEditingController(),
    TextEditingController(),
    TextEditingController(),
  ];

  @override
  void dispose() {
    for (var controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _addInputField() {
    setState(() {
      _controllers.add(TextEditingController());
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'DEFINE SUBJECTS',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: 2.0),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Academic Architecture',
              style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Name the fields of study you wish to organize.',
              style: TextStyle(color: NovaColors.textSecondary, fontSize: 14),
            ),
            const SizedBox(height: 48),
            
            // Dynamic list of NovaTextFields
            ...List.generate(_controllers.length, (index) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 24),
                child: NovaTextField(
                  label: 'Subject ${index + 1}',
                  hint: 'e.g. Molecular Biology',
                  controller: _controllers[index],
                ),
              );
            }),

            // Glassmorphic "Add Another Subject" Button
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: InkWell(
                  onTap: _addInputField,
                  borderRadius: BorderRadius.circular(24),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: NovaTheme.glassDecoration().copyWith(
                      color: Colors.white.withOpacity(0.03),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(Icons.add_rounded, color: NovaColors.accentLavender, size: 20),
                        SizedBox(width: 12),
                        Text(
                          'Add Another Subject',
                          style: TextStyle(
                            color: NovaColors.accentLavender,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            
            const SizedBox(height: 64),
            
            NovaActionButton(
              label: 'Finalize & Return',
              onPressed: () {
                // Return to Dashboard as requested
                Navigator.of(context).popUntil((route) => route.isFirst);
              },
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
