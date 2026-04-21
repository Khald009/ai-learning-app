import 'package:flutter/material.dart';
import '../../../theme/nova_theme.dart';

class NovaTextField extends StatefulWidget {
  final String label;
  final String hint;
  final TextEditingController? controller;
  final bool isReadOnly;
  final VoidCallback? onTap;
  final Widget? suffixIcon;

  const NovaTextField({
    super.key,
    required this.label,
    required this.hint,
    this.controller,
    this.isReadOnly = false,
    this.onTap,
    this.suffixIcon,
  });

  @override
  State<NovaTextField> createState() => _NovaTextFieldState();
}

class _NovaTextFieldState extends State<NovaTextField> {
  late FocusNode _focusNode;
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode();
    _focusNode.addListener(() {
      setState(() {
        _isFocused = _focusNode.hasFocus;
      });
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label.toUpperCase(),
          style: const TextStyle(
            color: NovaColors.textSecondary,
            fontSize: 11,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 10),
        AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          decoration: BoxDecoration(
            color: _isFocused || widget.isReadOnly
                ? NovaColors.surfaceContainerHigh
                : NovaColors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(24), // 1.5rem
            boxShadow: _isFocused ? [
              BoxShadow(
                color: NovaColors.accentLavender.withOpacity(0.05),
                blurRadius: 20,
                spreadRadius: 1,
              )
            ] : [],
          ),
          child: TextField(
            controller: widget.controller,
            focusNode: _focusNode,
            readOnly: widget.isReadOnly,
            onTap: widget.onTap,
            style: const TextStyle(color: Colors.white, fontSize: 15),
            decoration: InputDecoration(
              hintText: widget.hint,
              hintStyle: TextStyle(color: Colors.white.withOpacity(0.3)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
              border: InputBorder.none,
              suffixIcon: widget.suffixIcon,
            ),
          ),
        ),
      ],
    );
  }
}
