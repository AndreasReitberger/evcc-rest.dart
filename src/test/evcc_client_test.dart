import 'package:ar_rest_api_client/testing.dart';
import 'package:evcc_rest/evcc_rest.dart';
import 'package:test/test.dart';

final Uri _server = Uri.parse('http://evcc.local:7070');

EvccClient _client(FixtureClient http) {
  final client = EvccClient(_server, httpClient: http);
  addTearDown(client.close);
  return client;
}

void main() {
  group('getState', () {
    late EvccState state;

    setUp(() async {
      final client = _client(
        FixtureClient.fromDirectory('test/fixtures/sample'),
      );
      state = await client.getState();
    });

    test('reads site, grid, solar, home and battery values', () {
      expect(state.siteTitle, 'Sample Home');
      expect(state.version, '0.300.0');
      expect(state.currency, 'EUR');
      expect(state.grid?.power, -1250.5);
      expect(state.pvPower, 4700);
      expect(state.pv.map((m) => m.title), ['Roof south', null]);
      expect(state.pvConfigured, isTrue);
      expect(state.homePower, 650.25);
      expect(state.battery?.power, -1200);
      expect(state.battery?.soc, 64.5);
      expect(state.battery?.devices.single.meter.name, 'battery1');
      expect(state.batteryConfigured, isTrue);
      expect(state.consumers.single.title, 'Sauna');
      expect(state.raw['siteTitle'], 'Sample Home');
    });

    test('reads loadpoints with 1-based ids and maps legacy modes', () {
      final garage = state.loadpoints.first;
      expect(garage.id, 1);
      expect(garage.title, 'Garage');
      expect(garage.mode, EvccChargeMode.smart);
      expect(garage.charging, isTrue);
      expect(garage.chargePower, 1600);
      expect(garage.vehicleSoc, 55);
      expect(garage.effectiveLimitSoc, 80);
    });

    test('reads unknown values as unknown or null instead of failing', () {
      final heatPump = state.loadpoints[1];
      expect(heatPump.id, 2);
      expect(heatPump.mode, EvccChargeMode.unknown);
      expect(heatPump.chargePower, isNull);
      expect(heatPump.connected, isNull);
      expect(heatPump.isHeating, isTrue);
      expect(heatPump.isIntegratedDevice, isTrue);
    });

    test('reads vehicles with their key as name and empty mode as null', () {
      final car = state.vehicles['ev1']!;
      expect(car.name, 'ev1');
      expect(car.title, 'Sample car');
      expect(car.capacity, 58);
      expect(car.mode, isNull);
    });
  });

  test('supports the wrapped result and top-level values of old servers', () {
    final state = EvccState.fromJson({
      'result': {
        'gridPower': 300,
        'batteryPower': 500,
        'batterySoc': 40,
        'loadpoints': <Object>[],
        'vehicles': <String, Object>{},
      },
    });
    expect(state.grid?.power, 300);
    expect(state.battery?.power, 500);
    expect(state.battery?.soc, 40);
    expect(state.batteryConfigured, isFalse);
  });

  test('a minimal state has no values instead of zeros', () {
    final state = EvccState.fromJson(const {});
    expect(state.grid, isNull);
    expect(state.battery, isNull);
    expect(state.pvPower, isNull);
    expect(state.homePower, isNull);
    expect(state.loadpoints, isEmpty);
    expect(state.pvConfigured, isFalse);
  });

  test('getSessions sends the filter and skips invalid entries', () async {
    final http = FixtureClient.fromDirectory('test/fixtures/sample');
    final sessions = await _client(http).getSessions(year: 2026, month: 11);

    expect(http.requests.single.url.queryParameters, {
      'year': '2026',
      'month': '11',
    });
    expect(sessions, hasLength(2));
    expect(sessions.first.chargedEnergy, 17.75);
    expect(sessions.first.finished, DateTime.parse('2026-11-02T20:30:00Z'));
    expect(sessions[1].finished, isNull, reason: 'zero time means not set');
    expect(sessions[1].vehicle, isNull);
    expect(sessions[1].odometer, isNull);
  });

  test('getAuthStatus reads the plain text answer', () async {
    final client = _client(FixtureClient.fromDirectory('test/fixtures/sample'));
    expect(await client.getAuthStatus(), isFalse);
  });

  group('login', () {
    test('keeps the session cookie and drops it on logout', () async {
      final http = FixtureClient([
        const Fixture(
          method: 'POST',
          path: '/api/auth/login',
          headers: {
            'set-cookie':
                'auth=secret-token; Path=/; HttpOnly; SameSite=Strict',
          },
        ),
        const Fixture(method: 'GET', path: '/api/auth/status', body: 'true'),
        const Fixture(method: 'POST', path: '/api/auth/logout'),
      ]);
      final client = _client(http);

      await client.login('admin-password');
      expect(client.hasSession, isTrue);
      expect(await client.getAuthStatus(), isTrue);
      expect(http.requests[1].headers['cookie'], 'auth=secret-token');

      await client.logout();
      expect(client.hasSession, isFalse);
    });

    test('a wrong password is unauthorized and leaks no secret', () async {
      final client = _client(
        FixtureClient([
          const Fixture(method: 'POST', path: '/api/auth/login', status: 401),
        ]),
      );

      await expectLater(
        client.login('admin-password'),
        throwsA(
          isA<RestUnauthorizedException>().having(
            (e) => e.toString(),
            'message',
            isNot(contains('admin-password')),
          ),
        ),
      );
      expect(client.hasSession, isFalse);
    });
  });

  test('sends an API key as bearer token', () async {
    final http = FixtureClient.fromDirectory('test/fixtures/sample');
    final client = EvccClient(
      _server,
      auth: BearerAuth('evcc_sample'),
      httpClient: http,
    );
    addTearDown(client.close);

    await client.getState();
    expect(http.requests.single.headers['authorization'], 'Bearer evcc_sample');
  });

  test('server errors and invalid JSON become RestExceptions', () async {
    final failing = _client(
      FixtureClient([
        const Fixture(method: 'GET', path: '/api/state', status: 500),
      ]),
    );
    await expectLater(failing.getState(), throwsA(isA<RestServerException>()));

    final broken = _client(
      FixtureClient([
        const Fixture(method: 'GET', path: '/api/state', body: '[1, 2]'),
      ]),
    );
    await expectLater(broken.getState(), throwsA(isA<RestDecodeException>()));
  });

  test('keeps a reverse proxy path of the server address', () async {
    final http = FixtureClient([
      const Fixture(method: 'GET', path: '/evcc/api/state', body: {}),
    ]);
    final client = EvccClient(
      Uri.parse('https://example.org/evcc'),
      httpClient: http,
    );
    addTearDown(client.close);

    await client.getState();
    expect(http.requests.single.url.path, '/evcc/api/state');
  });
}
