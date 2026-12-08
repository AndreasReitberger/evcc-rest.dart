import 'package:evcc_rest/src/json_reader.dart';
import 'package:evcc_rest/src/models/evcc_charge_mode.dart';

/// A vehicle configured in evcc.
final class EvccVehicle {
  /// Creates a vehicle.
  const new({
    required this.name,
    this.title,
    this.icon,
    this.capacity,
    this.minSoc,
    this.limitSoc,
    this.mode,
  });

  /// Reads an entry of the `vehicles` map; [name] is its key.
  factory fromJson(String name, Map<String, dynamic> json) {
    final r = JsonReader(json);
    return EvccVehicle(
      name: r.string('name') ?? name,
      title: r.string('title'),
      icon: r.string('icon'),
      capacity: r.number('capacity'),
      minSoc: r.number('minSoc'),
      limitSoc: r.number('limitSoc'),
      mode: EvccChargeMode.parse(json['mode']),
    );
  }

  /// Unique vehicle name used in API routes.
  final String name;

  /// Title for display.
  final String? title;

  /// Icon name of the evcc UI.
  final String? icon;

  /// Usable battery capacity in kWh.
  final double? capacity;

  /// Minimum SoC in %, fast charged until reached.
  final double? minSoc;

  /// SoC limit in %.
  final double? limitSoc;

  /// Charge mode applied when the vehicle connects, `null` if not set.
  final EvccChargeMode? mode;
}
