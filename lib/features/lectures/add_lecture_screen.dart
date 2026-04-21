import 'package:flutter/material.dart';
import '../../theme/nova_theme.dart';
import 'widgets/nova_stepper.dart';
import 'widgets/nova_dashed_upload.dart';
import 'widgets/nova_text_field.dart';
import 'widgets/nova_action_button.dart';
import '../subjects/subject_naming_screen.dart';
import 'ocr_preview_screen.dart';

class AddLectureScreen extends StatefulWidget {
  const AddLectureScreen({super.key});

  @override
  State<AddLectureScreen> createState() => _AddLectureScreenState();
}

class _AddLectureScreenState extends State<AddLectureScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _subjectController = TextEditingController();
  String? _selectedFile;
  
  // Mock subjects
  final List<String> _subjects = ['Quantum Physics', 'Ethereal History', 'Linguistic Arts'];


  void _pickFile() {
    // In a real app, use file_picker here
    setState(() {
      _selectedFile = "lecture_notes_01.pdf";
    });
    
    // Auto-navigate to OCR Preview as a logical next step
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const OCRPreviewScreen()),
        );
      }
    });
  }

  void _showSubjectPicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: NovaColors.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Select Subject',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 24),
            ..._subjects.map((s) => ListTile(
              title: Text(s, style: const TextStyle(color: Colors.white)),
              onTap: () {
                setState(() {
                  _subjectController.text = s;
                });
                Navigator.pop(context);
              },
              trailing: const Icon(Icons.chevron_right, color: NovaColors.textSecondary),
            )),
            const Divider(color: Colors.white10),
            ListTile(
              leading: const Icon(Icons.add_rounded, color: NovaColors.accentLavender),
              title: const Text('Add New Subject', style: TextStyle(color: NovaColors.accentLavender)),
              onTap: () {
                Navigator.pop(context); // Close bottom sheet
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const SubjectNamingScreen()),
                );
              },
            ),
          ],
        ),
      ),
    );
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
        title: const Text('Add Lecture', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const NovaStepper(currentStep: 0),
              const SizedBox(height: 48),
              
              const Text(
                'SOURCE MATERIAL',
                style: TextStyle(
                  color: NovaColors.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 16),
              NovaDashedUpload(
                onTap: _pickFile,
                fileName: _selectedFile,
              ),
              
              const SizedBox(height: 40),
              
              NovaTextField(
                label: 'Lecture Name',
                hint: 'e.g. Wave-Particle Duality',
                controller: _nameController,
              ),
              
              const SizedBox(height: 24),
              
              NovaTextField(
                label: 'Subject',
                hint: 'Choose a subject',
                isReadOnly: true,
                onTap: _showSubjectPicker,
                controller: _subjectController,
                suffixIcon: const Icon(Icons.keyboard_arrow_down_rounded, color: NovaColors.textSecondary),
              ),
              
              const SizedBox(height: 64),
              
              NovaActionButton(
                label: 'Continue',
                onPressed: () {
                  // Proceed to next step
                },
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}
