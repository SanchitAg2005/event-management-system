import 'dart:async';
import 'package:dio/dio.dart';
import '../config/config_manager.dart';
import '../services/secure_storage_service.dart';
import '../services/device_info_service.dart';
import 'api_exception.dart';

class SupabaseRestClient {
  final SecureStorageService _storage;
  final DeviceInfoService _deviceInfo;
  late final Dio _dio;

  SupabaseRestClient({
    SecureStorageService? storage,
    DeviceInfoService? deviceInfo,
  })  : _storage = storage ?? SecureStorageService(),
        _deviceInfo = deviceInfo ?? DeviceInfoService() {
    _dio = Dio(
      BaseOptions(
        baseUrl: _cleanSupabaseUrl(Config.supabaseUrl),
        connectTimeout: Duration(milliseconds: Config.api.connectTimeoutMs),
        receiveTimeout: Duration(milliseconds: Config.api.receiveTimeoutMs),
        sendTimeout: Duration(milliseconds: Config.api.connectTimeoutMs),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          options.baseUrl = _cleanSupabaseUrl(Config.supabaseUrl);

          final anonKey = Config.supabaseAnonKey;
          final token = await _storage.getToken();

          // PostgREST apikey header
          if (anonKey.isNotEmpty) {
            options.headers['apikey'] = anonKey;
          }

          // Authorization Bearer (User JWT or Service Role Key)
          // For database operations (/rest/v1/), we always use the service_role key (anonKey)
          // to bypass Row Level Security (RLS) policies consistently.
          if (options.path.startsWith('/rest/v1/') && anonKey.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $anonKey';
          } else if (token != null && token.isNotEmpty && token.startsWith('eyJ')) {
            options.headers['Authorization'] = 'Bearer $token';
          } else if (anonKey.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $anonKey';
          }

          // Device Telemetry
          final telemetry = await _deviceInfo.getDeviceTelemetry();
          options.headers['X-Device-Id'] = telemetry.deviceId;
          options.headers['X-Device-Model'] = telemetry.deviceModel;
          options.headers['X-Platform'] = telemetry.platform;
          options.headers['X-App-Version'] = Config.app.appVersion;

          options.headers['User-Agent'] = 'Mozilla/5.0 (Linux; Android 10; K) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0.0.0 Mobile Safari/537.36';
          return handler.next(options);
        },
        onResponse: (response, handler) async {
          await _storage.recordApiSuccess();
          return handler.next(response);
        },
        onError: (error, handler) {
          return handler.next(error);
        },
      ),
    );
  }

  static String _cleanSupabaseUrl(String raw) {
    var url = raw.trim();
    if (url.endsWith('/')) url = url.substring(0, url.length - 1);
    return url;
  }

  Dio get dio => _dio;

  /// Direct PostgREST query on table
  Future<Response<T>> queryTable<T>(
    String table, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) {
    return _executeWithRetry<T>(
      () => _dio.get<T>(
        '/rest/v1/$table',
        queryParameters: queryParameters,
        options: options,
      ),
    );
  }

  /// Direct PostgREST batch insert/upsert on table
  Future<Response<T>> upsertTable<T>(
    String table, {
    required dynamic data,
    String? onConflict,
    Options? options,
  }) {
    final opts = options ?? Options();
    opts.headers = {
      ...?opts.headers,
      'Prefer': 'resolution=merge-duplicates,return=representation',
    };

    final queryParams = <String, dynamic>{};
    if (onConflict != null) {
      queryParams['on_conflict'] = onConflict;
    }

    return _executeWithRetry<T>(
      () => _dio.post<T>(
        '/rest/v1/$table',
        data: data,
        queryParameters: queryParams,
        options: opts,
      ),
    );
  }

  /// Direct PostgREST PATCH update on table (for partial column updates like lifecycle)
  Future<Response<T>> updateTable<T>(
    String table, {
    required dynamic data,
    required Map<String, dynamic> queryParameters,
    Options? options,
  }) {
    final opts = options ?? Options();
    opts.headers = {
      ...?opts.headers,
      'Prefer': 'return=representation',
    };

    return _executeWithRetry<T>(
      () => _dio.patch<T>(
        '/rest/v1/$table',
        data: data,
        queryParameters: queryParameters,
        options: opts,
      ),
    );
  }

  /// Direct PostgREST DELETE on table
  Future<Response<T>> deleteFromTable<T>(
    String table, {
    required Map<String, dynamic> queryParameters,
    Options? options,
  }) {
    return _executeWithRetry<T>(
      () => _dio.delete<T>(
        '/rest/v1/$table',
        queryParameters: queryParameters,
        options: options,
      ),
    );
  }

  /// Direct Supabase Auth token request
  Future<Response<T>> authRequest<T>(
    String path, {
    dynamic data,
    Options? options,
  }) {
    return _executeWithRetry<T>(
      () => _dio.post<T>(
        '/auth/v1/$path',
        data: data,
        options: options,
      ),
    );
  }

  Future<Response<T>> _executeWithRetry<T>(Future<Response<T>> Function() request) async {
    int attempts = 0;
    final maxRetries = Config.api.retryCount;
    final baseDelayMs = Config.api.retryDelayMs;

    while (true) {
      try {
        attempts++;
        return await request();
      } on DioException catch (e) {
        final isTransient = e.type == DioExceptionType.connectionTimeout ||
            e.type == DioExceptionType.receiveTimeout ||
            e.type == DioExceptionType.connectionError ||
            (e.response?.statusCode != null && e.response!.statusCode! >= 502);

        if (isTransient && attempts <= maxRetries) {
          final delayMs = baseDelayMs * (1 << (attempts - 1));
          await Future.delayed(Duration(milliseconds: delayMs));
          continue;
        }

        throw ApiException.fromDioError(e);
      } catch (e) {
        if (e is ApiException) rethrow;
        throw ApiException(message: e.toString());
      }
    }
  }
}
