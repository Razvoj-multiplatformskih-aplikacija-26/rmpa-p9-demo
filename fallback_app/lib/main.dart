import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:power_state/power_state.dart';

import 'theme/theme.dart';

void main() => runApp(const FallbackApp());

class FallbackApp extends StatelessWidget {
  const FallbackApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Slobodni termini',
    debugShowCheckedModeBanner: false,
    theme: RafTheme.light(),
    home: const RefreshScreen(),
  );
}

class RefreshScreen extends StatefulWidget {
  const RefreshScreen({super.key});

  @override
  State<RefreshScreen> createState() => _RefreshScreenState();
}

class _RefreshScreenState extends State<RefreshScreen> {
  String _result = '…';

  @override
  void initState() {
    super.initState();
    _read();
  }

  Future<void> _read() async {
    final platform = kIsWeb ? 'web' : defaultTargetPlatform.name;
    String text;
    try {
      final saving = await PowerSavingPlatform.instance.read();
      final refresh = switch (saving) {
        PowerSaving.on => 'ređe osvežavanje termina',
        PowerSaving.off || PowerSaving.unknown => 'uobičajeno osvežavanje termina',
      };
      text = 'štednja: ${saving.name} → $refresh';
    } on PlatformException catch (e) {
      text = 'PlatformException(${e.code}, ${e.message})';
    } catch (e) {
      text = '${e.runtimeType}: $e';
    }
    debugPrint('P8DEMO2 $platform | $text');
    setState(() => _result = '$platform\n$text');
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Slobodni termini')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Štednja energije', style: text.titleMedium),
            const SizedBox(height: 12),
            Text(_result, style: text.bodyMedium),
          ],
        ),
      ),
    );
  }
}
