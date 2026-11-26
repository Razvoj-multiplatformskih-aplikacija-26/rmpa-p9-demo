import 'package:jni_flutter/jni_flutter.dart';
import 'package:power_state/power_state.dart';

import 'android_bindings.g.dart';

/// Adapter za port PowerSavingReader: direktan poziv PowerManager-a preko JNI-ja.
final class JniPowerSaving implements PowerSavingReader {
  @override
  Future<PowerSaving> read() async {
    final context = androidApplicationContext.as(Context.type);
    final pm = context.getSystemService$1(Context.POWER_SERVICE)!.as(PowerManager.type);
    return pm.isPowerSaveMode ? PowerSaving.on : PowerSaving.off;
  }
}
