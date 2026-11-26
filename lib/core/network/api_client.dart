import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

// Base URL API. Override saat run/build, mis:
//   flutter run --dart-define=API_BASE=http://10.0.2.2:8000/api   (Android emulator)
//   flutter run --dart-define=API_BASE=http://localhost:8000/api  (iOS simulator)
// Default = produksi.
const _baseUrl = String.fromEnvironment(
  'API_BASE',
  defaultValue: 'https://lotusapi.hamztech.my.id/api',
);
const _storageKeyToken = 'access_token';
const _storageKeyRefreshToken = 'refresh_token';

final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient();
});

class ApiClient {
  late final Dio _dio;
  final _storage = const FlutterSecureStorage();

  ApiClient() {
    _dio = Dio(
      BaseOptions(
        baseUrl: _baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );

    _dio.interceptors.addAll([
      _AuthInterceptor(_storage, _dio),
      _ErrorInterceptor(),
      LogInterceptor(
        request: false,
        requestHeader: false,
        requestBody: true,
        responseHeader: false,
        responseBody: true,
        error: true,
      ),
    ]);
  }

  Dio get dio => _dio;

  /// Bungkus semua call Dio: kalau gagal, `_ErrorInterceptor` menaruh
  /// [ApiException] di `DioException.error` — tapi Dio tetap melempar
  /// `DioException`, bukan `ApiException` langsung. Tanpa ini, `on ApiException
  /// catch` di screen-screen tidak pernah ke-trigger dan pesan asli dari
  /// server (mis. "Email sudah terdaftar") hilang, jatuh ke pesan generik.
  Future<Response> _run(Future<Response> Function() fn) async {
    try {
      return await fn();
    } on DioException catch (e) {
      final err = e.error;
      if (err is ApiException) throw err;
      rethrow;
    }
  }

  Future<Response> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) =>
      _run(() => _dio.get(path, queryParameters: queryParameters, options: options));

  Future<Response> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) =>
      _run(() => _dio.post(path, data: data, queryParameters: queryParameters, options: options));

  Future<Response> put(
    String path, {
    dynamic data,
    Options? options,
  }) =>
      _run(() => _dio.put(path, data: data, options: options));

  Future<Response> patch(
    String path, {
    dynamic data,
    Options? options,
  }) =>
      _run(() => _dio.patch(path, data: data, options: options));

  Future<Response> delete(
    String path, {
    dynamic data,
    Options? options,
  }) =>
      _run(() => _dio.delete(path, data: data, options: options));

  Future<Response> uploadFile(
    String path,
    FormData formData, {
    ProgressCallback? onSendProgress,
    Duration? timeout,
  }) =>
      _run(() => _dio.post(
            path,
            data: formData,
            options: Options(
              contentType: 'multipart/form-data',
              sendTimeout: timeout,
              receiveTimeout: timeout,
            ),
            onSendProgress: onSendProgress,
          ));

  Future<void> saveToken(String token) async {
    await _storage.write(key: _storageKeyToken, value: token);
  }

  Future<void> saveRefreshToken(String token) async {
    await _storage.write(key: _storageKeyRefreshToken, value: token);
  }

  Future<String?> getToken() => _storage.read(key: _storageKeyToken);

  Future<void> clearTokens() async {
    await _storage.delete(key: _storageKeyToken);
    await _storage.delete(key: _storageKeyRefreshToken);
  }
}

class _AuthInterceptor extends Interceptor {
  final FlutterSecureStorage _storage;
  final Dio _dio;

  _AuthInterceptor(this._storage, this._dio);

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _storage.read(key: _storageKeyToken);
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode == 401) {
      final refreshToken = await _storage.read(key: _storageKeyRefreshToken);
      if (refreshToken != null) {
        try {
          final response = await _dio.post(
            '/auth/refresh',
            data: {'refresh_token': refreshToken},
          );
          final newToken = response.data['data']['access_token'] as String;
          await _storage.write(key: _storageKeyToken, value: newToken);

          // Retry original request
          err.requestOptions.headers['Authorization'] = 'Bearer $newToken';
          final retryResponse = await _dio.fetch(err.requestOptions);
          return handler.resolve(retryResponse);
        } catch (_) {
          await _storage.deleteAll();
        }
      }
    }
    handler.next(err);
  }
}

class _ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final message = _parseError(err);
    handler.next(
      err.copyWith(
        error: ApiException(
          message: message,
          statusCode: err.response?.statusCode,
        ),
      ),
    );
  }

  String _parseError(DioException err) {
    if (err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.receiveTimeout) {
      return 'Koneksi timeout. Periksa koneksi internet Anda.';
    }
    if (err.type == DioExceptionType.connectionError) {
      return 'Tidak dapat terhubung ke server. Periksa koneksi internet Anda.';
    }
    final data = err.response?.data;
    if (data is Map && data['message'] != null) {
      return data['message'] as String;
    }
    return 'Terjadi kesalahan. Silakan coba lagi.';
  }
}

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException({required this.message, this.statusCode});

  @override
  String toString() => 'ApiException($statusCode): $message';
}
