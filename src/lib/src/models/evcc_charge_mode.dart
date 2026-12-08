/// Charging mode of a loadpoint or vehicle.
enum EvccChargeMode {
  /// Charging is off.
  off,

  /// Solar and price optimised charging.
  smart,

  /// Fast charging.
  now,

  /// A value this version of the client does not know.
  unknown;

  /// Parses the API value. The deprecated aliases `pv` and `minpv` map to
  /// [smart]; missing or empty values return `null`.
  static EvccChargeMode? parse(Object? value) => switch (value) {
    'off' => off,
    'smart' || 'pv' || 'minpv' => smart,
    'now' => now,
    null || '' => null,
    _ => unknown,
  };
}
