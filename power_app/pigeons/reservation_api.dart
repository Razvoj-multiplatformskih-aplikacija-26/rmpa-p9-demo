import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    dartOut: 'lib/platform/reservation_api.g.dart',
    kotlinOut: 'android/app/src/main/kotlin/rs/raf/p08/power_app/ReservationApi.g.kt',
    kotlinOptions: KotlinOptions(package: 'rs.raf.p08.power_app'),
  ),
)
@HostApi()
abstract class ReservationApi {
  String describe(int id);
}
