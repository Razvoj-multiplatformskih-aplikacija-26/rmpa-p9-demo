import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:jni/jni.dart';
import 'package:jni_flutter/jni_flutter.dart';
import 'package:power_state/power_state.dart';

import 'boundary_timing.dart';
import 'platform/android_bindings.g.dart';
import 'platform/jni_power_saving.dart';
import 'platform/reservation_api.g.dart';
import 'theme/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (defaultTargetPlatform == TargetPlatform.android) PowerSavingPlatform.instance = JniPowerSaving();
  final reader = PowerSavingPlatform.instance;
  debugPrint('P8DEMO port | ${reader.runtimeType} → ${await reader.read()}');
  runApp(const PowerDemoApp());
}

class PowerDemoApp extends StatelessWidget {
  const PowerDemoApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Štednja energije',
    debugShowCheckedModeBanner: false,
    theme: RafTheme.light(),
    home: const BoundaryScreen(),
  );
}

class BoundaryScreen extends StatefulWidget {
  const BoundaryScreen({super.key});

  @override
  State<BoundaryScreen> createState() => _BoundaryScreenState();
}

class _BoundaryScreenState extends State<BoundaryScreen> {
  final _powerApi = PowerApi();
  final _reservations = const MethodChannel('rezervacije');
  final _generated = ReservationApi();
  final _lines = <String, String>{};
  bool _running = false;

  void _show(String key, String text) {
    debugPrint('P8DEMO $key | $text');
    setState(() => _lines[key] = text);
  }

  PowerManager get _powerManager {
    final context = androidApplicationContext.as(Context.type);
    return context.getSystemService$1(Context.POWER_SERVICE)!.as(PowerManager.type);
  }

  String _jniThread() {
    final thread = Thread.currentThread()!;
    final name = thread.name!.toDartString(releaseOriginal: true);
    final main = Looper.myLooper() == Looper.mainLooper;
    return '$name, main=$main';
  }

  Future<void> _measure() async {
    setState(() => _running = true);
    try {
      _show('kanal-vrednost', 'isPowerSaveMode = ${await _powerApi.isPowerSaveMode()}');
      _show('kanal-nit', 'Kotlin handler: ${await _powerApi.callingThread()}');
      final channel = await measureAsync(_powerApi.isPowerSaveMode);
      _show('kanal-vreme', channel.describe('Kanal (Pigeon)'));

      final powerManager = _powerManager;
      _show('jni-vrednost', 'isPowerSaveMode = ${powerManager.isPowerSaveMode}');
      _show('jni-nit', 'Dart → JNI: ${_jniThread()}');
      final direct = measureSync(() => powerManager.isPowerSaveMode);
      _show('jni-vreme', direct.describe('Direktan poziv (JNI)'));
      _show('odnos', 'Kanal / JNI (medijane): ${(channel.median / direct.median).toStringAsFixed(1)}×');
      _show('rezim', 'režim: ${kReleaseMode ? 'release' : kProfileMode ? 'profile' : 'debug'}');
    } finally {
      setState(() => _running = false);
    }
  }

  Future<void> _describe(int id) async {
    try {
      final text = await _reservations.invokeMethod<String>('opis', {'id': id});
      _show('opis-$id', 'id $id → $text');
    } on PlatformException catch (e) {
      _show('opis-$id', 'id $id → PlatformException(${e.code}, ${e.message})');
    }
    _show('pigeon-$id', 'Pigeon, id $id → ${await _generated.describe(id)}');
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Štednja energije')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Ista mogućnost, dva puta preko granice', style: text.titleMedium),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _running ? null : _measure,
            child: Text(_running ? 'Merenje…' : 'Izmeri kanal i direktan poziv'),
          ),
          const SizedBox(height: 12),
          for (final key in ['kanal-vrednost', 'kanal-nit', 'kanal-vreme', 'jni-vrednost', 'jni-nit', 'jni-vreme', 'odnos', 'rezim'])
            if (_lines[key] case final line?)
              Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(line, style: text.bodyMedium)),
          const Divider(height: 32),
          Text('Opis rezervacije preko kanala', style: text.titleMedium),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              OutlinedButton(onPressed: () => _describe(42), child: const Text('id 42')),
              OutlinedButton(onPressed: () => _describe(3000000001), child: const Text('id 3000000001')),
            ],
          ),
          const SizedBox(height: 12),
          for (final key in ['opis-42', 'opis-3000000001', 'pigeon-42', 'pigeon-3000000001'])
            if (_lines[key] case final line?)
              Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(line, style: text.bodyMedium)),
        ],
      ),
    );
  }
}
