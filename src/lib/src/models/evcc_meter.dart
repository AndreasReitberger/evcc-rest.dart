import 'package:evcc_rest/src/json_reader.dart';

/// Measurement data of a single meter (grid, solar, auxiliary, extra or
/// consumer meter).
final class EvccMeter {
  /// Creates a meter.
  const new({
    this.name,
    this.title,
    this.icon,
    this.power,
    this.energy,
    this.returnEnergy,
  });

  /// Reads a meter object of the evcc state.
  factory fromJson(Map<String, dynamic> json) {
    final r = JsonReader(json);
    return EvccMeter(
      name: r.string('name'),
      title: r.string('title'),
      icon: r.string('icon'),
      power: r.number('power'),
      energy: r.number('energy'),
      returnEnergy: r.number('returnEnergy'),
    );
  }

  /// Unique device name of the meter.
  final String? name;

  /// Title for display, if configured.
  final String? title;

  /// Icon name of the evcc UI, if configured.
  final String? icon;

  /// Current power in W. For the grid meter positive means import and
  /// negative means export.
  final double? power;

  /// Total energy in kWh.
  final double? energy;

  /// Total exported energy in kWh.
  final double? returnEnergy;
}
