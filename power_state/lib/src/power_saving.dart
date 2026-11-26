import 'power_api.g.dart';

enum PowerSaving { on, off, unknown }

abstract interface class PowerSavingReader {
  Future<PowerSaving> read();
}

abstract final class PowerSavingPlatform {
  static PowerSavingReader instance = ChannelPowerSaving();
}

final class ChannelPowerSaving implements PowerSavingReader {
  @override
  Future<PowerSaving> read() async => await PowerApi().isPowerSaveMode() ? PowerSaving.on : PowerSaving.off;
}

final class UnknownPowerSaving implements PowerSavingReader {
  static void registerWith() => PowerSavingPlatform.instance = UnknownPowerSaving();

  @override
  Future<PowerSaving> read() async => PowerSaving.unknown;
}
