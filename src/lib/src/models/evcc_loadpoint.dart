import 'package:evcc_rest/src/json_reader.dart';
import 'package:evcc_rest/src/models/evcc_charge_mode.dart';

/// A charging location (wallbox) or a controlled device like a heat pump.
final class EvccLoadpoint {
  /// Creates a loadpoint.
  const new({
    required this.id,
    this.name,
    this.title,
    this.mode,
    this.connected,
    this.charging,
    this.enabled,
    this.chargePower,
    this.sessionEnergy,
    this.phasesActive,
    this.limitSoc,
    this.effectiveLimitSoc,
    this.vehicleName,
    this.vehicleTitle,
    this.vehicleSoc,
    this.vehicleRange,
    this.isHeating = false,
    this.isIntegratedDevice = false,
  });

  /// Reads an entry of `loadpoints`. [id] is the 1-based position used in
  /// the loadpoint API routes (`/api/loadpoints/{id}/...`).
  factory fromJson(int id, Map<String, dynamic> json) {
    final r = JsonReader(json);
    return EvccLoadpoint(
      id: id,
      name: r.string('name'),
      title: r.string('title'),
      mode: EvccChargeMode.parse(json['mode']),
      connected: r.boolean('connected'),
      charging: r.boolean('charging'),
      enabled: r.boolean('enabled'),
      chargePower: r.number('chargePower'),
      sessionEnergy: r.number('sessionEnergy'),
      phasesActive: r.integer('phasesActive'),
      limitSoc: r.number('limitSoc'),
      effectiveLimitSoc: r.number('effectiveLimitSoc'),
      vehicleName: r.string('vehicleName'),
      vehicleTitle: r.string('vehicleTitle'),
      vehicleSoc: r.number('vehicleSoc'),
      vehicleRange: r.number('vehicleRange'),
      isHeating: r.boolean('chargerFeatureHeating') ?? false,
      isIntegratedDevice: r.boolean('chargerFeatureIntegratedDevice') ?? false,
    );
  }

  /// 1-based position in the loadpoint list, used in API routes.
  final int id;

  /// Unique loadpoint name.
  final String? name;

  /// Title for display.
  final String? title;

  /// Current charge mode.
  final EvccChargeMode? mode;

  /// A vehicle is connected.
  final bool? connected;

  /// A vehicle is connected and charging.
  final bool? charging;

  /// The charger is currently allowed to charge.
  final bool? enabled;

  /// Current charging power in W.
  final double? chargePower;

  /// Energy charged in the current session in Wh.
  final double? sessionEnergy;

  /// Number of phases expected to be used for charging.
  final int? phasesActive;

  /// Session SoC limit in %, zero means no limit.
  final double? limitSoc;

  /// Currently applied SoC limit in %.
  final double? effectiveLimitSoc;

  /// Name of the connected or selected vehicle.
  final String? vehicleName;

  /// Title of the connected or selected vehicle.
  final String? vehicleTitle;

  /// Vehicle SoC in %. For heating devices this is a temperature in °C.
  final double? vehicleSoc;

  /// Vehicle range in km.
  final double? vehicleRange;

  /// The charger is a heating device; SoC values are temperatures.
  final bool isHeating;

  /// The charger is an always connected device without vehicles, like a
  /// heat pump.
  final bool isIntegratedDevice;
}
