import 'package:flutter/material.dart';
import '../services/native_bridge.dart';
import '../theme/diary_theme.dart';
import '../widgets/diary_button.dart';
import 'package:intl/intl.dart';

class ScreenTimeScreen extends StatefulWidget {
  const ScreenTimeScreen({super.key});

  @override
  State<ScreenTimeScreen> createState() => _ScreenTimeScreenState();
}

class _ScreenTimeScreenState extends State<ScreenTimeScreen> {
  final NativeBridge _nativeBridge = NativeBridge();
  bool _isLoading = true;
  bool _hasPermission = true;
  Map<String, dynamic>? _usageData;
  DateTime _startDate = DateTime.now().subtract(const Duration(days: 0)); // Today

  @override
  void initState() {
    super.initState();
    _fetchUsage();
  }

  Future<void> _fetchUsage() async {
    setState(() => _isLoading = true);
    
    final start = DateTime(_startDate.year, _startDate.month, _startDate.day);
    final end = start.add(const Duration(days: 1)).subtract(const Duration(milliseconds: 1));
    
    final result = await _nativeBridge.getUsageSummary(
      start.millisecondsSinceEpoch, 
      end.millisecondsSinceEpoch
    );

    if (result.containsKey('error')) {
       // Assume permission denied if error
       // Specifically checking 'PERMISSION_DENIED' would be better if confirmed
       setState(() {
         _isLoading = false;
         _hasPermission = false;
       });
    } else {
       setState(() {
         _usageData = result;
         _isLoading = false;
         _hasPermission = true;
       });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Screen Time')),
      body: _isLoading 
          ? const Center(child: CircularProgressIndicator())
          : !_hasPermission 
             ? Center(
                 child: Column(
                   mainAxisAlignment: MainAxisAlignment.center,
                   children: [
                     const Icon(Icons.security, size: 64, color: DiaryTheme.secondaryAccent),
                     const SizedBox(height: 16),
                     const Text(
                       "Usage Access Required",
                       style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                     ),
                     const Padding(
                       padding: EdgeInsets.all(16.0),
                       child: Text(
                         "To track your focus distraction, StreakMate needs permission to see app usage statistics.",
                         textAlign: TextAlign.center,
                       ),
                     ),
                     DiaryButton(
                       label: "Grant Permission",
                       onPressed: () {
                         _nativeBridge.openUsageAccessSettings();
                         // Poll for permission?
                       },
                     ),
                     TextButton(
                       onPressed: _fetchUsage, 
                       child: const Text("I have granted permission")
                     )
                   ],
                 ),
               )
             : Column(
                 children: [
                   Padding(
                     padding: const EdgeInsets.all(16.0),
                     child: Text(
                       "Usage for ${DateFormat('MMMM d').format(_startDate)}",
                       style: Theme.of(context).textTheme.headlineMedium,
                     ),
                   ),
                   Expanded(
                     child: _usageData == null || (_usageData!['apps'] as List).isEmpty
                         ? const Center(child: Text("No usage data available."))
                         : ListView.builder(
                             itemCount: (_usageData!['apps'] as List).length,
                             itemBuilder: (context, index) {
                               final app = (_usageData!['apps'] as List)[index];
                               final String name = app['packageName'] ?? 'Unknown';
                               final int totalTimeMs = app['totalTimeInForeground'] ?? 0;
                               final int minutes = totalTimeMs ~/ 60000;
                               
                               if (minutes < 1) return const SizedBox.shrink(); // Filter tiny usage

                               return ListTile(
                                 leading: const CircleAvatar(child: Icon(Icons.android)),
                                 title: Text(name),
                                 trailing: Text("${minutes ~/ 60}h ${minutes % 60}m"),
                               );
                             },
                           ),
                   ),
                   Padding(
                     padding: const EdgeInsets.all(16.0),
                     child: Text(
                       "Total: ${_usageData!['totalScreenTime'] ?? 0} ms", // Format better
                     ),
                   )
                 ],
               ),
    );
  }
}
