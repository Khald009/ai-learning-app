import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import '../../theme/nova_theme.dart';
import '../lectures/widgets/nova_action_button.dart';

class TypingTestScreen extends StatefulWidget {
  const TypingTestScreen({super.key});

  @override
  State<TypingTestScreen> createState() => _TypingTestScreenState();
}

class _TypingTestScreenState extends State<TypingTestScreen> {
  final String _targetText = 
      "The plant cell wall is a complex matrix of cellulose, hemicellulose, and pectin. "
      "Through the process of photosynthesis, plants convert light energy into chemical energy, "
      "specifically glucose, by utilizing carbon dioxide and water within the chloroplasts.";
  
  String _inputText = "";
  int _timerSeconds = 60;
  Timer? _timer;
  bool _isFinished = false;
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timerSeconds > 0) {
        setState(() {
          _timerSeconds--;
        });
      } else {
        _finishTest();
      }
    });
  }

  void _finishTest() {
    _timer?.cancel();
    setState(() {
      _isFinished = true;
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _focusNode.dispose();
    super.dispose();
  }

  double get _accuracy {
    if (_inputText.isEmpty) return 100.0;
    int correct = 0;
    for (int i = 0; i < _inputText.length; i++) {
      if (i < _targetText.length && _inputText[i] == _targetText[i]) {
        correct++;
      }
    }
    return (correct / _inputText.length) * 100;
  }

  int get _wpm {
    if (_inputText.isEmpty) return 0;
    int elapsedSeconds = 60 - _timerSeconds;
    if (elapsedSeconds == 0) return 0;
    double minutes = elapsedSeconds / 60;
    int words = _inputText.length ~/ 5; // Standard WPM calc: 5 chars = 1 word
    return (words / minutes).toInt();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NovaColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            children: [
              const SizedBox(height: 32),
              _buildHeader(),
              const SizedBox(height: 48),
              _buildStatsRow(),
              const SizedBox(height: 48),
              Expanded(child: _buildTypingArea()),
              if (_isFinished) _buildResultsFooter(),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.close_rounded, color: Colors.white, size: 24),
          padding: EdgeInsets.zero,
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: NovaColors.accentLavender.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              const Icon(Icons.timer_outlined, color: NovaColors.accentLavender, size: 16),
              const SizedBox(width: 8),
              Text(
                '$_timerSeconds' 's',
                style: const TextStyle(
                  color: NovaColors.accentLavender,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatsRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _buildStatItem('WPM', '$_wpm'),
        _buildStatItem('ACCURACY', '${_accuracy.toInt()}%'),
      ],
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            color: NovaColors.textSecondary,
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 2.0,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: Theme.of(context).textTheme.displaySmall?.copyWith(
            fontSize: 48,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }

  Widget _buildTypingArea() {
    return GestureDetector(
      onTap: () => _focusNode.requestFocus(),
      child: Container(
        padding: const EdgeInsets.all(32),
        decoration: NovaTheme.glassDecoration(),
        child: Stack(
          children: [
            // Visual Layer: Glow Engine
            RichText(
              text: TextSpan(
                children: _targetText.split('').asMap().entries.map((entry) {
                  int idx = entry.key;
                  String char = entry.value;

                  Color color = NovaColors.textSecondary.withOpacity(0.3); // Default un-typed
                  List<Shadow>? shadows;
                  
                  if (idx < _inputText.length) {
                    if (_inputText[idx] == char) {
                      color = NovaColors.accentLavender;
                      shadows = [
                        Shadow(
                          color: NovaColors.accentLavender.withOpacity(0.8),
                          blurRadius: 10,
                        ),
                      ];
                    } else {
                      color = Colors.redAccent;
                      shadows = [
                        Shadow(
                          color: Colors.redAccent.withOpacity(0.5),
                          blurRadius: 8,
                        ),
                      ];
                    }
                  }

                  return TextSpan(
                    text: char,
                    style: TextStyle(
                      fontSize: 22,
                      height: 1.6,
                      color: color,
                      fontWeight: idx < _inputText.length ? FontWeight.bold : FontWeight.normal,
                      shadows: shadows,
                      fontFamily: 'NovaDisplay',
                    ),
                  );
                }).toList(),
              ),
            ),

            // Invisible Input Layer
            if (!_isFinished)
              Opacity(
                opacity: 0,
                child: TextField(
                  focusNode: _focusNode,
                  autofocus: true,
                  onChanged: (val) {
                    if (!_isFinished) {
                      setState(() {
                        _inputText = val;
                      });
                      if (_inputText.length >= _targetText.length) {
                        _finishTest();
                      }
                    }
                  },
                  maxLines: null,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultsFooter() {
    return Padding(
      padding: const EdgeInsets.only(top: 32),
      child: NovaActionButton(
        label: 'Submit Results',
        onPressed: () => Navigator.pop(context),
      ),
    );
  }
}
