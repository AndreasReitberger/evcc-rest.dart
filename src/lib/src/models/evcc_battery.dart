import 'package:evcc_rest/src/json_reader.dart';
import 'package:evcc_rest/src/models/evcc_meter.dart';

/// Aggregated home battery state.
final class EvccBattery {
  /// Creates a battery state.
  const new({this.power, this.soc, this.capacity, this.devices = const []});

  /// Reads the `battery` object of the evcc state.
  factory fromJson(Map<String, dynamic> json) {
    final r = JsonReader(json);
    return EvccBattery(
      power: r.number('power'),
      soc: r.number('soc'),
      capacity: r.number('capacity'),
      devices: [
        for (final d in r.objects('devices'))
          EvccBatteryDevice.fromJson(d.json),
      ],
    );
  }

  /// Current power in W. Positive means discharging, negative means
  /// charging.
  final double? power;

  /// Charge level in %, weighted by capacity across all batteries.
  final double? soc;

  /// Total capacity in kWh.
  final double? capacity;

  /// Measurement data per battery meter.
  final List<EvccBatteryDevice> devices;
}

/// Measurement data of a single home battery meter.
final class EvccBatteryDevice {
  /// Creates a battery device.
  const new({required this.meter, this.soc, this.capacity, this.controllable});

  /// Reads an entry of `battery.devices`.
  factory fromJson(Map<String, dynamic> json) {
    final r = JsonReader(json);
    return EvccBatteryDevice(
      meter: EvccMeter.fromJson(json),
      soc: r.number('soc'),
      capacity: r.number('capacity'),
      controllable: r.boolean('controllable'),
    );
  }

  /// Name, title and power of the battery meter. Positive power means
  /// discharging.
  final EvccMeter meter;

  /// Charge level in %.
  final double? soc;

  /// Capacity in kWh. evcc sends zero when it is not specified.
  final double? capacity;

  /// The battery supports external control of its operation mode.
  final bool? controllable;
}
