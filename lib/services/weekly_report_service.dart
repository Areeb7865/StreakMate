import 'dart:convert';
import 'package:http/http.dart' as http;

class WeeklyReportService {
  // For Android emulator, 10.0.2.2 points to host localhost
  static const String _localUrl = 'http://10.0.2.2:5001/streakmate/us-central1/weeklyReport';
  // In production, this would be your Firebase Project URL
  // static const String _prodUrl = 'https://us-central1-YOUR_PROJECT.cloudfunctions.net/weeklyReport';

  Future<Map<String, dynamic>> postWeeklyReport(Map<String, dynamic> payload) async {
    try {
      final response = await http.post(
        Uri.parse(_localUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(payload),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      } else {
        return {
          'success': false,
          'error': 'Server error: ${response.statusCode} ${response.body}'
        };
      }
    } catch (e) {
      return {
        'success': false,
        'error': 'Connection failed: $e. Is the emulator running?'
      };
    }
  }
}
