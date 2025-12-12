import 'dart:convert';
import 'package:flutter/services.dart';

class NativeBridge {
  static const MethodChannel _channel = MethodChannel('com.syed.streakmate/native');

  Future<void> startForegroundTimer(String subjectId) async {
    try {
      await _channel.invokeMethod('startForegroundTimer', {'subjectId': subjectId});
    } on PlatformException catch (e) {
      // ignore: avoid_print
      print("Failed to start foreground timer: '${e.message}'.");
    }
  }

  Future<void> stopForegroundTimer() async {
    try {
      await _channel.invokeMethod('stopForegroundTimer');
    } on PlatformException catch (e) {
      // ignore: avoid_print
      print("Failed to stop foreground timer: '${e.message}'.");
    }
  }

  Future<Map<String, dynamic>> getUsageSummary(int startMillis, int endMillis) async {
    try {
      final String jsonString = await _channel.invokeMethod('getUsageSummary', {
        'startMillis': startMillis,
        'endMillis': endMillis,
      });
      return jsonDecode(jsonString) as Map<String, dynamic>;
    } on PlatformException catch (e) {
      // ignore: avoid_print
      print("Failed to get usage summary: '${e.message}'.");
      return {'error': e.code};
    }
  }

  Future<bool> updateWidgetJson(Map<String, dynamic> data) async {
    try {
      final jsonString = jsonEncode(data);
      final bool success = await _channel.invokeMethod('updateWidgetJson', {'json': jsonString});
      return success;
    } on PlatformException catch (e) {
      // ignore: avoid_print
      print("Failed to update widget json: '${e.message}'.");
      return false;
    }
  }

  Future<void> openUsageAccessSettings() async {
    try {
      await _channel.invokeMethod('openUsageAccessSettings');
    } on PlatformException catch (e) {
      // ignore: avoid_print
      print("Failed to open usage settings: '${e.message}'.");
    }
  }
}
