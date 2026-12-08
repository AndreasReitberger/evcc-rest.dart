import 'package:evcc_rest/src/json_reader.dart';

/// A finished or running charging session (`GET /api/sessions`).
final class EvccChargingSession {
  /// Creates a session.
  const new({
    this.id,
    this.created,
    this.finished,
    this.loadpoint,
    this.vehicle,
    this.odometer,
    this.meterStart,
    this.meterStop,
    this.chargedEnergy,
  });

  /// Reads an entry of the sessions list.
  factory fromJson(Map<String, dynamic> json) {
    final r = JsonReader(json);
    return EvccChargingSession(
      id: r.integer('id'),
      created: r.dateTime('created'),
      finished: r.dateTime('finished'),
      loadpoint: r.string('loadpoint'),
      vehicle: r.string('vehicle'),
      odometer: r.number('odometer'),
      meterStart: r.number('meterStart'),
      meterStop: r.number('meterStop'),
      chargedEnergy: r.number('chargedEnergy'),
    );
  }

  /// Session id.
  final int? id;

  /// Start of the session.
  final DateTime? created;

  /// End of the session, `null` while it is running.
  final DateTime? finished;

  /// Title of the loadpoint.
  final String? loadpoint;

  /// Title of the vehicle.
  final String? vehicle;

  /// Odometer reading in km.
  final double? odometer;

  /// Meter reading at the start in kWh.
  final double? meterStart;

  /// Meter reading at the end in kWh.
  final double? meterStop;

  /// Charged energy in kWh.
  final double? chargedEnergy;
}
