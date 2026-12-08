## 0.0.1

- `EvccClient` on top of `ar_rest_api_client`: `getState`, `getSessions`,
  `getAuthStatus`, `login`, `logout`.
- Tolerant models for the system state (`EvccState`, `EvccMeter`,
  `EvccBattery`, `EvccLoadpoint`, `EvccVehicle`) and charging sessions
  (`EvccChargingSession`). Missing or unexpected fields become `null`
  instead of failing the whole response.
