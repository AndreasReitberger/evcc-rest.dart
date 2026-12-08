import 'package:ar_rest_api_client/ar_rest_api_client.dart'
    hide packageName, packageVersion;
import 'package:evcc_rest/src/models/evcc_charging_session.dart';
import 'package:evcc_rest/src/models/evcc_state.dart';
import 'package:evcc_rest/src/package_info.dart';
import 'package:http/http.dart' as http;

/// Client for the REST API of one evcc server.
///
/// `serverUri` is the address of the evcc web UI, for example
/// `http://evcc.local:7070`; requests go to `<serverUri>/api/...`. A path in
/// `serverUri` (reverse proxy) is kept.
///
/// Reading the state needs no login. `auth` is applied to every request,
/// for example `BearerAuth(apiKey)` for an evcc API key or `BasicAuth` for a
/// reverse proxy. [login] adds the evcc session cookie on top.
///
/// Errors are thrown as `RestException` subtypes, for example
/// `RestUnreachableException`, `RestTimeoutException`,
/// `RestUnauthorizedException` or `RestDecodeException`. Their messages
/// never contain passwords, keys or cookies.
final class EvccClient {
  /// Creates a client for [serverUri].
  new(
    Uri serverUri, {
    RestAuth? auth,
    http.Client? httpClient,
    Duration timeout = const Duration(seconds: 10),
    RetryPolicy? retry,
    String? userAgent,
  }) : _api = RestApiClient(
         baseUri: serverUri,
         httpClient: httpClient,
         timeout: timeout,
         retry: retry,
         userAgent: userAgent ?? '$packageName/$packageVersion',
       ) {
    _api.auth = CombinedAuth([?auth, _session]);
  }

  final RestApiClient _api;
  final SessionCookieAuth _session = SessionCookieAuth();

  /// Address of the evcc server.
  Uri get serverUri => _api.baseUri;

  /// Whether [login] stored a session cookie.
  bool get hasSession => _session.cookies.isNotEmpty;

  /// Reads the system state (`GET /api/state`).
  Future<EvccState> getState({RestCancelToken? cancelToken}) async {
    final response = await _api.get('/api/state', cancelToken: cancelToken);
    return response.ensureSuccess().decodeObject<EvccState>(EvccState.fromJson);
  }

  /// Reads the charging sessions (`GET /api/sessions`), optionally filtered
  /// by [year] and [month] (1 to 12) in the time zone of the server.
  Future<List<EvccChargingSession>> getSessions({
    int? year,
    int? month,
    RestCancelToken? cancelToken,
  }) async {
    final response = await _api.get(
      '/api/sessions',
      query: {'year': year, 'month': month},
      cancelToken: cancelToken,
    );
    return response.ensureSuccess().decode<List<EvccChargingSession>>((json) {
      final list = _unwrap(json);
      if (list == null) return const <EvccChargingSession>[];
      return [
        for (final item in list as List<dynamic>)
          if (item is Map<String, dynamic>) EvccChargingSession.fromJson(item),
      ];
    });
  }

  /// Whether the current session is logged in as administrator
  /// (`GET /api/auth/status`).
  Future<bool> getAuthStatus({RestCancelToken? cancelToken}) async {
    final response = await _api.get(
      '/api/auth/status',
      cancelToken: cancelToken,
    );
    return response.ensureSuccess().body.trim() == 'true';
  }

  /// Logs in with the administrator [password] (`POST /api/auth/login`) and
  /// keeps the session cookie for later requests.
  ///
  /// Throws a `RestUnauthorizedException` for a wrong password.
  Future<void> login(String password, {RestCancelToken? cancelToken}) async {
    final response = await _api.post(
      '/api/auth/login',
      body: RestBody.json({'password': password}),
      cancelToken: cancelToken,
    );
    response.ensureSuccess();
  }

  /// Logs out (`POST /api/auth/logout`) and drops the session cookie, also
  /// if the request fails.
  Future<void> logout({RestCancelToken? cancelToken}) async {
    try {
      final response = await _api.post(
        '/api/auth/logout',
        cancelToken: cancelToken,
      );
      response.ensureSuccess();
    } finally {
      _session.clear();
    }
  }

  /// Closes the HTTP client if this instance created it.
  void close() => _api.close();

  /// Older evcc versions wrap responses in `{"result": ...}`.
  static Object? _unwrap(Object? json) => switch (json) {
    {'result': final Object? result} when json.length == 1 => result,
    _ => json,
  };
}
