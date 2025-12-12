import 'package:google_generative_ai/google_generative_ai.dart';

class GeminiService {
  static const String _apiKey = 'AIzaSyAoWr9yruYpPg79z0Y4-0TmqKHDPjud_kQ';
  late final GenerativeModel _model;

  GeminiService() {
    _model = GenerativeModel(
      model: 'gemini-pro',
      apiKey: _apiKey,
    );
  }

  Future<Map<String, dynamic>> generateWeeklyReport({
    required String userId,
    required String weekStart,
    required double totalStudyHours,
    required int tasksCompleted,
    required String screenTimeSummary,
    List<String>? badges,
    String? userNotes,
  }) async {
    try {
      // Construct prompt for Gemini
      final prompt = '''
You are a study coach analyzing a student's weekly performance. Generate a concise, motivating summary and actionable suggestions.

Weekly Data:
- Study Hours: $totalStudyHours hours
- Tasks Completed: $tasksCompleted
- Screen Time: $screenTimeSummary
${badges != null && badges.isNotEmpty ? '- Badges Earned: ${badges.join(", ")}' : ''}
${userNotes != null && userNotes.isNotEmpty ? '- Student Notes: $userNotes' : ''}

Requirements:
1. Write a 140-180 word summary highlighting achievements, patterns, and areas for improvement
2. Provide exactly 3 actionable suggestions as bullet points
3. Be encouraging but honest
4. Focus on study habits and productivity

Format your response as:
SUMMARY: [your summary here]
SUGGESTIONS:
- [suggestion 1]
- [suggestion 2]
- [suggestion 3]
''';

      final content = [Content.text(prompt)];
      final response = await _model.generateContent(content);

      if (response.text == null) {
        return {
          'success': false,
          'error': 'No response from Gemini AI',
        };
      }

      // Parse response
      final text = response.text!;
      final parts = text.split('SUGGESTIONS:');
      
      String summary = '';
      List<String> suggestions = [];

      if (parts.isNotEmpty) {
        summary = parts[0].replaceAll('SUMMARY:', '').trim();
      }

      if (parts.length > 1) {
        final suggestionLines = parts[1].split('\n')
            .where((line) => line.trim().startsWith('-'))
            .map((line) => line.trim().substring(1).trim())
            .toList();
        suggestions = suggestionLines.take(3).toList();
      }

      // Fallback if parsing fails
      if (summary.isEmpty) {
        summary = text.length > 180 ? text.substring(0, 180) : text;
      }
      if (suggestions.isEmpty) {
        suggestions = [
          'Continue your consistent study routine',
          'Try the Pomodoro technique for better focus',
          'Review your notes regularly for better retention',
        ];
      }

      return {
        'success': true,
        'aiSummary': summary,
        'suggestions': suggestions,
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'Failed to generate report: ${e.toString()}',
      };
    }
  }
}
