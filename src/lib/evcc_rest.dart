/// Dart client for the REST API of the evcc server.
///
/// The client reads the system state (`GET /api/state`) and charging
/// sessions and wraps them in tolerant models: the evcc state carries no
/// compatibility promise, so every value is optional. Errors are the
/// `RestException` subtypes of `ar_rest_api_client`, which is exported.
library;

export 'package:ar_rest_api_client/ar_rest_api_client.dart'
    show
        ApiKeyAuth,
        BasicAuth,
        BearerAuth,
        RestAuth,
        RestBadResponseException,
        RestCancelToken,
        RestCancelledException,
        RestConflictException,
        RestDecodeException,
        RestException,
        RestForbiddenException,
        RestNotFoundException,
        RestRateLimitedException,
        RestServerException,
        RestTimeoutException,
        RestUnauthorizedException,
        RestUnreachableException,
        RetryPolicy;

export 'src/evcc_client.dart';
export 'src/models/evcc_battery.dart';
export 'src/models/evcc_charge_mode.dart';
export 'src/models/evcc_charging_session.dart';
export 'src/models/evcc_loadpoint.dart';
export 'src/models/evcc_meter.dart';
export 'src/models/evcc_state.dart';
export 'src/models/evcc_vehicle.dart';
export 'src/package_info.dart';
