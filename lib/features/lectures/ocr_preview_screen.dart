import 'dart:ui';
import 'package:flutter/material.dart';
import '../../theme/nova_theme.dart';
import 'widgets/nova_action_button.dart';

class OCRPreviewScreen extends StatefulWidget {
  final String imagePath; // Mock path for display

  const OCRPreviewScreen({
    super.key,
    this.imagePath = 'https://images.unsplash.com/photo-1544604196-17316317bc7a?auto=format&fit=crop&q=80&w=800',
  });

  @override
  State<OCRPreviewScreen> createState() => _OCRPreviewScreenState();
}

class _OCRPreviewScreenState extends State<OCRPreviewScreen> {
  final TextEditingController _textController = TextEditingController(
    text: """FUNGI CLASSIFICATION OVERVIEW
- Kingdom: Fungi
- Cell Wall: Composed of Chitin (unlike plant cellulose).
- Morphologies:
  - Yeasts: Unicellular, oval-shaped.
  - Molds: Multicellular, composed of Hyphae (thread-like filaments).
- Reproduction: Spore-based (sexual and asexual).
- Habitat: Diverse ecosystem roles (Saprobes).

NOTE: Fungal infections in humans (Mycoses) often target the skin or respiratory system depending on fungal size and spore density.""",
  );

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NovaColors.background,
      body: Stack(
        children: [
          // 1. Top Image Preview (Scanned Document)
          _buildImagePreview(),

          // 2. Draggable Glass Bottom Sheet
          _buildDraggableSheet(),

          // 3. Back Button (Tonal Header)
          Positioned(
            top: 60,
            left: 24,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                child: Container(
                  color: Colors.white.withOpacity(0.05),
                  child: IconButton(
                    icon: const Icon(Icons.close_rounded, color: Colors.white, size: 20),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImagePreview() {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      height: MediaQuery.of(context).size.height * 0.5,
      child: Container(
        padding: const EdgeInsets.fromLTRB(24, 60, 24, 24),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24), // 1.5rem
          child: Container(
            decoration: BoxDecoration(
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.5),
                  blurRadius: 40,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Image.network(
              widget.imagePath,
              fit: BoxFit.cover,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDraggableSheet() {
    return DraggableScrollableSheet(
      initialChildSize: 0.6,
      minChildSize: 0.5,
      maxChildSize: 0.9,
      builder: (context, scrollController) {
        return ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              decoration: BoxDecoration(
                color: NovaColors.surfaceContainerLow.withOpacity(0.4),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
              ),
              child: ListView(
                controller: scrollController,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const Text(
                    'OCR PREVIEW',
                    style: TextStyle(
                      color: NovaColors.accentLavender,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2.0,
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // Editable Extracted Text Field
                  _buildEditableField(),

                  const SizedBox(height: 32),

                  // Action Buttons Row
                  _buildActionButtons(),
                  
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildEditableField() {
    return Container(
      decoration: BoxDecoration(
        color: NovaColors.surfaceContainerHigh.withOpacity(0.15),
        borderRadius: BorderRadius.circular(24),
      ),
      child: TextField(
        controller: _textController,
        maxLines: null, // Dynamic growth as requested
        style: const TextStyle(
          color: Colors.white,
          fontSize: 15,
          height: 1.6,
        ),
        decoration: const InputDecoration(
          contentPadding: EdgeInsets.all(24),
          border: InputBorder.none,
          hintText: 'Enter extracted text...',
          hintStyle: TextStyle(color: Colors.white24),
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        // Retake Button (Outlined Glow Shadow - No 1px lines)
        Expanded(
          child: Container(
            height: 60,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.white.withOpacity(0.05),
                  blurRadius: 15,
                  spreadRadius: 1,
                ),
              ],
            ),
            child: TextButton(
              onPressed: () => Navigator.pop(context),
              style: TextButton.styleFrom(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              ),
              child: const Text(
                'RETAKE',
                style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        // Confirm Button (Solid Primary Glow)
        Expanded(
          child: NovaActionButton(
            label: 'CONFIRM',
            onPressed: () {
              Navigator.pop(context);
            },
          ),
        ),
      ],
    );
  }
}
