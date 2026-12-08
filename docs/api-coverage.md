# evcc API coverage

Source of truth: `server/openapi.yaml` and `server/openapi.state.yaml` of
[evcc-io/evcc](https://github.com/evcc-io/evcc) (checked against commit
`22d5f4e` of 2026-12-08, API spec version 0.2.0). All paths are relative to
`<server>/api`.

## Covered

| Method | Path | Client method | Auth |
| --- | --- | --- | --- |
| GET | `/state` | `getState()` | none |
| GET | `/sessions` | `getSessions(year:, month:)` | none |
| GET | `/auth/status` | `getAuthStatus()` | none |
| POST | `/auth/login` | `login(password)` | sets the `auth` cookie |
| POST | `/auth/logout` | `logout()` | clears the cookie |

Bearer API keys (`evcc_...`, created in the evcc UI) are passed as
`auth: BearerAuth(key)`.

## State fields read into models

- Site: `siteTitle`, `version`, `currency`, `interval`, `authDisabled`
- Energy: `grid` (fallback `gridPower`), `gridConfigured`, `pv`, `pvPower`,
  `homePower`, `battery` (fallback `batteryPower`, `batterySoc`,
  `batteryCapacity`), `aux`, `ext`, `consumers`
- Prices: `tariffGrid`, `tariffFeedIn`, `greenShareHome`
- `loadpoints[]`: name, title, mode, connected, charging, enabled,
  chargePower, sessionEnergy, phasesActive, limitSoc, effectiveLimitSoc,
  vehicleName, vehicleTitle, vehicleSoc, vehicleRange,
  chargerFeatureHeating, chargerFeatureIntegratedDevice
- `vehicles{}`: name, title, icon, capacity, minSoc, limitSoc, mode

Everything else is available in `EvccState.raw`.

## Next candidates

- Loadpoint actions: `POST /loadpoints/{id}/mode/{mode}`,
  `/limitsoc/{soc}`, `/plan/...` (only offered in the app when the server
  supports them).
- History: `GET /history/energy`, `GET /history/flow`.
- Live updates over the `/ws` WebSocket with `RestWebSocket`.
