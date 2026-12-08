# Notes for Claude

- The Dart package `evcc_rest` is in `src/`. Run all commands there:
  `dart pub get`, `dart format .`, `dart analyze --fatal-infos`, `dart test`.
  CI checks formatting, so format after every edit.
- The repository root holds only README, LICENSE, CLAUDE.md, `.github/` and
  `docs/`. Source code always goes under `src/`, documents under `docs/`.
- Pure Dart, no Flutter dependency. HTTP, auth, errors and fixtures come from
  `ar_rest_api_client` (https://github.com/AndreasReitberger/RestApiClient.Dart,
  git dependency, `path: src`), used by composition. Do not invent API of
  that package: read its source first.
- The evcc API is defined by the server sources, not by guesses:
  `server/openapi.yaml` and `server/openapi.state.yaml` in
  https://github.com/evcc-io/evcc. `/api/state` has no compatibility promise,
  so every model field is optional and parsed leniently (`JsonReader`).
  Missing values stay `null`, never a made-up zero.
- Sign conventions of evcc: grid power positive = import, battery power
  positive = discharging. Loadpoint ids in routes are 1-based.
- Main consumer: https://github.com/AndreasReitberger/EvccPowerMonitorApp
  (Flutter app). Keep the API small and read-only until a write action is
  needed there.
- Never log or put secrets (passwords, API keys, cookies) into exceptions,
  `toString()` or fixtures. Fixture values are made up.
- Public API is documented with `///` (very_good_analysis). Keep
  `packageVersion` in `lib/src/package_info.dart` in sync with `pubspec.yaml`
  and add an entry to `CHANGELOG.md`. Update `docs/api-coverage.md` when an
  endpoint is added.
- Workflow: English GitHub issue first (assigned to AndreasReitberger),
  branch `<issue number>-<title slug>`, PR with `Closes #<n>` assigned to
  AndreasReitberger.
