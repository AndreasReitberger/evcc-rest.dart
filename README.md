# evcc-rest.dart

A Dart client for the REST API of the [evcc](https://github.com/evcc-io/evcc) server.

| Package | Path | Description |
| --- | --- | --- |
| `evcc_rest` | [`src/`](src/) | System state (`/api/state`), charging sessions, login, tolerant models |

Built on [RestApiClient.Dart](https://github.com/AndreasReitberger/RestApiClient.Dart) (`ar_rest_api_client`). Used by the [EVCC Power Monitor app](https://github.com/AndreasReitberger/EvccPowerMonitorApp).

## Status

Work in progress. The first version reads data only. Write actions (charge mode, limits, plans) follow later. See [docs/api-coverage.md](docs/api-coverage.md) for the covered endpoints.

## Usage

Until the package is published on pub.dev, add it as a git dependency:

```yaml
dependencies:
  evcc_rest:
    git:
      url: https://github.com/AndreasReitberger/evcc-rest.dart.git
      path: src
      ref: main
```

### Example

```dart
import 'package:evcc_rest/evcc_rest.dart';

final evcc = EvccClient(Uri.parse('http://evcc.local:7070'));
try {
  final state = await evcc.getState();
  print('PV ${state.pvPower} W, grid ${state.grid?.power} W');
  for (final lp in state.loadpoints) {
    print('${lp.title}: ${lp.chargePower} W, ${lp.mode?.name}');
  }
} on RestUnreachableException {
  print('evcc is not reachable');
} finally {
  evcc.close();
}
```

- Reading the state needs no login. Pass `auth: BearerAuth(apiKey)` for an evcc API key, or `BasicAuth` for a reverse proxy. `login(password)` keeps the evcc session cookie.
- The evcc state "carries no compatibility promise". Every model value is optional: `null` means the server did not send it. Values with an unexpected type become `null` instead of failing the response. The complete response is in `EvccState.raw`.
- Older servers that wrap responses in `{"result": ...}` or send `gridPower` / `batteryPower` at the top level are supported.
- Signs follow evcc: grid power positive is import, negative is export; battery power positive is discharging, negative is charging.

## Development

```sh
cd src
dart pub get
dart format .
dart analyze --fatal-infos
dart test
```

Tests answer requests from fixtures in `src/test/fixtures/` (format of `Fixture` from `package:ar_rest_api_client/testing.dart`). The values are made up. Never commit data, host names, passwords or API keys from a real server.

## License

Apache License 2.0, see [LICENSE](LICENSE).
