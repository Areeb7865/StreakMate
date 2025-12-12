import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../data/db_service.dart';
import '../models/study_session.dart';
import '../theme/diary_theme.dart';

class FullscreenTimerScreen extends ConsumerStatefulWidget {
  final int initialMinutes;
  
  const FullscreenTimerScreen({super.key, required this.initialMinutes});

  @override
  ConsumerState<FullscreenTimerScreen> createState() => _FullscreenTimerScreenState();
}

class _FullscreenTimerScreenState extends ConsumerState<FullscreenTimerScreen> {
  Timer? _timer;
  int _secondsRemaining = 0;
  bool _isRunning = false;
  int _initialDuration = 0;
  DateTime? _startTime;

  @override
  void initState() {
    super.initState();
    _initialDuration = widget.initialMinutes * 60;
    _secondsRemaining = _initialDuration;
    // Auto-start timer
    _startTimer();
  }

  void _startTimer() {
    if (_isRunning) return;
    _startTime = DateTime.now();
    setState(() {
      _isRunning = true;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining > 0) {
        setState(() {
          _secondsRemaining--;
        });
      } else {
        _stopTimer();
        _showCompletionDialog();
      }
    });
  }

  void _pauseTimer() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
    });
  }

  void _stopTimer() {
    _timer?.cancel();
    _saveSession();
    setState(() {
      _isRunning = false;
    });
  }

  void _saveSession() {
    if (_startTime != null) {
      final elapsed = _initialDuration - _secondsRemaining;
      if (elapsed > 0) {
        final session = StudySession(
          id: const Uuid().v4(),
          startTime: _startTime!,
          durationSeconds: elapsed,
        );
        ref.read(dbServiceProvider).addSession(session);
      }
    }
  }

  void _showCompletionDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('🎉 Focus Session Complete!'),
        content: Text('Great job! You focused for ${widget.initialMinutes} minutes.'),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context); // Close dialog
              Navigator.pop(context); // Return to dashboard
            },
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final minutes = _secondsRemaining ~/ 60;
    final seconds = _secondsRemaining % 60;

    return Scaffold(
      backgroundColor: const Color(0xFF2D3142), // Dark blue-gray background
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white70),
                    onPressed: () {
                      _stopTimer();
                      Navigator.pop(context);
                    },
                  ),
                  Text(
                    'FOCUS SESSION',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: Colors.white,
                          letterSpacing: 2,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(width: 48), // Balance the close button
                ],
              ),
            ),

            const Spacer(),

            // Circular Timer Display
            SizedBox(
              width: 280,
              height: 280,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Background circle
                  CustomPaint(
                    size: const Size(280, 280),
                    painter: CircularTimerPainter(
                      progress: _secondsRemaining / _initialDuration,
                      backgroundColor: Colors.white.withOpacity(0.1),
                      progressColor: DiaryTheme.secondaryAccent,
                    ),
                  ),
                  // Time display
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}',
                        style: const TextStyle(
                          fontSize: 64,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 4,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _isRunning ? 'FOCUSING' : 'PAUSED',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.white.withOpacity(0.6),
                          letterSpacing: 2,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const Spacer(),

            // Control Buttons
            Padding(
              padding: const EdgeInsets.all(32.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (_isRunning)
                    _buildControlButton(
                      label: 'PAUSE',
                      icon: Icons.pause,
                      onPressed: _pauseTimer,
                      isPrimary: false,
                    )
                  else
                    _buildControlButton(
                      label: 'START',
                      icon: Icons.play_arrow,
                      onPressed: _startTimer,
                      isPrimary: true,
                    ),
                  const SizedBox(width: 16),
                  _buildControlButton(
                    label: 'STOP',
                    icon: Icons.stop,
                    onPressed: () {
                      _stopTimer();
                      Navigator.pop(context);
                    },
                    isPrimary: false,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControlButton({
    required String label,
    required IconData icon,
    required VoidCallback onPressed,
    required bool isPrimary,
  }) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: isPrimary ? DiaryTheme.secondaryAccent : Colors.transparent,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30),
          side: BorderSide(
            color: isPrimary ? DiaryTheme.secondaryAccent : Colors.white.withOpacity(0.3),
            width: 2,
          ),
        ),
        elevation: isPrimary ? 4 : 0,
      ),
    );
  }
}

class CircularTimerPainter extends CustomPainter {
  final double progress;
  final Color backgroundColor;
  final Color progressColor;

  CircularTimerPainter({
    required this.progress,
    required this.backgroundColor,
    required this.progressColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Background circle
    final bgPaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12;
    canvas.drawCircle(center, radius - 6, bgPaint);

    // Progress arc
    final progressPaint = Paint()
      ..color = progressColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius - 6),
      -pi / 2, // Start from top
      2 * pi * progress, // Progress amount
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(CircularTimerPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
