import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    dartOut: 'lib/src/power_api.g.dart',
    kotlinOut: 'android/src/main/kotlin/rs/raf/p08/power_state/PowerApi.g.kt',
    kotlinOptions: KotlinOptions(package: 'rs.raf.p08.power_state'),
  ),
)
@HostApi()
abstract class PowerApi {
  bool isPowerSaveMode();

  String callingThread();
}
