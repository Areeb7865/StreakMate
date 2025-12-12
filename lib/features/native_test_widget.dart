import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../services/native_bridge.dart';

class NativeTestWidget extends ConsumerStatefulWidget {
  const NativeTestWidget({super.key});

  @override
  ConsumerState<NativeTestWidget> createState() => _NativeTestWidgetState();
}

class _NativeTestWidgetState extends ConsumerState<NativeTestWidget> {
  String _status = 'Idle';
  final _bridge = NativeBridge();

  Future<void> _testUsageSummary() async {
    setState(() => _status = 'Fetching...');
    // Mock time range
    final now = DateTime.now();
    final start = now.subtract(const Duration(days: 1)).millisecondsSinceEpoch;
    final end = now.millisecondsSinceEpoch;
    
    final result = await _bridge.getUsageSummary(start, end);
    
    // In emulator or windows, this will fail or return mock depending on implementation.
    // Our mock logic is in Kotlin, so it requires Android.
    // However, since we are usually running on Windows host for "flutter run", 
    // we won't see the Kotlin mock unless we are on Android.
    // But the requirements say "Ensure project builds and runs on Android emulator".
    // I can't launch an emulator. I can only build apk.
    
    setState(() => _status = 'Result: $result');
    // ignore: avoid_print
    print('NATIVE_TEST: $result');
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text('Native Status: $_status'),
        ElevatedButton(
          onPressed: _testUsageSummary,
          child: const Text('Test Native Bridge'),
        ),
      ],
    );
  }
}
