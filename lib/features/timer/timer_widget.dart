import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../data/db_service.dart';
import '../../models/study_session.dart';
import '../../screens/fullscreen_timer_screen.dart';

class TimerWidget extends ConsumerStatefulWidget {
  const TimerWidget({super.key});

  @override
  ConsumerState<TimerWidget> createState() => _TimerWidgetState();
}

class _TimerWidgetState extends ConsumerState<TimerWidget> {
  Timer? _timer;
  int _secondsRemaining = 25 * 60; // Default 25 min
  bool _isRunning = false;
  int _initialDuration = 25 * 60;
  DateTime? _startTime;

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
      _secondsRemaining = _initialDuration;
      _startTime = null;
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

  void _setDuration(int minutes) {
    _stopTimer(); // Reset first
    setState(() {
      _initialDuration = minutes * 60;
      _secondsRemaining = _initialDuration;
    });
  }

  void _showCustomTimePicker() {
    final minutesController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Custom Focus Time'),
        content: TextField(
          controller: minutesController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Minutes',
            hintText: 'Enter duration (e.g., 45)',
            border: OutlineInputBorder(),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final minutes = int.tryParse(minutesController.text);
              if (minutes != null && minutes > 0 && minutes <= 180) {
                _setDuration(minutes);
                Navigator.pop(context);
              }
            },
            child: const Text('Set'),
          ),
        ],
      ),
    );
  }

  String get _timerString {
    final minutes = (_secondsRemaining / 60).floor().toString().padLeft(2, '0');
    final seconds = (_secondsRemaining % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
         Text(
          _timerString,
          style: const TextStyle(fontSize: 60, fontWeight: FontWeight.bold),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(onPressed: () => _setDuration(25), child: const Text('25m')),
            const SizedBox(width: 8),
            ElevatedButton.icon(
              onPressed: _showCustomTimePicker,
              icon: const Icon(Icons.add, size: 20),
              label: const Text('Custom'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (!_isRunning)
              ElevatedButton.icon(
                onPressed: () {
                  // Navigate to fullscreen timer
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => FullscreenTimerScreen(
                        initialMinutes: _initialDuration ~/ 60,
                      ),
                    ),
                  ).then((_) {
                    // Reset timer when returning from fullscreen
                    _stopTimer();
                  });
                },
                icon: const Icon(Icons.play_arrow),
                label: const Text('Start'),
              )
            else
              ElevatedButton.icon(
                onPressed: _pauseTimer,
                icon: const Icon(Icons.pause),
                label: const Text('Pause'),
              ),
            const SizedBox(width: 16),
            ElevatedButton.icon(
              onPressed: _stopTimer,
              icon: const Icon(Icons.stop),
              label: const Text('Stop'),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red[100]),
            ),
          ],
        ),
      ],
    );
  }
}
