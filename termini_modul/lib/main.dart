import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'theme/theme.dart';

/// Flutter ekran u nativnoj Android aplikaciji (add-to-app).
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  var shown = 0;
  WidgetsBinding.instance.addTimingsCallback((timings) {
    for (final t in timings) {
      if (shown++ >= 3) return;
      final build = t.buildDuration.inMicroseconds / 1000;
      final raster = t.rasterDuration.inMicroseconds / 1000;
      final total = t.totalSpan.inMicroseconds / 1000;
      debugPrint('P8DEMO3 frejm ${t.frameNumber} | gradnja $build ms, iscrtavanje $raster ms, ukupno $total ms');
    }
  });
  const MethodChannel('termini').setMethodCallHandler((call) async {
    debugPrint('${call.method}: ${call.arguments}');
  });
  runApp(const TerminiModul());
}

class TerminiModul extends StatelessWidget {
  const TerminiModul({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Slobodni termini',
    debugShowCheckedModeBanner: false,
    theme: RafTheme.light(),
    home: const SlotsScreen(),
  );
}

const _slots = [
  ('Petak 19:00', '2 osobe'),
  ('Petak 20:00', '4 osobe'),
  ('Petak 21:30', '2 osobe'),
  ('Subota 13:00', '6 osoba'),
  ('Subota 20:00', '4 osobe'),
];

/// Boja okvira za Flutter deo; nativni deo ima zeleni okvir (Android).
const _flutterBlue = Color(0xFF0175C2);
const _ink = Color(0xFF073042);

class SlotsScreen extends StatelessWidget {
  const SlotsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      backgroundColor: const Color(0xFFEAF3FB),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: _flutterBlue, width: 5),
              borderRadius: BorderRadius.circular(14),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(9),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    color: _flutterBlue,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    child: const Text(
                      'FLUTTER EKRAN  ·  Dart  ·  widget-i',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15, letterSpacing: 0.6),
                    ),
                  ),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                      children: [
                        Text('Slobodni termini', style: text.headlineMedium?.copyWith(color: _ink)),
                        const SizedBox(height: 8),
                        Text(
                          'Ovaj ekran je napisan u Dartu, od Flutter widget-a. Otvorila ga je Kotlin aplikacija.',
                          style: text.bodyLarge,
                        ),
                        const SizedBox(height: 12),
                        for (final (time, party) in _slots)
                          Card(child: ListTile(title: Text(time), subtitle: Text(party))),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
