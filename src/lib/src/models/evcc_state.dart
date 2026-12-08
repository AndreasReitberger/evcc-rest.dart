import 'package:evcc_rest/src/json_reader.dart';
import 'package:evcc_rest/src/models/evcc_battery.dart';
import 'package:evcc_rest/src/models/evcc_loadpoint.dart';
import 'package:evcc_rest/src/models/evcc_meter.dart';
import 'package:evcc_rest/src/models/evcc_vehicle.dart';

/// System state of an evcc instance (`GET /api/state`).
///
/// The state mirrors the internal evcc UI state and "carries no
/// compatibility promise", so every value is optional. A value that is
/// `null` was not sent by the server; never show it as zero. The complete
/// response is kept in [raw].
final class EvccState {
  /// Creates a state.
  const new({
    this.siteTitle,
    this.version,
    this.currency,
    this.pv = const [],
    this.pvPower,
    this.grid,
    this.gridConfigured,
    this.homePower,
    this.battery,
    this.loadpoints = const [],
    this.vehicles = const {},
    this.aux = const [],
    this.ext = const [],
    this.consumers = const [],
    this.greenShareHome,
    this.tariffGrid,
    this.tariffFeedIn,
    this.interval,
    this.authDisabled,
    this.raw = const {},
  });

  /// Reads the state object. Older evcc versions wrap it in `result`, and
  /// send `gridPower`, `batteryPower` and `batterySoc` at the top level;
  /// both are supported.
  factory fromJson(Map<String, dynamic> json) {
    final body = switch (json) {
      {'result': final Map<String, dynamic> result} when json.length == 1 =>
        result,
      _ => json,
    };
    final r = JsonReader(body);

    final gridJson = r.object('grid');
    final legacyGridPower = r.number('gridPower');
    final grid = gridJson != null
        ? EvccMeter.fromJson(gridJson.json)
        : legacyGridPower != null
        ? EvccMeter(power: legacyGridPower)
        : null;

    final batteryJson = r.object('battery');
    final legacyBatteryPower = r.number('batteryPower');
    final battery = batteryJson != null
        ? EvccBattery.fromJson(batteryJson.json)
        : legacyBatteryPower != null
        ? EvccBattery(
            power: legacyBatteryPower,
            soc: r.number('batterySoc'),
            capacity: r.number('batteryCapacity'),
          )
        : null;

    final loadpoints = r.objects('loadpoints');
    return EvccState(
      siteTitle: r.string('siteTitle'),
      version: r.string('version'),
      currency: r.string('currency'),
      pv: [for (final m in r.objects('pv')) EvccMeter.fromJson(m.json)],
      pvPower: r.number('pvPower'),
      grid: grid,
      gridConfigured: r.boolean('gridConfigured'),
      homePower: r.number('homePower'),
      battery: battery,
      loadpoints: [
        for (var i = 0; i < loadpoints.length; i++)
          EvccLoadpoint.fromJson(i + 1, loadpoints[i].json),
      ],
      vehicles: {
        for (final MapEntry(:key, :value) in r.objectMap('vehicles').entries)
          key: EvccVehicle.fromJson(key, value.json),
      },
      aux: [for (final m in r.objects('aux')) EvccMeter.fromJson(m.json)],
      ext: [for (final m in r.objects('ext')) EvccMeter.fromJson(m.json)],
      consumers: [
        for (final m in r.objects('consumers')) EvccMeter.fromJson(m.json),
      ],
      greenShareHome: r.number('greenShareHome'),
      tariffGrid: r.number('tariffGrid'),
      tariffFeedIn: r.number('tariffFeedIn'),
      interval: r.number('interval'),
      authDisabled: r.boolean('authDisabled'),
      raw: body,
    );
  }

  /// Configured site title.
  final String? siteTitle;

  /// Running evcc version.
  final String? version;

  /// ISO 4217 code of the configured currency.
  final String? currency;

  /// Solar meters.
  final List<EvccMeter> pv;

  /// Total solar power in W.
  final double? pvPower;

  /// Grid meter. Positive power means import, negative means export.
  final EvccMeter? grid;

  /// A grid meter is configured.
  final bool? gridConfigured;

  /// Home consumption in W, without loadpoints and battery.
  final double? homePower;

  /// Aggregated home battery, `null` if the server sent none.
  final EvccBattery? battery;

  /// Loadpoints in API order.
  final List<EvccLoadpoint> loadpoints;

  /// Configured vehicles by name.
  final Map<String, EvccVehicle> vehicles;

  /// Auxiliary consumption meters.
  final List<EvccMeter> aux;

  /// Additional meters for monitoring.
  final List<EvccMeter> ext;

  /// Consumption meters of individual devices.
  final List<EvccMeter> consumers;

  /// Share of green energy in home consumption, between 0 and 1.
  final double? greenShareHome;

  /// Current grid price per kWh in [currency].
  final double? tariffGrid;

  /// Current feed-in price per kWh in [currency].
  final double? tariffFeedIn;

  /// Update interval of the evcc control loop in seconds.
  final double? interval;

  /// Authentication is disabled on the server.
  final bool? authDisabled;

  /// The complete state as sent by the server.
  final Map<String, dynamic> raw;

  /// Solar meters are configured (same rule as the evcc UI).
  bool get pvConfigured => pv.isNotEmpty;

  /// Battery meters are configured (same rule as the evcc UI).
  bool get batteryConfigured => battery?.devices.isNotEmpty ?? false;
}
